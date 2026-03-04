package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import model.Reservation;
import model.ReservationRoom;
import model.Expense;
import model.User;
import service.AuthService;
import service.ExpenseService;
import service.ReservationService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/reservations/*")
@MultipartConfig
public class ReservationServlet extends HttpServlet {

    private ReservationService reservationService = new ReservationService();
    private AuthService authService = new AuthService();
    private ExpenseService expenseService = new ExpenseService();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if ("/availability".equals(pathInfo)) {
                String roomType = req.getParameter("roomType");
                String checkInStr = req.getParameter("checkIn");
                String checkOutStr = req.getParameter("checkOut");

                if (roomType == null || roomType.isBlank()) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    sendError(out, "Room type is required");
                    return;
                }

                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                Date checkIn = sdf.parse(checkInStr);
                Date checkOut = sdf.parse(checkOutStr);

                if (!checkOut.after(checkIn)) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    sendError(out, "Check-out date must be after check-in date.");
                    return;
                }

                boolean available = reservationService.isRoomAvailableByName(roomType, checkIn, checkOut);
                long nights = (checkOut.getTime() - checkIn.getTime()) / (1000 * 60 * 60 * 24);
                BigDecimal rate = reservationService.getRateForRoomByName(roomType, null);
                BigDecimal subtotal = rate.multiply(BigDecimal.valueOf(nights));
                BigDecimal total = subtotal.multiply(new BigDecimal("1.10"))
                        .setScale(2, java.math.RoundingMode.HALF_UP);

                Map<String, Object> response = new HashMap<>();
                response.put("available", available);
                response.put("ratePerNight", rate);
                response.put("nights", nights);
                response.put("estimatedTotal", total);
                if (!available) {
                    response.put("message", "No rooms of type '" + roomType + "' are available.");
                }
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/all".equals(pathInfo)) {
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                List<Reservation> reservations = (user.getRole() == User.Role.admin
                        || user.getRole() == User.Role.staff)
                                ? reservationService.getAllReservations()
                                : reservationService.getUserReservations(user.getUserId());

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("reservations", reservations);
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/search".equals(pathInfo)) {
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                String guestName = req.getParameter("guestName");
                String idParam = req.getParameter("reservationId");
                Integer reservationId = idParam != null && !idParam.isEmpty() ? Integer.parseInt(idParam) : null;

                List<Reservation> reservations;
                if (reservationId != null) {
                    Reservation r = reservationService.getReservationById(reservationId);
                    if (user.getRole() == User.Role.customer && !r.getUserId().equals(user.getUserId())) {
                        throw new RuntimeException("Access denied");
                    }
                    reservations = List.of(r);
                } else if (guestName != null
                        && (user.getRole() == User.Role.admin || user.getRole() == User.Role.staff)) {
                    reservations = reservationService.searchReservationsByGuestName(guestName);
                } else if (user.getRole() == User.Role.customer) {
                    reservations = reservationService.getUserReservations(user.getUserId());
                } else {
                    reservations = reservationService.getAllReservations();
                }

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("reservations", reservations);
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/\\d+/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[1]);
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                Reservation reservation = reservationService.getReservationById(id);
                if (user.getRole() == User.Role.customer && !reservation.getUserId().equals(user.getUserId())) {
                    throw new RuntimeException("Access denied");
                }

                List<ReservationRoom> rooms = reservationService.getReservationRooms(id);
                List<Expense> expenses = expenseService.getExpensesByReservationId(id);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("reservation", reservation);
                response.put("rooms", rooms);
                response.put("expenses", expenses);
                out.print(objectMapper.writeValueAsString(response));

            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                sendError(out, "Endpoint not found: " + pathInfo);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if ("/add".equals(pathInfo)) {
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                Map<String, Object> requestBody = objectMapper.readValue(req.getInputStream(), Map.class);
                Reservation reservation = new Reservation();
                reservation.setGuestName((String) requestBody.get("guestName"));
                reservation.setContactNumber((String) requestBody.get("contactNumber"));
                reservation.setAddress((String) requestBody.get("address"));

                String roomTypeStr = (String) requestBody.get("roomType");
                try {
                    reservation.setRoomType(Reservation.RoomType.valueOf(roomTypeStr));
                } catch (IllegalArgumentException e) {
                    reservation.setRoomType(Reservation.RoomType.Single);
                }

                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                if (requestBody.get("checkIn") != null)
                    reservation.setCheckIn(sdf.parse((String) requestBody.get("checkIn")));
                if (requestBody.get("checkOut") != null)
                    reservation.setCheckOut(sdf.parse((String) requestBody.get("checkOut")));
                if (requestBody.get("roomId") != null)
                    reservation.setRoomId(((Number) requestBody.get("roomId")).intValue());

                BigDecimal originalAdvance = null;

                if (user.getRole() == User.Role.customer) {
                    reservation.setStatus(Reservation.ReservationStatus.pending);
                    reservation.setAdvancePayment(BigDecimal.ZERO);
                    reservation.setUserId(user.getUserId());
                    reservation.setGuestName(user.getName());
                    reservation.setContactNumber(user.getContactNumber());
                    reservation.setAddress(user.getAddress());
                } else {
                    if (requestBody.get("advancePayment") != null) {
                        originalAdvance = new BigDecimal(requestBody.get("advancePayment").toString());
                        reservation.setAdvancePayment(originalAdvance);
                    }
                    if (reservation.getUserId() == null) {
                        reservation.setUserId(user.getUserId());
                    }
                }

                Reservation created = reservationService.createReservation(reservation);

                if (requestBody.get("roomIds") != null && requestBody.get("roomIds") instanceof List) {
                    List<Integer> roomIds = new ArrayList<>();
                    for (Object id : (List<?>) requestBody.get("roomIds")) {
                        if (id instanceof Number)
                            roomIds.add(((Number) id).intValue());
                    }
                    if (!roomIds.isEmpty()) {
                        reservationService.saveReservationRooms(created.getReservationId(), roomIds);
                        BigDecimal newTotal = reservationService.calculateRoomsTotalCost(created.getReservationId());
                        created.setTotalCost(newTotal);

                        if (originalAdvance != null
                                && (user.getRole() == User.Role.admin || user.getRole() == User.Role.staff)) {
                            BigDecimal correctedAdvance = originalAdvance.compareTo(newTotal) > 0 ? newTotal
                                    : originalAdvance;
                            created.setAdvancePayment(correctedAdvance);
                        }
                        created = reservationService.saveReservation(created);
                    }
                }

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Reservation created successfully!");
                response.put("reservation", created);
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/\\d+/pay-balance/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[1]);
                User user = getAuthenticatedUser(req);
                if (user == null || (user.getRole() != User.Role.admin && user.getRole() != User.Role.staff))
                    throw new RuntimeException("Unauthorized. Admin or Staff access required.");

                Map<String, Object> requestBody = objectMapper.readValue(req.getInputStream(), Map.class);
                BigDecimal amount = new BigDecimal(requestBody.get("amount").toString());

                Reservation updated = reservationService.payBalance(id, amount);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Payment recorded successfully!");
                response.put("reservation", updated);
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/\\d+/payment-proof/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[1]);
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                Reservation reservation = reservationService.getReservationById(id);
                if (user.getRole() == User.Role.customer
                        && (reservation.getUserId() == null || !reservation.getUserId().equals(user.getUserId()))) {
                    throw new RuntimeException("Access denied");
                }

                Part filePart = req.getPart("file");
                if (filePart == null || filePart.getSize() == 0)
                    throw new RuntimeException("File is empty");

                String uploadDir = "uploads/payment-proofs";
                Path uploadPath = Paths.get(uploadDir);
                if (!Files.exists(uploadPath))
                    Files.createDirectories(uploadPath);

                String originalName = filePart.getSubmittedFileName() != null ? filePart.getSubmittedFileName()
                        : "proof";
                String cleanName = originalName.replaceAll("[^a-zA-Z0-9\\.\\-_]", "_");
                String filename = "reservation-" + id + "-" + System.currentTimeMillis() + "-" + cleanName;
                Path target = uploadPath.resolve(filename);
                Files.copy(filePart.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);

                reservation.setPaymentProofUrl("/uploads/payment-proofs/" + filename);
                reservationService.saveReservation(reservation);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Payment proof uploaded successfully");
                response.put("url", reservation.getPaymentProofUrl());
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                sendError(out, "Endpoint not found: " + pathInfo);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handleUpdateOrCancel(req, resp);
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        if (pathInfo != null && pathInfo.matches("/delete/\\d+/?")) {
            Integer id = Integer.parseInt(pathInfo.split("/")[2]);
            doCancelReservation(req, resp, id);
        } else {
            resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            sendError(out, "Endpoint not found: " + pathInfo);
        }
    }

    private void handleUpdateOrCancel(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/confirm/\\d+/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[2]);
                User user = getAuthenticatedUser(req);
                if (user == null || (user.getRole() != User.Role.admin && user.getRole() != User.Role.staff))
                    throw new RuntimeException("Only Admin or Staff can confirm");

                Reservation reservation = reservationService.getReservationById(id);
                reservation.setStatus(Reservation.ReservationStatus.confirmed);
                reservationService.saveReservation(reservation);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Reservation confirmed");
                response.put("reservation", reservation);
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/cancel/\\d+/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[2]);
                doCancelReservation(req, resp, id);

            } else if (pathInfo != null && pathInfo.matches("/update/\\d+/?")) {
                Integer id = Integer.parseInt(pathInfo.split("/")[2]);
                User user = getAuthenticatedUser(req);
                if (user == null)
                    throw new RuntimeException("Please login first");

                Reservation existing = reservationService.getReservationById(id);
                if (user.getRole() == User.Role.customer && !existing.getUserId().equals(user.getUserId())) {
                    throw new RuntimeException("Access denied");
                }

                Reservation updatePayload = objectMapper.readValue(req.getInputStream(), Reservation.class);
                Reservation updated = reservationService.updateReservation(id, updatePayload);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Reservation updated successfully");
                response.put("reservation", updated);
                out.print(objectMapper.writeValueAsString(response));

            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                sendError(out, "Endpoint not found: " + pathInfo);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendError(out, e.getMessage());
        }
    }

    private void doCancelReservation(HttpServletRequest req, HttpServletResponse resp, Integer id) throws IOException {
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        try {
            User user = getAuthenticatedUser(req);
            if (user == null)
                throw new RuntimeException("Please login first");

            Reservation existing = reservationService.getReservationById(id);
            if (existing.getStatus() == Reservation.ReservationStatus.cancelled) {
                throw new RuntimeException("Reservation is already cancelled");
            }

            if (user.getRole() == User.Role.customer && !existing.getUserId().equals(user.getUserId())) {
                throw new RuntimeException("Access denied");
            }

            reservationService.cancelReservation(id);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Reservation #" + id + " cancelled successfully");
            out.print(objectMapper.writeValueAsString(response));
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
}
