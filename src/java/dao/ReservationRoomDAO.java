package dao;

import util.HibernateUtil;
import model.ReservationRoom;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;
import java.util.Optional;

public class ReservationRoomDAO {

    public void save(ReservationRoom reservationRoom) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.saveOrUpdate(reservationRoom);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                try {
                    transaction.rollback();
                } catch (Exception rbEx) {
                    System.err.println("Rollback failed: " + rbEx.getMessage());
                }
            }
            throw e;
        }
    }

    public void delete(ReservationRoom reservationRoom) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.delete(reservationRoom);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                try {
                    transaction.rollback();
                } catch (Exception rbEx) {
                    System.err.println("Rollback failed: " + rbEx.getMessage());
                }
            }
            throw e;
        }
    }

    public Optional<ReservationRoom> findById(Integer id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            ReservationRoom reservationRoom = session.get(ReservationRoom.class, id);
            return Optional.ofNullable(reservationRoom);
        }
    }

    public List<ReservationRoom> findAll() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("from ReservationRoom", ReservationRoom.class).list();
        }
    }

    public List<ReservationRoom> findByReservationId(Integer reservationId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session
                    .createQuery("from ReservationRoom r where r.reservationId = :reservationId",
                            ReservationRoom.class)
                    .setParameter("reservationId", reservationId)
                    .list();
        }
    }

    public void deleteByReservationId(Integer reservationId) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.createQuery("delete from ReservationRoom r where r.reservationId = :reservationId")
                    .setParameter("reservationId", reservationId)
                    .executeUpdate();
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                try {
                    transaction.rollback();
                } catch (Exception rbEx) {
                    System.err.println("Rollback failed: " + rbEx.getMessage());
                }
            }
            throw e;
        }
    }
}
