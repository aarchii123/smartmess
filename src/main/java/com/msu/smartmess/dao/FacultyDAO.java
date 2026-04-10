package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Faculty;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class FacultyDAO {

    private static final Logger logger = LoggerFactory.getLogger(FacultyDAO.class);

    public FacultyDAO() {
    }

    /**
     * Get all faculties
     */
    public List<Faculty> getAllFaculties() throws SQLException {
        String sql = "SELECT * FROM faculties WHERE is_active = ? ORDER BY name";
        List<Faculty> faculties = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, true);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    faculties.add(mapToFaculty(rs));
                }
            }
            return faculties;
        } catch (SQLException e) {
            logger.error("Failed to get all faculties", e);
            throw e;
        }
    }

    /**
     * Get faculty by ID
     */
    public Faculty getFacultyById(String facultyId) throws SQLException {
        String sql = "SELECT * FROM faculties WHERE faculty_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, facultyId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToFaculty(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get faculty by ID: " + facultyId, e);
            throw e;
        }
    }

    /**
     * Get faculties by department
     */
    public List<Faculty> getFacultiesByDepartment(String departmentId) throws SQLException {
        String sql = "SELECT * FROM faculties WHERE department_id = ? AND is_active = ?";
        List<Faculty> faculties = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, departmentId);
            stmt.setBoolean(2, true);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    faculties.add(mapToFaculty(rs));
                }
            }
            return faculties;
        } catch (SQLException e) {
            logger.error("Failed to get faculties for department: " + departmentId, e);
            throw e;
        }
    }

    /**
     * Map ResultSet to Faculty object
     */
    private Faculty mapToFaculty(ResultSet rs) throws SQLException {
        Faculty faculty = new Faculty();
        faculty.setFacultyId(rs.getString("faculty_id"));
        faculty.setName(rs.getString("name"));
        faculty.setEmail(rs.getString("email"));
        faculty.setDepartmentId(rs.getString("department_id"));
        faculty.setDesignation(rs.getString("designation"));
        faculty.setActive(rs.getBoolean("is_active"));
        faculty.setCreatedAt(rs.getTimestamp("created_at"));
        faculty.setUpdatedAt(rs.getTimestamp("updated_at"));
        return faculty;
    }
}
