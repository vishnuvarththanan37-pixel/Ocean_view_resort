package dao;

import util.HibernateUtil;
import model.RoomTypeConfig;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;
import java.util.Optional;

public class RoomTypeConfigDAO {

    public RoomTypeConfig save(RoomTypeConfig config) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.saveOrUpdate(config);
            transaction.commit();
            return config;
        } catch (Exception e) {
            if (transaction != null)
                transaction.rollback();
            e.printStackTrace();
            return null;
        }
    }

    public boolean existsById(Integer id) {
        return findById(id).isPresent();
    }

    public void deleteById(Integer id) {
        findById(id).ifPresent(this::delete);
    }

    public void delete(RoomTypeConfig config) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            transaction = session.beginTransaction();
            session.delete(config);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null)
                transaction.rollback();
            e.printStackTrace();
        }
    }

    public Optional<RoomTypeConfig> findById(Integer id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            RoomTypeConfig config = session.get(RoomTypeConfig.class, id);
            return Optional.ofNullable(config);
        }
    }

    public List<RoomTypeConfig> findAll() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("from RoomTypeConfig", RoomTypeConfig.class).list();
        }
    }

    public Optional<RoomTypeConfig> findByTypeName(String typeName) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            RoomTypeConfig config = session
                    .createQuery("from RoomTypeConfig c where c.typeName = :typeName", RoomTypeConfig.class)
                    .setParameter("typeName", typeName)
                    .uniqueResult();
            return Optional.ofNullable(config);
        }
    }

    public boolean existsByTypeName(String typeName) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Long count = session
                    .createQuery("select count(c) from RoomTypeConfig c where c.typeName = :typeName", Long.class)
                    .setParameter("typeName", typeName)
                    .uniqueResult();
            return count != null && count > 0;
        }
    }
}
