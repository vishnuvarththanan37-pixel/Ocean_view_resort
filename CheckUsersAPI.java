import service.AuthService;
import model.User;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.List;

public class CheckUsersAPI {
    public static void main(String[] args) {
        try {
            AuthService authService = new AuthService();
            System.out.println("Fetching users from DB...");
            List<User> users = authService.getAllUsers();
            System.out.println("Users fetched: " + users.size());

            System.out.println("Serializing to JSON...");
            ObjectMapper mapper = new ObjectMapper();
            String json = mapper.writeValueAsString(users);

            System.out.println("Success! JSON length: " + json.length());
            System.out.println(json.substring(0, Math.min(json.length(), 200)));

        } catch (Exception e) {
            System.out.println("\n--- ERROR DURING API CALL ---");
            e.printStackTrace();
        }
    }
}
