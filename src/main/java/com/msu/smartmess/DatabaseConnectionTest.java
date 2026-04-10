package com.msu.smartmess;

import com.msu.smartmess.config.DatabaseConfig;

import java.sql.Connection;
import java.sql.SQLException;

public class DatabaseConnectionTest {
    public static void main(String[] args) {
        try (Connection conn = DatabaseConfig.getInstance().getConnection()) {
            System.out.println("DB connection success: " + (conn != null && !conn.isClosed()));
        } catch (SQLException | RuntimeException e) {
            System.err.println("DB connection failed: " + e.getMessage());
            System.exit(1);
        }
    }
}
