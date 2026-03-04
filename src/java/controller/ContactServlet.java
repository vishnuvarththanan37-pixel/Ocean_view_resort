package controller;

import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/contact")
public class ContactServlet extends HttpServlet {

    private ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        PrintWriter out = resp.getWriter();

        try {
            Map<String, String> payload = objectMapper.readValue(req.getInputStream(), Map.class);
            String name = payload.getOrDefault("name", "").trim();
            String email = payload.getOrDefault("email", "").trim();
            String message = payload.getOrDefault("message", "").trim();

            if (name.isEmpty() || email.isEmpty() || message.isEmpty()) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                Map<String, Object> error = new HashMap<>();
                error.put("success", false);
                error.put("message", "Name, email and message are required");
                out.print(objectMapper.writeValueAsString(error));
                return;
            }

            System.out.printf("New contact message from %s <%s>:%n%s%n", name, email, message);

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Your message has been received. We will get back to you soon.");
            out.print(objectMapper.writeValueAsString(response));
        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            Map<String, Object> error = new HashMap<>();
            error.put("success", false);
            error.put("message", e.getMessage());
            out.print(objectMapper.writeValueAsString(error));
        }
    }
}
