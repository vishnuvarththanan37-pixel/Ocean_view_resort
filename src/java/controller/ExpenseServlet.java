package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import model.Expense;
import model.User;
import service.AuthService;
import service.ExpenseService;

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

@WebServlet("/expenses/*")
public class ExpenseServlet extends HttpServlet {

    private ExpenseService expenseService = new ExpenseService();
    private AuthService authService = new AuthService();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/reservation/\\d+/?")) {
                Integer reservationId = Integer.parseInt(pathInfo.split("/")[2]);

                User user = getAuthenticatedUser(req);
                if (user == null || (user.getRole() != User.Role.admin && user.getRole() != User.Role.staff)) {
                    resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    sendError(out, "Unauthorized. Admin or Staff access required.");
                    return;
                }

                Expense expense = objectMapper.readValue(req.getInputStream(), Expense.class);
                Expense saved = expenseService.addExpense(reservationId, expense);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Expense added successfully");
                response.put("expense", saved);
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
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/reservation/\\d+/?")) {
                Integer reservationId = Integer.parseInt(pathInfo.split("/")[2]);

                User user = getAuthenticatedUser(req);
                if (user == null) {
                    resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    sendError(out, "Please login first");
                    return;
                }

                List<Expense> expenses = expenseService.getExpensesByReservationId(reservationId);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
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
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            if (pathInfo != null && pathInfo.matches("/\\d+/?")) {
                Integer expenseId = Integer.parseInt(pathInfo.split("/")[1]);

                User user = getAuthenticatedUser(req);
                if (user == null || (user.getRole() != User.Role.admin && user.getRole() != User.Role.staff)) {
                    resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    sendError(out, "Unauthorized. Admin or Staff access required.");
                    return;
                }

                expenseService.deleteExpense(expenseId);

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("message", "Expense deleted successfully");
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
