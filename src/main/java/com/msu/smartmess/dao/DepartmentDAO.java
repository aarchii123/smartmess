package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Department;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class DepartmentDAO {

    private static final Logger logger = LoggerFactory.getLogger(DepartmentDAO.class);

    public DepartmentDAO() {
    }

    /**
     * Get all departments
     */
    public List<Department> getAllDepartments() throws SQLException {
        String sql = "SELECT * FROM departments WHERE is_active = ? ORDER BY name";
        List<Department> departments = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setBoolean(1, true);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    departments.add(mapToDepartment(rs));
                }
            }
            return departments;
        } catch (SQLException e) {
            logger.error("Failed to get all departments", e);
            throw e;
        }
    }

    /**
     * Get department by ID
     */
    public Department getDepartmentById(String departmentId) throws SQLException {
        String sql = "SELECT * FROM departments WHERE department_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, departmentId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapToDepartment(rs);
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get department by ID: " + departmentId, e);
            throw e;
        }
    }

    /**
     * Map ResultSet to Department object
     */
    private Department mapToDepartment(ResultSet rs) throws SQLException {
        Department department = new Department();
        department.setDepartmentId(rs.getString("department_id"));
        department.setName(rs.getString("name"));
        department.setHodName(rs.getString("hod_name"));
        department.setHodEmail(rs.getString("hod_email"));
        department.setActive(rs.getBoolean("is_active"));
        department.setCreatedAt(rs.getTimestamp("created_at"));
        department.setUpdatedAt(rs.getTimestamp("updated_at"));
        return department;
    }
}
