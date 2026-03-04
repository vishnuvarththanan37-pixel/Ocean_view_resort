package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import dao.RoomTypeConfigDAO;
import model.RoomTypeConfig;
import model.User;
import service.AuthService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@WebServlet(urlPatterns = { "/rooms/types", "/rooms/types/*" })
public class RoomTypeConfigServlet extends HttpServlet {

    private RoomTypeConfigDAO roomTypeConfigDAO = new RoomTypeConfigDAO();
    private AuthService authService = new AuthService();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo == null || pathInfo.equals("/") || pathInfo.equals("/all")) {
                List<RoomTypeConfig> types = roomTypeConfigDAO.findAll();
                if (types.isEmpty()) {
                    seedDefaults();
                    types = roomTypeConfigDAO.findAll();
                }
                List<Map<String, Object>> formattedTypes = types.stream().map(rt -> {
                    Map<String, Object> map = new HashMap<>();
                    map.put("id", rt.getId());
                    map.put("typeName", rt.getTypeName());
                    map.put("ratePerNight", rt.getRatePerNight());
                    map.put("maxOccupancy", rt.getMaxOccupancy());
                    map.put("description", rt.getDescription());
                    return map;
                }).collect(java.util.stream.Collectors.toList());

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("roomTypes", formattedTypes);
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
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
            if ("/seed".equals(pathInfo)) {
                requireAdmin(req);
                seedDefaults();
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Default room types seeded");
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/add".equals(pathInfo)) {
                requireAdmin(req);
                RoomTypeConfig config = objectMapper.readValue(req.getInputStream(), RoomTypeConfig.class);

                if (config.getTypeName() == null || config.getTypeName().isBlank()) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    sendError(out, "Type name is required");
                    return;
                }
                if (roomTypeConfigDAO.existsByTypeName(config.getTypeName())) {
                    resp.setStatus(HttpServletResponse.SC_CONFLICT);
                    sendError(out, "Room type '" + config.getTypeName() + "' already exists");
                    return;
                }
                if (config.getRatePerNight() == null || config.getRatePerNight().compareTo(BigDecimal.ZERO) <= 0) {
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    sendError(out, "Rate per night must be positive");
                    return;
                }
                if (config.getMaxOccupancy() == null || config.getMaxOccupancy() < 1) {
                    config.setMaxOccupancy(2);
                }

                RoomTypeConfig saved = roomTypeConfigDAO.save(config);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room type added successfully");
                response.put("roomType", saved);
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
                RoomTypeConfig updated = objectMapper.readValue(req.getInputStream(), RoomTypeConfig.class);

                Optional<RoomTypeConfig> opt = roomTypeConfigDAO.findById(id);
                if (opt.isEmpty()) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    sendError(out, "Room type not found");
                    return;
                }

                RoomTypeConfig existing = opt.get();
                if (updated.getTypeName() != null && !updated.getTypeName().isBlank())
                    existing.setTypeName(updated.getTypeName());
                if (updated.getRatePerNight() != null)
                    existing.setRatePerNight(updated.getRatePerNight());
                if (updated.getMaxOccupancy() != null)
                    existing.setMaxOccupancy(updated.getMaxOccupancy());
                if (updated.getDescription() != null)
                    existing.setDescription(updated.getDescription());

                RoomTypeConfig saved = roomTypeConfigDAO.save(existing);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room type updated successfully");
                response.put("roomType", saved);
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

                if (!roomTypeConfigDAO.existsById(id)) {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    sendError(out, "Room type not found");
                    return;
                }
                roomTypeConfigDAO.deleteById(id);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Room type deleted successfully");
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

    private void seedDefaults() {
        if (!roomTypeConfigDAO.existsByTypeName("Single"))
            roomTypeConfigDAO.save(new RoomTypeConfig("Single", new BigDecimal("1000.00"), 1,
                    "Comfortable single room with ocean view"));
        if (!roomTypeConfigDAO.existsByTypeName("Double"))
            roomTypeConfigDAO.save(
                    new RoomTypeConfig("Double", new BigDecimal("5000.00"), 2, "Spacious double room with ocean view"));
        if (!roomTypeConfigDAO.existsByTypeName("Suite"))
            roomTypeConfigDAO.save(new RoomTypeConfig("Suite", new BigDecimal("10000.00"), 4,
                    "Luxurious suite with premium ocean view"));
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
