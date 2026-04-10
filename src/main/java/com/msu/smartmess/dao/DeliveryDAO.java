package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Delivery;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class DeliveryDAO {

    private static final Logger logger = LoggerFactory.getLogger(DeliveryDAO.class);

    public DeliveryDAO() {
    }

    /**
     * Create a new delivery
     */
    public String createDelivery(Delivery delivery) throws SQLException {
        if (delivery.getDeliveryId() == null) {
            delivery.setDeliveryId(UUID.randomUUID().toString());
        }

        String sql = "INSERT INTO deliveries (delivery_id, booking_id, status, estimated_time, actual_delivery_time, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, delivery.getDeliveryId());
            stmt.setString(2, delivery.getBookingId());
            stmt.setString(3, delivery.getStatus());
            stmt.setTimestamp(4,
                    delivery.getEstimatedTime() != null ? new Timestamp(delivery.getEstimatedTime().getTime()) : null);
            stmt.setTimestamp(5,
                    delivery.getActualDeliveryTime() != null ? new Timestamp(delivery.getActualDeliveryTime().getTime())
                            : null);
            stmt.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));

            stmt.executeUpdate();

            logger.info("Delivery created successfully: " + delivery.getDeliveryId());
            return delivery.getDeliveryId();
        } catch (SQLException e) {
            logger.error("Failed to create delivery", e);
            throw e;
        }
    }

    /**
     * Get delivery by booking ID
     */
    public Delivery getDeliveryByBookingId(String bookingId) throws SQLException {
        String sql = "SELECT * FROM deliveries WHERE booking_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, bookingId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToDelivery(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get delivery for booking: " + bookingId, e);
            throw e;
        }
    }

    public List<Delivery> getDeliveriesByHall(String hallId) throws SQLException {
        String sql = "SELECT d.* FROM deliveries d JOIN bookings b ON d.booking_id = b.booking_id WHERE b.hall_id = ?";
        List<Delivery> deliveries = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, hallId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    deliveries.add(mapToDelivery(rs));
                }
            }
            return deliveries;
        } catch (SQLException e) {
            logger.error("Failed to get deliveries for hall: " + hallId, e);
            throw e;
        }
    }

    /**
     * Get delivery by ID
     */
    public Delivery getDeliveryById(String deliveryId) throws SQLException {
        String sql = "SELECT * FROM deliveries WHERE delivery_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, deliveryId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToDelivery(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get delivery by ID: " + deliveryId, e);
            throw e;
        }
    }

    /**
     * Update delivery status
     */
    public void updateDeliveryStatus(String deliveryId, String status, String updatedBy) throws SQLException {
        String sql = "UPDATE deliveries SET status = ?, updated_at = ? WHERE delivery_id = ?";
        // TODO: Insert into delivery_status_history table

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            stmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            stmt.setString(3, deliveryId);

            stmt.executeUpdate();
            logger.info("Delivery status updated: " + deliveryId + " -> " + status);
        } catch (SQLException e) {
            logger.error("Failed to update delivery status: " + deliveryId, e);
            throw e;
        }
    }

    /**
     * Map ResultSet to Delivery object
     */
    private Delivery mapToDelivery(ResultSet rs) throws SQLException {
        Delivery delivery = new Delivery();
        delivery.setDeliveryId(rs.getString("delivery_id"));
        delivery.setBookingId(rs.getString("booking_id"));
        delivery.setStatus(rs.getString("status"));
        delivery.setEstimatedTime(rs.getTimestamp("estimated_time"));
        delivery.setActualDeliveryTime(rs.getTimestamp("actual_delivery_time"));
        delivery.setCreatedAt(rs.getTimestamp("created_at"));
        delivery.setUpdatedAt(rs.getTimestamp("updated_at"));
        return delivery;
    }
}
