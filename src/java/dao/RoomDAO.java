package dao;

import util.HibernateUtil;
import model.Room;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;
import java.util.Optional;

public class RoomDAO {

    public Room save(Room room) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.saveOrUpdate(room);
            transaction.commit();
            return room;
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

    public boolean existsById(Integer id) {
        return findById(id).isPresent();
    }

    public void deleteById(Integer id) {
        findById(id).ifPresent(this::delete);
    }

    public void delete(Room room) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.delete(room);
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

    public Optional<Room> findById(Integer id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Room room = session.get(Room.class, id);
            return Optional.ofNullable(room);
        }
    }

    public List<Room> findAll() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("from Room", Room.class).list();
        }
    }

    public List<Room> findByRoomTypeAndIsAvailable(String roomType, Boolean isAvailable) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session
                    .createQuery("from Room r where r.typeConfig.typeName = :roomType and r.isAvailable = :isAvailable",
                            Room.class)
                    .setParameter("roomType", roomType)
                    .setParameter("isAvailable", isAvailable)
                    .list();
        }
    }

    public Optional<Room> findFirstByRoomTypeAndIsAvailable(String roomType, Boolean isAvailable) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Room room = session
                    .createQuery("from Room r where r.typeConfig.typeName = :roomType and r.isAvailable = :isAvailable",
                            Room.class)
                    .setParameter("roomType", roomType)
                    .setParameter("isAvailable", isAvailable)
                    .setMaxResults(1)
                    .uniqueResult();
            return Optional.ofNullable(room);
        }
    }

    public Long countAvailableRoomsByType(String roomType) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session
                    .createQuery(
                            "SELECT COUNT(r) FROM Room r WHERE r.typeConfig.typeName = :roomType AND r.isAvailable = true",
                            Long.class)
                    .setParameter("roomType", roomType)
                    .uniqueResult();
        }
    }
}
