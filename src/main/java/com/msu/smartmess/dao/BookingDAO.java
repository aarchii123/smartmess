package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Booking;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class BookingDAO {

    private static final Logger logger = LoggerFactory.getLogger(BookingDAO.class);

    public BookingDAO() {
    }

    /**
     * Create a new booking
     */
    public String createBooking(Booking booking) throws SQLException {
        if (booking.getBookingId() == null) {
            booking.setBookingId(UUID.randomUUID().toString());
        }

        String sql = "INSERT INTO bookings (booking_id, user_id, menu_id, hall_id, meal_type, booking_date, quantity, status, booking_type, guest_count, special_instructions, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, booking.getBookingId());
            stmt.setString(2, booking.getUserId());
            stmt.setString(3, booking.getMenuId());
            stmt.setString(4, booking.getHallId());
            stmt.setString(5, booking.getMealType());
            stmt.setString(6, booking.getDate()); // Stored as string YYYY-MM-DD
            stmt.setInt(7, booking.getQuantity());
            stmt.setString(8, booking.getStatus());
            stmt.setString(9, booking.getBookingType());

            if (booking.getGuestCount() != null) {
                stmt.setInt(10, booking.getGuestCount());
            } else {
                stmt.setInt(10, 0);
            }

            stmt.setString(11, booking.getSpecialInstructions());
            stmt.setTimestamp(12, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(13, new Timestamp(System.currentTimeMillis()));

            stmt.executeUpdate();

            logger.info("Booking created successfully: " + booking.getBookingId());
            return booking.getBookingId();
        } catch (SQLException e) {
            logger.error("Failed to create booking", e);
            throw e;
        }
    }

    /**
     * Get bookings by user ID
     */
    public List<Booking> getBookingsByUser(String userId) throws SQLException {
        String sql = "SELECT * FROM bookings WHERE user_id = ? ORDER BY created_at DESC";
        List<Booking> bookings = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    bookings.add(mapToBooking(rs));
                }
            }
            return bookings;
        } catch (SQLException e) {
            logger.error("Failed to get bookings for user: " + userId, e);
            throw e;
        }
    }

    /**
     * Get bookings by hall and date
     */
    public List<Booking> getBookingsByHallAndDate(String hallId, String date) throws SQLException {
        String sql = "SELECT * FROM bookings WHERE hall_id = ? AND booking_date = ?";
        List<Booking> bookings = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, hallId);
            stmt.setString(2, date);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    bookings.add(mapToBooking(rs));
                }
            }
            return bookings;
        } catch (SQLException e) {
            logger.error("Failed to get bookings for hall: " + hallId + " date: " + date, e);
            throw e;
        }
    }

    /**
     * Get booking count by hall, date, and meal type
     */
    public Map<String, Integer> getBookingCount(String hallId, String date, String mealType) throws SQLException {
        String sql = "SELECT status, COUNT(*) as count FROM bookings WHERE hall_id = ? AND booking_date = ? AND meal_type = ? GROUP BY status";
        Map<String, Integer> counts = new HashMap<>();

        // Initialize with zeros
        counts.put("total", 0);
        counts.put("pending", 0);
        counts.put("confirmed", 0);
        counts.put("preparing", 0);
        counts.put("ready", 0);
        counts.put("delivered", 0);

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, hallId);
            stmt.setString(2, date);
            stmt.setString(3, mealType);

            int total = 0;
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    String status = rs.getString("status").toLowerCase();
                    int count = rs.getInt("count");
                    counts.put(status, count);
                    total += count;
                }
            }
            counts.put("total", total);
            return counts;
        } catch (SQLException e) {
            logger.error("Failed to get booking count", e);
            throw e;
        }
    }

    /**
     * Get booking by ID
     */
    public Booking getBookingById(String bookingId) throws SQLException {
        String sql = "SELECT * FROM bookings WHERE booking_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, bookingId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToBooking(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get booking by ID: " + bookingId, e);
            throw e;
        }
    }

    /**
     * Update booking status
     */
    public void updateBookingStatus(String bookingId, String status) throws SQLException {
        String sql = "UPDATE bookings SET status = ?, updated_at = ? WHERE booking_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            stmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            stmt.setString(3, bookingId);

            stmt.executeUpdate();
            logger.info("Booking status updated: " + bookingId + " -> " + status);
        } catch (SQLException e) {
            logger.error("Failed to update booking status: " + bookingId, e);
            throw e;
        }
    }

    /**
     * Update booking
     */
    public void updateBooking(Booking booking) throws SQLException {
        String sql = "UPDATE bookings SET menu_id=?, hall_id=?, meal_type=?, booking_date=?, quantity=?, status=?, booking_type=?, guest_count=?, special_instructions=?, updated_at=? WHERE booking_id=?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, booking.getMenuId());
            stmt.setString(2, booking.getHallId());
            stmt.setString(3, booking.getMealType());
            stmt.setString(4, booking.getDate());
            stmt.setInt(5, booking.getQuantity());
            stmt.setString(6, booking.getStatus());
            stmt.setString(7, booking.getBookingType());
            stmt.setInt(8, booking.getGuestCount() != null ? booking.getGuestCount() : 0);
            stmt.setString(9, booking.getSpecialInstructions());
            stmt.setTimestamp(10, new Timestamp(System.currentTimeMillis()));
            stmt.setString(11, booking.getBookingId());

            stmt.executeUpdate();
            logger.info("Booking updated successfully: " + booking.getBookingId());
        } catch (SQLException e) {
            logger.error("Failed to update booking: " + booking.getBookingId(), e);
            throw e;
        }
    }

    /**
     * Map ResultSet to Booking object
     */
    private Booking mapToBooking(ResultSet rs) throws SQLException {
        Booking booking = new Booking();
        booking.setBookingId(rs.getString("booking_id"));
        booking.setUserId(rs.getString("user_id"));
        booking.setMenuId(rs.getString("menu_id"));
        booking.setHallId(rs.getString("hall_id"));
        booking.setMealType(rs.getString("meal_type"));
        booking.setDate(rs.getString("booking_date"));
        booking.setQuantity(rs.getInt("quantity"));
        booking.setStatus(rs.getString("status"));
        booking.setBookingType(rs.getString("booking_type"));
        booking.setGuestCount(rs.getInt("guest_count"));
        booking.setSpecialInstructions(rs.getString("special_instructions"));
        booking.setCreatedAt(rs.getTimestamp("created_at"));
        booking.setUpdatedAt(rs.getTimestamp("updated_at"));

        // Delivery ID is often fetched separately or via join, but for now we keep it
        // simple
        // If delivery table is linked, we might need a separate query or join.
        // For now, assuming direct mapping is enough or handled elsewhere.

        return booking;
    }
}
