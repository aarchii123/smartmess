package com.msu.smartmess.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class DatabaseConfig {

    private static final Logger logger = Logger.getLogger(DatabaseConfig.class.getName());
    private static DatabaseConfig instance;
    private String url;
    private String user;
    private String password;

    private DatabaseConfig() {
        // Default configuration for local development
        // You can change these values or use environment variables
        this.url = System.getenv("DB_URL") != null ? System.getenv("DB_URL")
                : "jdbc:mysql://127.0.0.1:3306/smartmess"
                        + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
                        + "&connectTimeout=10000&socketTimeout=30000&autoReconnect=true";
        this.user = System.getenv("DB_USER") != null ? System.getenv("DB_USER") : "root";
        this.password = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "aarchi@123";

        try {
            // Keep DB failures fast in dev (prevents long page hangs when DB is down)
            try {
                String timeout = System.getenv("DB_LOGIN_TIMEOUT_SECONDS");
                DriverManager.setLoginTimeout(timeout != null ? Integer.parseInt(timeout) : 2);
            } catch (Exception ignored) {
                DriverManager.setLoginTimeout(2);
            }

            // Load MySQL Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            logger.info("MySQL JDBC Driver loaded successfully.");
        } catch (ClassNotFoundException e) {
            logger.log(Level.SEVERE, "MySQL JDBC Driver not found!", e);
            throw new RuntimeException("MySQL JDBC Driver not found. dependency missing?", e);
        }
    }

    public static synchronized DatabaseConfig getInstance() {
        if (instance == null) {
            instance = new DatabaseConfig();
        }
        return instance;
    }

    public Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }
}
