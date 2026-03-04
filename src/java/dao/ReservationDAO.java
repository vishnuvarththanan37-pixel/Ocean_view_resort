package dao;

import util.HibernateUtil;
import model.Reservation;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.Date;
import java.util.List;
import java.util.Optional;

public class ReservationDAO {

    public void save(Reservation reservation) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.saveOrUpdate(reservation);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                try {
                    transaction.rollback();
                } catch (Exception rbEx) {
                    System.err.println("Rollback failed: " + rbEx.getMessage());
                }
            }
            throw e; // Rethrow so the caller knows it failed!
        }
    }

    public void delete(Reservation reservation) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.delete(reservation);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null)
                transaction.rollback();
            e.printStackTrace();
        }
    }

    public Optional<Reservation> findById(Integer id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Reservation reservation = session.get(Reservation.class, id);
            return Optional.ofNullable(reservation);
        }
    }

    public List<Reservation> findAll() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("from Reservation", Reservation.class).list();
        }
    }

    public List<Reservation> findByUserId(Integer userId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("from Reservation r where r.userId = :userId", Reservation.class)
                    .setParameter("userId", userId)
                    .list();
        }
    }

    public List<Reservation> findByGuestNameContainingIgnoreCase(String guestName) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session
                    .createQuery("from Reservation r where lower(r.guestName) like lower(:guestName)",
                            Reservation.class)
                    .setParameter("guestName", "%" + guestName + "%")
                    .list();
        }
    }

    public List<Reservation> findOverlappingReservations(Reservation.RoomType roomType, Date checkIn, Date checkOut) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("SELECT r FROM Reservation r WHERE r.roomType = :roomType " +
                    "AND r.status = 'confirmed' " +
                    "AND ((r.checkIn <= :checkIn AND r.checkOut > :checkIn) OR " +
                    "(r.checkIn < :checkOut AND r.checkOut >= :checkOut) OR " +
                    "(r.checkIn >= :checkIn AND r.checkOut <= :checkOut))", Reservation.class)
                    .setParameter("roomType", roomType)
                    .setParameter("checkIn", checkIn)
                    .setParameter("checkOut", checkOut)
                    .list();
        }
    }

    public List<Reservation> findOverlappingReservationsByTypeName(String roomTypeName, Date checkIn, Date checkOut) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("SELECT r FROM Reservation r WHERE CAST(r.roomType AS string) = :roomTypeName " +
                    "AND r.status = 'confirmed' " +
                    "AND ((r.checkIn <= :checkIn AND r.checkOut > :checkIn) OR " +
                    "(r.checkIn < :checkOut AND r.checkOut >= :checkOut) OR " +
                    "(r.checkIn >= :checkIn AND r.checkOut <= :checkOut))", Reservation.class)
                    .setParameter("roomTypeName", roomTypeName)
                    .setParameter("checkIn", checkIn)
                    .setParameter("checkOut", checkOut)
                    .list();
        }
    }

    public List<Reservation> findOverlappingReservationsByRoomIds(List<Integer> roomIds, Date checkIn, Date checkOut) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("SELECT r FROM Reservation r WHERE r.roomId IN :roomIds " +
                    "AND r.status = 'confirmed' " +
                    "AND ((r.checkIn <= :checkIn AND r.checkOut > :checkIn) OR " +
                    "(r.checkIn < :checkOut AND r.checkOut >= :checkOut) OR " +
                    "(r.checkIn >= :checkIn AND r.checkOut <= :checkOut))", Reservation.class)
                    .setParameterList("roomIds", roomIds)
                    .setParameter("checkIn", checkIn)
                    .setParameter("checkOut", checkOut)
                    .list();
        }
    }
}
