import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

public class CheckRooms {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/ocean_view_resort?useSSL=false&serverTimezone=UTC", "root", "root");
            Statement stmt = con.createStatement();

            System.out.println("Checking schema...");
            ResultSet rs = stmt.executeQuery("SHOW CREATE TABLE rooms");
            if (rs.next()) {
                System.out.println(rs.getString(2));
            }

            System.out.println("\nChecking data...");
            rs = stmt.executeQuery("SELECT room_id, room_number, room_type FROM rooms LIMIT 5");
            while (rs.next()) {
                System.out.println("ID: " + rs.getInt("room_id") + " No: " + rs.getString("room_number") + " Type: "
                        + rs.getString("room_type"));
            }

            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
