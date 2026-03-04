package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import dao.ReservationDAO;
import dao.ReservationRoomDAO;
import dao.RoomDAO;
import model.Room;
import model.User;
import pattern.RoomFactory;
import service.AuthService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.HashSet;
import java.util.stream.Collectors;
import java.util.Calendar;

@WebServlet("/rooms/*")
public class RoomServlet extends HttpServlet {

    private RoomDAO roomDAO = new RoomDAO();
    private AuthService authService = new AuthService();
    private ReservationDAO reservationDAO = new ReservationDAO();
    private ReservationRoomDAO reservationRoomDAO = new ReservationRoomDAO();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        String sessionId = req.getHeader("Session-Id");

        try {
            if ("/all".equals(pathInfo)) {
                List<Room> rooms = roomDAO.findAll();
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("rooms", rooms);
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/available".equals(pathInfo)) {
                String roomType = req.getParameter("roomType");
                String checkInStr = req.getParameter("checkIn");
                String checkOutStr = req.getParameter("checkOut");

                List<Room> rooms = roomDAO.findByRoomTypeAndIsAvailable(roomType, true);
                Set<Integer> reservedRoomIds = new HashSet<>();
                Date today = new Date();
                Calendar cal = Calendar.getInstance();
                cal.setTime(today);
                cal.set(Calendar.HOUR_OF_DAY, 0);
                cal.set(Calendar.MINUTE, 0);
                cal.set(Calendar.SECOND, 0);
                cal.set(Calendar.MILLISECOND, 0);
                Date todayStart = cal.getTime();

                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

                if (checkInStr != null && checkOutStr != null) {
                    Date checkIn = sdf.parse(checkInStr);
                    Date checkOut = sdf.parse(checkOutStr);

                    if (checkOut.after(checkIn)) {
                        List<model.Reservation> overlapping = reservationDAO
                                .findOverlappingReservationsByTypeName(roomType, checkIn, checkOut);

                        for (model.Reservation res : overlapping) {
                            if (res.getRoomId() != null)
                                reservedRoomIds.add(res.getRoomId());
                        }

                        for (model.Reservation res : overlapping) {
                            List<model.ReservationRoom> reservationRooms = reservationRoomDAO
                                    .findByReservationId(res.getReservationId());
                            for (model.ReservationRoom rr : reservationRooms) {
                                if (rr.getRoomType().equals(roomType))
                                    reservedRoomIds.add(rr.getRoomId());
                            }
                        }
                    }
                } else {
                    List<model.Reservation> allReservations = reservationDAO.findAll()
                            .stream()
                            .filter(r -> r
                                    .getStatus() == model.Reservation.ReservationStatus.confirmed)
                            .filter(r -> {
                                Date resCheckIn = r.getCheckIn();
                                Date resCheckOut = r.getCheckOut();
                                return (resCheckIn.before(todayStart) || resCheckIn.equals(todayStart)) &&
                                        resCheckOut.after(todayStart);
                            })
                            .collect(Collectors.toList());

                    for (model.Reservation res : allReservations) {
                        boolean matchesType = res.getRoomType() != null && res.getRoomType().name().equals(roomType);
                        if (matchesType && res.getRoomId() != null)
                            reservedRoomIds.add(res.getRoomId());

                        List<model.ReservationRoom> reservationRooms = reservationRoomDAO
                                .findByReservationId(res.getReservationId());
                        for (model.ReservationRoom rr : reservationRooms) {
                            if (rr.getRoomType().equals(roomType))
                                reservedRoomIds.add(rr.getRoomId());
                        }
                    }
                }

                rooms = rooms.stream()
                        .filter(r -> !reservedRoomIds.contains(r.getRoomId()))
                        .collect(Collectors.toList());

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("rooms", rooms);
                response.put("count", rooms.size());
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/\\d+")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(1));
                Optional<Room> roomOpt = roomDAO.findById(id);
                if (roomOpt.isEmpty()) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    sendError(out, "Room not found");
                    return;
                }
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("room", roomOpt.get());
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SecurityException e) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            sendError(out, e.getMessage());
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendError(out, e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        String sessionId = req.getHeader("Session-Id");

        try {
            if ("/add".equals(pathInfo)) {
                requireAdmin(req);
                Room room = objectMapper.readValue(req.getInputStream(), Room.class);

                // Link to RoomTypeConfig
                if (room.getRoomType() != null) {
                    dao.RoomTypeConfigDAO rtcDAO = new dao.RoomTypeConfigDAO();
                    java.util.Optional<model.RoomTypeConfig> config = rtcDAO.findByTypeName(room.getRoomType());
                    config.ifPresent(room::setTypeConfig);
                }

                if (room.getRatePerNight() == null || room.getRatePerNight().compareTo(BigDecimal.ZERO) == 0) {
                    room.setRatePerNight(RoomFactory.getRateForRoomType(room.getRoomType()));
                }
                if (room.getDescription() == null || room.getDescription().isBlank()) {
                    Room template = RoomFactory.createRoom(room.getRoomType());
                    room.setDescription(template.getDescription());
                }
                if (room.getIsAvailable() == null)
                    room.setIsAvailable(true);
                if (room.getMaxOccupancy() == null)
                    room.setMaxOccupancy(2);

                Room saved = roomDAO.save(room);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room added successfully");
                response.put("room", saved);
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SecurityException e) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            sendError(out, e.getMessage());
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        String sessionId = req.getHeader("Session-Id");

        try {
            if (pathInfo != null && pathInfo.matches("/update/\\d+")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(8));
                Room updatedRoom = objectMapper.readValue(req.getInputStream(), Room.class);

                Optional<Room> existingOpt = roomDAO.findById(id);
                if (existingOpt.isEmpty()) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    sendError(out, "Room not found");
                    return;
                }

                Room room = existingOpt.get();
                if (updatedRoom.getRoomNumber() != null)
                    room.setRoomNumber(updatedRoom.getRoomNumber());
                if (updatedRoom.getRoomType() != null) {
                    room.setRoomType(updatedRoom.getRoomType());
                    // Update typeConfig link
                    dao.RoomTypeConfigDAO rtcDAO = new dao.RoomTypeConfigDAO();
                    java.util.Optional<model.RoomTypeConfig> config = rtcDAO.findByTypeName(updatedRoom.getRoomType());
                    config.ifPresent(room::setTypeConfig);
                }
                if (updatedRoom.getRatePerNight() != null)
                    room.setRatePerNight(updatedRoom.getRatePerNight());
                if (updatedRoom.getDescription() != null)
                    room.setDescription(updatedRoom.getDescription());
                if (updatedRoom.getIsAvailable() != null)
                    room.setIsAvailable(updatedRoom.getIsAvailable());
                if (updatedRoom.getImageUrl() != null)
                    room.setImageUrl(updatedRoom.getImageUrl());
                if (updatedRoom.getMaxOccupancy() != null)
                    room.setMaxOccupancy(updatedRoom.getMaxOccupancy());

                Room saved = roomDAO.save(room);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room updated successfully");
                response.put("room", saved);
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SecurityException e) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            sendError(out, e.getMessage());
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        String sessionId = req.getHeader("Session-Id");

        try {
            if (pathInfo != null && pathInfo.matches("/delete/\\d+")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(8));
                if (!roomDAO.existsById(id)) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    sendError(out, "Room not found");
                    return;
                }
                roomDAO.deleteById(id);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room deleted successfully");
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SecurityException e) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            sendError(out, e.getMessage());
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    private void sendError(PrintWriter out, String message) throws IOException {
        Map<String, Object> response = new HashMap<>();
        response.put("success", false);
        response.put("message", message);
        out.print(objectMapper.writeValueAsString(response));
    }

    private User getAuthenticatedUser(HttpServletRequest req) {
        String sessionId = req.getHeader("Session-Id");
        User user = null;
        if (sessionId != null && !sessionId.isEmpty()) {
            user = authService.getCurrentUser(sessionId);
        }
        if (user == null) {
            user = (User) req.getSession().getAttribute("user");
        }
        return user;
    }

    private void requireAdmin(HttpServletRequest req) {
        User user = getAuthenticatedUser(req);
        if (user == null)
            throw new SecurityException("Authentication required");
        if (user.getRole() != User.Role.admin)
            throw new SecurityException("Admin access required");
    }
}
