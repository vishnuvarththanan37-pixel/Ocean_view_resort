import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class CleanupDatabase {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/ocean_view_resort?useSSL=false&serverTimezone=UTC", "root", "root");
            Statement stmt = con.createStatement();

            System.out.println("Dropping redundant columns from 'reservations' table...");
            try {
                stmt.executeUpdate("ALTER TABLE reservations DROP COLUMN reservationId;");
            } catch (Exception e) {
            }

            System.out.println("Cleanup completed!");
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
