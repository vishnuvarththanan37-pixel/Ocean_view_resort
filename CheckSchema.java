import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

public class CheckSchema {
    public static void main(String[] args) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/ocean_view_resort?useSSL=false&serverTimezone=UTC", "root", "root");
            Statement stmt = con.createStatement();

            System.out.println("Disabling FK checks...");
            stmt.executeUpdate("SET FOREIGN_KEY_CHECKS = 0;");

            System.out.println("Dropping table...");
            stmt.executeUpdate("DROP TABLE IF EXISTS room_type_configs");

            System.out.println("Recreating table...");
            stmt.executeUpdate("CREATE TABLE `room_type_configs` (" +
                    "`type_id` int NOT NULL AUTO_INCREMENT," + // changed from id to type_id to match rooms table
                                                               // foreign key
                    "`type_name` varchar(255) NOT NULL," +
                    "`rate_per_night` decimal(10,2) NOT NULL," +
                    "`max_occupancy` int NOT NULL," +
                    "`description` varchar(255) DEFAULT NULL," +
                    "PRIMARY KEY (`type_id`)," +
                    "UNIQUE KEY `UK_type_name` (`type_name`)" +
                    ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;");

            System.out.println("Inserting data...");
            stmt.executeUpdate(
                    "INSERT INTO room_type_configs (type_name, rate_per_night, max_occupancy, description) VALUES " +
                            "('Single', 1000.00, 1, 'Cozy single room with ocean view')," +
                            "('Double', 5000.00, 2, 'Spacious double room with ocean view')," +
                            "('Suite', 10000.00, 4, 'Luxurious suite with premium ocean view')," +
                            "('Family', 8000.00, 4, 'Spacious family room with two beds')," +
                            "('Deluxe', 15000.00, 4, 'Extra large deluxe room with premium features');");

            System.out.println("Re-enabling FK checks...");
            stmt.executeUpdate("SET FOREIGN_KEY_CHECKS = 1;");

            System.out.println("Database fixed successfully!");
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
