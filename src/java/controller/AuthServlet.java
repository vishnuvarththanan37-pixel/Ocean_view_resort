package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import model.User;
import service.AuthService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/auth/*")
public class AuthServlet extends HttpServlet {

    private AuthService authService = new AuthService();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        if (pathInfo == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try {
            if ("/register".equals(pathInfo)) {
                User user = objectMapper.readValue(req.getInputStream(), User.class);
                User registeredUser = authService.register(user);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Registration successful");
                response.put("user", registeredUser);
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/login".equals(pathInfo)) {
                Map<String, String> credentials = objectMapper.readValue(req.getInputStream(), Map.class);
                String email = credentials.get("email");
                String password = credentials.get("password");

                String sessionId = authService.login(email, password);
                User user = authService.getCurrentUser(sessionId);
                req.getSession().setAttribute("user", user);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Login successful");
                response.put("sessionId", sessionId);
                response.put("user", user);
                out.print(objectMapper.writeValueAsString(response));

            } else if ("/logout".equals(pathInfo)) {
                String sessionId = req.getHeader("Session-Id");
                if (sessionId != null) {
                    authService.logout(sessionId);
                }
                req.getSession().invalidate();
                Map<String, Object> response = new HashMap<>();

                response.put("success", true);
                response.put("message", "Logout successful");
                out.print(objectMapper.writeValueAsString(response));

            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if ("/login".equals(pathInfo)) {
                // Redirect browser GET requests to the appropriate login page
                User sessionUser = (User) req.getSession().getAttribute("user");
                if (sessionUser != null) {
                    if (sessionUser.getRole() == User.Role.admin) {
                        resp.sendRedirect(req.getContextPath() + "/admin/dashboard.jsp");
                    } else {
                        resp.sendRedirect(req.getContextPath() + "/customer/home.jsp");
                    }
                } else {
                    resp.sendRedirect(req.getContextPath() + "/admin/login.jsp");
                }
                return;

            } else if ("/current-user".equals(pathInfo)) {
                User user = getAuthenticatedUser(req);
                out.print(objectMapper.writeValueAsString(user));

            } else if ("/users".equals(pathInfo)) {
                requireAdmin(req);
                List<User> users = authService.getAllUsers();
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("users", users);
                response.put("total", users.size());
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/users/\\d+")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(7));
                User user = authService.getUserById(id);
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("user", user);
                out.print(objectMapper.writeValueAsString(response));

            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SecurityException e) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        }
    }

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String method = req.getMethod();
        if (method.equalsIgnoreCase("PATCH")) {
            doPatch(req, resp);
        } else {
            super.service(req, resp);
        }
    }

    protected void doPatch(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/users/\\d+/lock")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.split("/")[2]);
                Map<String, Boolean> body = objectMapper.readValue(req.getInputStream(), Map.class);
                boolean locked = body.getOrDefault("locked", true);

                authService.setAccountLocked(id, locked);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Account " + (locked ? "locked" : "unlocked") + " successfully");
                out.print(objectMapper.writeValueAsString(response));

            } else if (pathInfo != null && pathInfo.matches("/users/\\d+/reset-attempts")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.split("/")[2]);

                authService.resetFailedAttempts(id);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Login attempts reset successfully");
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        }
    }

    @Override
    protected void doPut(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/users/\\d+")) {
                requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(7));
                Map<String, String> body = objectMapper.readValue(req.getInputStream(), Map.class);
                User updated = authService.updateUser(id, body);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "User updated successfully");
                response.put("user", updated);
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/users/\\d+")) {
                User me = requireAdmin(req);
                Integer id = Integer.parseInt(pathInfo.substring(7));

                if (me != null && me.getUserId().equals(id)) {
                    throw new RuntimeException("You cannot delete your own account");
                }
                authService.deleteUser(id);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "User #" + id + " deleted successfully");
                out.print(objectMapper.writeValueAsString(response));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(response));
        }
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
        if (user == null) {
            throw new SecurityException("Session expired");
        }
        return user;
    }

    private User requireAdmin(HttpServletRequest req) {
        User user = getAuthenticatedUser(req);
        if (user.getRole() != User.Role.admin) {
            throw new SecurityException("Admin access required");
        }
        return user;
    }
}
