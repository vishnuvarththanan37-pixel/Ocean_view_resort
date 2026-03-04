package service;

import dao.UserDAO;
import model.User;
import pattern.SessionManager;
import org.mindrot.jbcrypt.BCrypt;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public class AuthService {

    private UserDAO userDAO = new UserDAO();
    private SessionManager sessionManager = SessionManager.getInstance();

    public User register(User user) {
        if (userDAO.existsByEmail(user.getEmail())) {
            throw new RuntimeException("Email already exists");
        }
        user.setPassword(BCrypt.hashpw(user.getPassword(), BCrypt.gensalt()));
        userDAO.save(user);
        return user;
    }

    public String login(String email, String password) {
        Optional<User> userOpt = userDAO.findByEmail(email);

        if (userOpt.isEmpty()) {
            sessionManager.incrementFailedAttempts(email);
            throw new RuntimeException("Invalid email or password");
        }

        User user = userOpt.get();

        if (Boolean.TRUE.equals(user.getAccountLocked()) || sessionManager.isAccountLocked(email)) {
            throw new RuntimeException("Account is locked due to multiple failed login attempts");
        }

        boolean passwordMatches = false;
        try {
            passwordMatches = BCrypt.checkpw(password, user.getPassword());
        } catch (IllegalArgumentException e) {
            // "Invalid salt version" means the DB hash is NOT a valid BCrypt hash.
            // Check if it's stored as plain-text (legacy)
            if (password.equals(user.getPassword())) {
                passwordMatches = true;
                // Auto-upgrade the plain-text password to BCrypt hash
                user.setPassword(BCrypt.hashpw(password, BCrypt.gensalt()));
                // userDAO.save(user) will happen below in the successful login path
            }
        }

        if (!passwordMatches) {
            sessionManager.incrementFailedAttempts(email);
            int attempts = sessionManager.getFailedAttempts(email);
            if (attempts >= 3) {
                user.setAccountLocked(true);
                userDAO.save(user);
                throw new RuntimeException("Account locked due to 3 failed login attempts");
            }
            throw new RuntimeException("Invalid email or password. Attempts remaining: " + (3 - attempts));
        }

        sessionManager.resetFailedAttempts(email);
        user.setFailedLoginAttempts(0);
        user.setAccountLocked(false);
        userDAO.save(user);

        String sessionId = UUID.randomUUID().toString();
        sessionManager.createSession(sessionId, user);

        return sessionId;
    }

    public void logout(String sessionId) {
        sessionManager.removeSession(sessionId);
    }

    public User getCurrentUser(String sessionId) {
        return sessionManager.getSession(sessionId);
    }

    public boolean isAdmin(String sessionId) {
        User user = sessionManager.getSession(sessionId);
        return user != null && user.getRole() == User.Role.admin;
    }

    // ── Admin user management ─────────────────────────────────────────────────

    public List<User> getAllUsers() {
        return userDAO.findAll();
    }

    public User getUserById(Integer id) {
        return userDAO.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found: " + id));
    }

    public User updateUser(Integer id, Map<String, String> fields) {
        User user = getUserById(id);
        if (fields.containsKey("name") && fields.get("name") != null)
            user.setName(fields.get("name"));
        if (fields.containsKey("email") && fields.get("email") != null) {
            String newEmail = fields.get("email");
            if (!newEmail.equals(user.getEmail()) && userDAO.existsByEmail(newEmail))
                throw new RuntimeException("Email already in use");
            user.setEmail(newEmail);
        }
        if (fields.containsKey("contactNumber") && fields.get("contactNumber") != null)
            user.setContactNumber(fields.get("contactNumber"));
        if (fields.containsKey("address") && fields.get("address") != null)
            user.setAddress(fields.get("address"));
        if (fields.containsKey("role") && fields.get("role") != null) {
            try {
                user.setRole(Enum.valueOf(User.Role.class, fields.get("role").toLowerCase()));
            } catch (IllegalArgumentException e) {
                throw new RuntimeException("Invalid role: " + fields.get("role"));
            }
        }
        userDAO.save(user);
        return user;
    }

    public User setAccountLocked(Integer id, boolean locked) {
        User user = getUserById(id);
        user.setAccountLocked(locked);
        if (!locked) {
            user.setFailedLoginAttempts(0);
            sessionManager.resetFailedAttempts(user.getEmail());
        }
        userDAO.save(user);
        return user;
    }

    public User resetFailedAttempts(Integer id) {
        User user = getUserById(id);
        user.setFailedLoginAttempts(0);
        user.setAccountLocked(false);
        sessionManager.resetFailedAttempts(user.getEmail());
        userDAO.save(user);
        return user;
    }

    public void deleteUser(Integer id) {
        User user = getUserById(id);
        userDAO.delete(user);
    }
}
