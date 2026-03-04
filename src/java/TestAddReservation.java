import dao.ReservationDAO;
import dao.ReservationRoomDAO;
import dao.RoomDAO;
import model.Reservation;
import model.ReservationRoom;
import model.Room;
import service.ReservationService;
import util.HibernateUtil;
import java.math.BigDecimal;
import java.util.Arrays;
import java.util.Date;
import java.util.List;

public class TestAddReservation {
    public static void main(String[] args) {
        try {
            ReservationService reservationService = new ReservationService();

            Reservation reservation = new Reservation();
            reservation.setGuestName("Test Guest");
            reservation.setContactNumber("1234567890");
            reservation.setAddress("Test Address");
            reservation.setRoomType(Reservation.RoomType.Single);
            reservation.setCheckIn(new Date());
            reservation.setCheckOut(new Date(System.currentTimeMillis() + 86400000));
            reservation.setUserId(1); // Assuming user 1 exists

            System.out.println("Creating reservation...");
            Reservation created = reservationService.createReservation(reservation);
            System.out.println("Reservation created with ID: " + created.getReservationId());

            List<Integer> roomIds = Arrays.asList(1, 2); // Assuming rooms 1 and 2 exist

            System.out.println("Saving reservation rooms...");
            reservationService.saveReservationRooms(created.getReservationId(), roomIds);

            System.out.println("Calculating rooms total cost...");
            BigDecimal newTotal = reservationService.calculateRoomsTotalCost(created.getReservationId());
            created.setTotalCost(newTotal);

            System.out.println("Saving final reservation...");
            created = reservationService.saveReservation(created);

            System.out.println("Success! Final total cost: " + created.getTotalCost());

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            HibernateUtil.shutdown();
        }
    }
}
