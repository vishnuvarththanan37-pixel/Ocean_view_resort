package service;

import dao.ExpenseDAO;
import dao.ReservationDAO;
import model.Expense;
import model.Reservation;

import java.math.BigDecimal;
import java.util.List;

public class ExpenseService {
    private ExpenseDAO expenseDAO = new ExpenseDAO();
    private ReservationDAO reservationDAO = new ReservationDAO();
    private ReservationService reservationService = new ReservationService();

    public Expense addExpense(Integer reservationId, Expense expense) {
        Reservation reservation = reservationDAO.findById(reservationId)
                .orElseThrow(() -> new RuntimeException("Reservation not found"));

        if (reservation.getStatus() == Reservation.ReservationStatus.cancelled) {
            throw new RuntimeException("Cannot add expenses to a cancelled reservation");
        }

        expense.setReservationId(reservationId);
        expenseDAO.save(expense);

        // Recalculate total cost including expenses
        recalculateReservationTotal(reservationId);

        return expense;
    }

    public List<Expense> getExpensesByReservationId(Integer reservationId) {
        return expenseDAO.findByReservationId(reservationId);
    }

    public void deleteExpense(Integer expenseId) {
        Expense expense = expenseDAO.findById(expenseId)
                .orElseThrow(() -> new RuntimeException("Expense not found"));

        Integer reservationId = expense.getReservationId();
        expenseDAO.delete(expense);

        // Recalculate total cost
        recalculateReservationTotal(reservationId);
    }

    private void recalculateReservationTotal(Integer reservationId) {
        Reservation reservation = reservationDAO.findById(reservationId)
                .orElseThrow(() -> new RuntimeException("Reservation not found"));

        // Calculate room costs from ReservationRoom table
        BigDecimal roomCost = reservationService.calculateRoomsTotalCost(reservationId);

        // Calculate expenses total
        List<Expense> expenses = expenseDAO.findByReservationId(reservationId);
        BigDecimal expensesTotal = expenses.stream()
                .map(Expense::getAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // Total = room costs + expenses
        BigDecimal newTotal = roomCost.add(expensesTotal);
        reservation.setTotalCost(newTotal);

        // Ensure advance payment doesn't exceed new total
        if (reservation.getAdvancePayment().compareTo(newTotal) > 0) {
            reservation.setAdvancePayment(newTotal);
        }

        reservationDAO.save(reservation);
    }
}
