package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class UserDAO {

    private static final Logger logger = LoggerFactory.getLogger(UserDAO.class);

    public UserDAO() {
    }

    /**
     * Create a new user in MySQL
     */
    public String createUser(User user) throws SQLException {
        String sql = "INSERT INTO users (user_id, email, prn, password_hash, name, role, hall_id, faculty_id, department_id, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, user.getUserId());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPrn());
            stmt.setString(4, user.getPassword());
            stmt.setString(5, user.getName());
            stmt.setString(6, user.getRole());
            stmt.setString(7, user.getHallId());
            stmt.setString(8, user.getFacultyId());
            stmt.setString(9, user.getDepartmentId());
            stmt.setTimestamp(10, new Timestamp(user.getCreatedAt().getTime()));
            stmt.setTimestamp(11, new Timestamp(user.getUpdatedAt().getTime()));

            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Creating user failed, no rows affected.");
            }

            logger.info("User created: " + user.getUserId() + " (" + user.getRole() + ")");
            return user.getUserId();
        } catch (SQLException e) {
            logger.error("Failed to create user: " + user.getUserId(), e);
            throw e;
        }
    }

    /**
     * Validate student credentials by 10-digit PRN number
     */
    public User validateStudentByPrn(String prn, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE prn = ? AND password_hash = ? AND role = 'STUDENT'";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, prn);
            stmt.setString(2, password);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToUser(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to validate student PRN: " + prn, e);
            throw e;
        }
    }

    /**
     * Validate faculty/caterer by email & password
     */
    public User validateUser(String email, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ? AND password_hash = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            stmt.setString(2, password);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToUser(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to validate user: " + email, e);
            throw e;
        }
    }

    /**
     * Get user by ID
     */
    public User getUserById(String userId) throws SQLException {
        String sql = "SELECT * FROM users WHERE user_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next())
                    return mapToUser(rs);
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get user by ID: " + userId, e);
            throw e;
        }
    }

    /**
     * Get user by email
     */
    public User getUserByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next())
                    return mapToUser(rs);
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get user by email: " + email, e);
            throw e;
        }
    }

    /**
     * Get all users (limited)
     */
    public List<User> getAllUsers(int limit) throws SQLException {
        String sql = "SELECT * FROM users ORDER BY created_at DESC LIMIT ?";
        List<User> users = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, limit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next())
                    users.add(mapToUser(rs));
            }
        } catch (SQLException e) {
            logger.error("Failed to get all users", e);
            throw e;
        }
        return users;
    }

    /**
     * Get users filtered by role
     */
    public List<User> getUsersByRole(String role) throws SQLException {
        String sql = "SELECT * FROM users WHERE role = ? ORDER BY created_at DESC";
        List<User> users = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next())
                    users.add(mapToUser(rs));
            }
        } catch (SQLException e) {
            logger.error("Failed to get users by role: " + role, e);
            throw e;
        }
        return users;
    }

    /**
     * Count users by role
     */
    public long countByRole(String role) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE role = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, role);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next())
                    return rs.getLong(1);
            }
        } catch (SQLException e) {
            logger.error("Failed to count users by role: " + role, e);
            throw e;
        }
        return 0L;
    }

    /**
     * Update user
     */
    public void updateUser(User user) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "UPDATE users SET email=?, prn=?, name=?, role=?, hall_id=?, faculty_id=?, department_id=?, updated_at=?");
        if (user.getPassword() != null) {
            sql.append(", password_hash=?");
        }
        sql.append(" WHERE user_id=?");

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            user.setUpdatedAt(new Date());

            stmt.setString(1, user.getEmail());
            stmt.setString(2, user.getPrn());
            stmt.setString(3, user.getName());
            stmt.setString(4, user.getRole());
            stmt.setString(5, user.getHallId());
            stmt.setString(6, user.getFacultyId());
            stmt.setString(7, user.getDepartmentId());
            stmt.setTimestamp(8, new Timestamp(user.getUpdatedAt().getTime()));

            int index = 9;
            if (user.getPassword() != null) {
                stmt.setString(index++, user.getPassword());
            }
            stmt.setString(index, user.getUserId());

            stmt.executeUpdate();
            logger.info("User updated: " + user.getUserId());
        } catch (SQLException e) {
            logger.error("Failed to update user: " + user.getUserId(), e);
            throw e;
        }
    }

    /**
     * Delete user
     */
    public void deleteUser(String userId) throws SQLException {
        String sql = "DELETE FROM users WHERE user_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            stmt.executeUpdate();
            logger.info("User deleted: " + userId);
        } catch (SQLException e) {
            logger.error("Failed to delete user: " + userId, e);
            throw e;
        }
    }

    /**
     * Check if email exists
     */
    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE email = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Check if PRN exists
     */
    public boolean prnExists(String prn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE prn = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, prn);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Map ResultSet to User object
     */
    private User mapToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getString("user_id"));
        user.setEmail(rs.getString("email"));
        user.setName(rs.getString("name"));
        user.setRole(rs.getString("role"));
        user.setHallId(rs.getString("hall_id"));
        user.setFacultyId(rs.getString("faculty_id"));
        user.setDepartmentId(rs.getString("department_id"));
        user.setPassword(rs.getString("password_hash"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        user.setUpdatedAt(rs.getTimestamp("updated_at"));

        // PRN column - graceful handling if column doesn't exist yet
        try {
            user.setPrn(rs.getString("prn"));
        } catch (SQLException ignored) {
            // column may not be present in older schema
        }

        return user;
    }
}
