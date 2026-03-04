package controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import model.Reservation;
import model.User;
import service.AuthService;
import service.ReservationService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/billing/*")
public class BillingServlet extends HttpServlet {

    private ReservationService reservationService = new ReservationService();
    private AuthService authService = new AuthService();
    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();
        String sessionId = req.getHeader("Session-Id");

        try {
            if (pathInfo != null && pathInfo.matches("/\\d+")) {
                Integer reservationId = Integer.parseInt(pathInfo.substring(1));

                User user = authService.getCurrentUser(sessionId);
                if (user == null) {
                    throw new RuntimeException("Please login first");
                }

                Reservation reservation = reservationService.getReservationById(reservationId);

                // Customers can only view their own bills
                if (user.getRole() == User.Role.customer &&
                        !reservation.getUserId().equals(user.getUserId())) {
                    throw new RuntimeException("Access denied");
                }

                // Calculate cost if not already calculated
                if (reservation.getTotalCost() == null || reservation.getTotalCost().doubleValue() == 0) {
                    reservation.setTotalCost(reservationService.calculateTotalCost(
                            reservation.getRoomType(),
                            reservation.getCheckIn(),
                            reservation.getCheckOut(),
                            reservation.getRoomId()));
                    reservationService.saveReservation(reservation);
                }

                long diffInMillis = reservation.getCheckOut().getTime() - reservation.getCheckIn().getTime();
                long nights = diffInMillis / (1000 * 60 * 60 * 24);

                Map<String, Object> bill = new HashMap<>();
                bill.put("reservationId", reservation.getReservationId());
                bill.put("guestName", reservation.getGuestName());
                bill.put("roomType", reservation.getRoomType());
                bill.put("checkIn", reservation.getCheckIn());
                bill.put("checkOut", reservation.getCheckOut());
                bill.put("nights", nights);
                bill.put("totalCost", reservation.getTotalCost());
                bill.put("status", reservation.getStatus());

                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("bill", bill);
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
}
