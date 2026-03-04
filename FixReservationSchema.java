import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class FixReservationSchema {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/ocean_view_resort?useSSL=false&serverTimezone=UTC", "root", "root");
            Statement stmt = con.createStatement();

            System.out.println("Altering reservations table to make room_id nullable...");
            stmt.executeUpdate("ALTER TABLE reservations MODIFY COLUMN room_id INT NULL;");

            System.out.println("Database schema updated successfully!");
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
