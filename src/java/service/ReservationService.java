package service;

import dao.ReservationDAO;
import dao.ReservationRoomDAO;
import dao.RoomDAO;
import model.Reservation;
import model.ReservationRoom;
import model.Room;
import pattern.RoomFactory;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Date;
import java.util.List;

public class ReservationService {
    private ReservationDAO reservationDAO = new ReservationDAO();
    private RoomDAO roomDAO = new RoomDAO();
    private ReservationRoomDAO reservationRoomDAO = new ReservationRoomDAO();

    public Reservation createReservation(Reservation reservation) {
        if (reservation.getCheckOut().before(reservation.getCheckIn()) ||
                reservation.getCheckOut().equals(reservation.getCheckIn())) {
            throw new RuntimeException("Check-out date must be after check-in date");
        }

        if (!isRoomAvailable(reservation.getRoomType(), reservation.getCheckIn(), reservation.getCheckOut())) {
            throw new RuntimeException("Room not available for the selected dates");
        }

        BigDecimal totalCost = calculateTotalCost(
                reservation.getRoomType(),
                reservation.getCheckIn(),
                reservation.getCheckOut(),
                reservation.getRoomId());
        reservation.setTotalCost(totalCost);

        if (reservation.getAdvancePayment() == null) {
            reservation.setAdvancePayment(BigDecimal.ZERO);
        } else if (reservation.getAdvancePayment().compareTo(totalCost) > 0) {
            reservation.setAdvancePayment(totalCost);
        }

        reservation.setStatus(Reservation.ReservationStatus.pending);

        reservationDAO.save(reservation);
        return reservation;
    }

    public List<Reservation> getAllReservations() {
        return reservationDAO.findAll();
    }

    public List<Reservation> getUserReservations(Integer userId) {
        return reservationDAO.findByUserId(userId);
    }

    public Reservation getReservationById(Integer reservationId) {
        return reservationDAO.findById(reservationId)
                .orElseThrow(() -> new RuntimeException("Reservation not found"));
    }

    public List<Reservation> searchReservationsByGuestName(String guestName) {
        return reservationDAO.findByGuestNameContainingIgnoreCase(guestName);
    }

    public Reservation updateReservation(Integer reservationId, Reservation updatedReservation) {
        Reservation existing = getReservationById(reservationId);

        if (updatedReservation.getCheckIn() != null && updatedReservation.getCheckOut() != null) {
            if (updatedReservation.getCheckOut().before(updatedReservation.getCheckIn()) ||
                    updatedReservation.getCheckOut().equals(updatedReservation.getCheckIn())) {
                throw new RuntimeException("Check-out date must be after check-in date");
            }

            Reservation.RoomType roomType = updatedReservation.getRoomType() != null ? updatedReservation.getRoomType()
                    : existing.getRoomType();

            if (!isRoomAvailableForUpdate(roomType, updatedReservation.getCheckIn(),
                    updatedReservation.getCheckOut(), reservationId)) {
                throw new RuntimeException("Room not available for the selected dates");
            }

            BigDecimal totalCost = calculateTotalCost(
                    roomType,
                    updatedReservation.getCheckIn(),
                    updatedReservation.getCheckOut(),
                    updatedReservation.getRoomId() != null ? updatedReservation.getRoomId() : existing.getRoomId());
            existing.setTotalCost(totalCost);
        }

        if (updatedReservation.getGuestName() != null)
            existing.setGuestName(updatedReservation.getGuestName());
        if (updatedReservation.getContactNumber() != null)
            existing.setContactNumber(updatedReservation.getContactNumber());
        if (updatedReservation.getAddress() != null)
            existing.setAddress(updatedReservation.getAddress());
        if (updatedReservation.getRoomType() != null)
            existing.setRoomType(updatedReservation.getRoomType());
        if (updatedReservation.getCheckIn() != null)
            existing.setCheckIn(updatedReservation.getCheckIn());
        if (updatedReservation.getCheckOut() != null)
            existing.setCheckOut(updatedReservation.getCheckOut());
        if (updatedReservation.getRoomId() != null)
            existing.setRoomId(updatedReservation.getRoomId());
        if (updatedReservation.getAdvancePayment() != null) {
            BigDecimal ap = updatedReservation.getAdvancePayment();
            if (ap.compareTo(existing.getTotalCost()) > 0) {
                ap = existing.getTotalCost();
            }
            existing.setAdvancePayment(ap);
        }

        reservationDAO.save(existing);
        return existing;
    }

    public Reservation saveReservation(Reservation reservation) {
        reservationDAO.save(reservation);
        return reservation;
    }

    public void cancelReservation(Integer reservationId) {
        Reservation reservation = getReservationById(reservationId);
        reservation.setStatus(Reservation.ReservationStatus.cancelled);
        reservationDAO.save(reservation);
    }

    public Reservation payBalance(Integer reservationId, BigDecimal amount) {
        Reservation reservation = getReservationById(reservationId);
        BigDecimal currentPaid = reservation.getAdvancePayment() != null ? reservation.getAdvancePayment()
                : BigDecimal.ZERO;
        reservation.setAdvancePayment(currentPaid.add(amount));
        reservationDAO.save(reservation);
        return reservation;
    }

    public boolean isRoomAvailableByName(String roomTypeName, Date checkIn, Date checkOut) {
        List<Reservation> overlapping = reservationDAO.findOverlappingReservationsByTypeName(roomTypeName, checkIn,
                checkOut);
        Long availableCount = roomDAO.countAvailableRoomsByType(roomTypeName);
        return overlapping.size() < availableCount;
    }

    public boolean isRoomAvailable(Reservation.RoomType roomType, Date checkIn, Date checkOut) {
        return isRoomAvailableByName(roomType.name(), checkIn, checkOut);
    }

    private boolean isRoomAvailableForUpdate(Reservation.RoomType roomType, Date checkIn, Date checkOut,
            Integer excludeReservationId) {
        List<Reservation> overlapping = reservationDAO.findOverlappingReservationsByTypeName(roomType.name(), checkIn,
                checkOut);
        overlapping.removeIf(r -> r.getReservationId().equals(excludeReservationId));
        Long availableCount = roomDAO.countAvailableRoomsByType(roomType.name());
        return overlapping.size() < availableCount;
    }

    public BigDecimal calculateTotalCost(Reservation.RoomType roomType, Date checkIn, Date checkOut, Integer roomId) {
        BigDecimal ratePerNight = getRateForRoom(roomType, roomId);

        long diffInMillis = checkOut.getTime() - checkIn.getTime();
        long nights = diffInMillis / (1000 * 60 * 60 * 24);

        BigDecimal baseCost = ratePerNight.multiply(new BigDecimal(nights));
        BigDecimal tax = baseCost.multiply(new BigDecimal("0.10"));
        BigDecimal totalCost = baseCost.add(tax);

        return totalCost.setScale(2, RoundingMode.HALF_UP);
    }

    public BigDecimal getRateForRoom(Reservation.RoomType roomType, Integer roomId) {
        return getRateForRoomByName(roomType.name(), roomId);
    }

    public BigDecimal getRateForRoomByName(String roomTypeName, Integer roomId) {
        if (roomId != null) {
            Room room = roomDAO.findById(roomId)
                    .orElseThrow(() -> new RuntimeException("Room not found for id " + roomId));
            if (room.getRatePerNight() != null) {
                return room.getRatePerNight();
            }
        }
        return roomDAO.findFirstByRoomTypeAndIsAvailable(roomTypeName, true)
                .map(Room::getRatePerNight)
                .orElse(RoomFactory.getRateForRoomType(roomTypeName));
    }

    public void saveReservationRooms(Integer reservationId, List<Integer> roomIds) {
        reservationRoomDAO.deleteByReservationId(reservationId);

        if (roomIds == null || roomIds.isEmpty()) {
            return;
        }

        for (Integer roomId : roomIds) {
            Room room = roomDAO.findById(roomId)
                    .orElseThrow(() -> new RuntimeException("Room not found: " + roomId));

            ReservationRoom rr = new ReservationRoom();
            rr.setReservationId(reservationId);
            rr.setRoomId(roomId);
            rr.setRoomType(room.getRoomType());
            rr.setRatePerNight(room.getRatePerNight());
            reservationRoomDAO.save(rr);
        }
    }

    public List<ReservationRoom> getReservationRooms(Integer reservationId) {
        return reservationRoomDAO.findByReservationId(reservationId);
    }

    public BigDecimal calculateRoomsTotalCost(Integer reservationId) {
        Reservation reservation = getReservationById(reservationId);
        List<ReservationRoom> rooms = reservationRoomDAO.findByReservationId(reservationId);

        if (rooms.isEmpty()) {
            return calculateTotalCost(
                    reservation.getRoomType(),
                    reservation.getCheckIn(),
                    reservation.getCheckOut(),
                    reservation.getRoomId());
        }

        long diffInMillis = reservation.getCheckOut().getTime() - reservation.getCheckIn().getTime();
        long nights = diffInMillis / (1000 * 60 * 60 * 24);

        BigDecimal totalBaseCost = BigDecimal.ZERO;
        for (ReservationRoom rr : rooms) {
            BigDecimal roomCost = rr.getRatePerNight().multiply(new BigDecimal(nights));
            totalBaseCost = totalBaseCost.add(roomCost);
        }

        BigDecimal tax = totalBaseCost.multiply(new BigDecimal("0.10"));
        return totalBaseCost.add(tax).setScale(2, RoundingMode.HALF_UP);
    }
}
