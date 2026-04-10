package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Payment;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class PaymentDAO {

    private static final Logger logger = LoggerFactory.getLogger(PaymentDAO.class);

    public PaymentDAO() {
    }

    public String createPayment(Payment payment) throws SQLException {
        if (payment.getPaymentId() == null) {
            payment.setPaymentId(UUID.randomUUID().toString());
        }

        String sql = "INSERT INTO payments (payment_id, booking_id, invoice_id, user_id, amount, payment_method, transaction_id, status, payment_date, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, payment.getPaymentId());
            stmt.setString(2, payment.getBookingId());
            stmt.setString(3, payment.getInvoiceId());
            stmt.setString(4, payment.getUserId());
            stmt.setDouble(5, payment.getAmount());
            stmt.setString(6, payment.getPaymentMethod());
            stmt.setString(7, payment.getTransactionId());
            stmt.setString(8, payment.getStatus());
            stmt.setTimestamp(9, payment.getPaymentDate() != null ? new Timestamp(payment.getPaymentDate().getTime()) : new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(10, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(11, new Timestamp(System.currentTimeMillis()));

            stmt.executeUpdate();
            logger.info("Payment record created: " + payment.getPaymentId());
            return payment.getPaymentId();
        } catch (SQLException e) {
            logger.error("Failed to create payment", e);
            throw e;
        }
    }

    public List<Payment> getPaymentsByUserId(String userId) throws SQLException {
        String sql = "SELECT * FROM payments WHERE user_id = ? ORDER BY payment_date DESC";
        List<Payment> payments = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    payments.add(mapToPayment(rs));
                }
            }
        } catch (SQLException e) {
            logger.error("Failed to get payments for user: " + userId, e);
            throw e;
        }
        return payments;
    }

    private Payment mapToPayment(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getString("payment_id"));
        p.setBookingId(rs.getString("booking_id"));
        p.setInvoiceId(rs.getString("invoice_id"));
        p.setUserId(rs.getString("user_id"));
        p.setAmount(rs.getDouble("amount"));
        p.setPaymentMethod(rs.getString("payment_method"));
        p.setTransactionId(rs.getString("transaction_id"));
        p.setStatus(rs.getString("status"));
        p.setPaymentDate(rs.getTimestamp("payment_date"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        return p;
    }
}
