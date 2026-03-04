import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Statement;

public class CheckTableStructure {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/ocean_view_resort?useSSL=false&serverTimezone=UTC", "root", "root");
            Statement stmt = con.createStatement();

            System.out.println("Checking structure of 'reservations' table:");
            ResultSet rs = stmt.executeQuery("DESCRIBE reservations");
            while (rs.next()) {
                System.out.println(String.format("Field: %s, Type: %s, Null: %s, Key: %s, Default: %s, Extra: %s",
                        rs.getString("Field"), rs.getString("Type"), rs.getString("Null"),
                        rs.getString("Key"), rs.getString("Default"), rs.getString("Extra")));
            }
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
