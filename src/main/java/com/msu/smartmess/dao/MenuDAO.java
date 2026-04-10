package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Menu;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class MenuDAO {

    private static final Logger logger = LoggerFactory.getLogger(MenuDAO.class);

    public MenuDAO() {
    }

    /**
     * Create a new menu
     */
    public String createMenu(Menu menu) throws SQLException {

        if (menu.getMenuId() == null || menu.getMenuId().trim().isEmpty()) {
            Menu existingMenu = getMenuByHallDateMeal(menu.getHallId(), menu.getDate(), menu.getMealType());
            if (existingMenu != null) {
                menu.setMenuId(existingMenu.getMenuId());
                updateMenu(menu);
                return menu.getMenuId();
            }
            menu.setMenuId(UUID.randomUUID().toString());
        }

        Connection conn = null;
        PreparedStatement stmt = null;
        PreparedStatement itemStmt = null;

        try {
            conn = DatabaseConfig.getInstance().getConnection();
            conn.setAutoCommit(false); // Start transaction

            // Insert Menu
            String sql = "INSERT INTO menus (menu_id, hall_id, date, meal_type, price, is_available, created_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, menu.getMenuId());
            stmt.setString(2, menu.getHallId());
            stmt.setString(3, menu.getDate());
            stmt.setString(4, menu.getMealType());
            stmt.setDouble(5, menu.getPrice());
            stmt.setBoolean(6, menu.isAvailable());
            stmt.setString(7, menu.getCreatedBy());
            stmt.setTimestamp(8, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(9, new Timestamp(System.currentTimeMillis()));
            stmt.executeUpdate();

            // Insert Menu Items
            if (menu.getItems() != null && !menu.getItems().isEmpty()) {
                String itemSql = "INSERT INTO menu_items (menu_id, name, description, is_veg, price) VALUES (?, ?, ?, ?, ?)";
                itemStmt = conn.prepareStatement(itemSql);

                for (Menu.MenuItem item : menu.getItems()) {
                    itemStmt.setString(1, menu.getMenuId());
                    itemStmt.setString(2, item.getName());
                    itemStmt.setString(3, item.getDescription());
                    itemStmt.setBoolean(4, item.isVeg());
                    itemStmt.setDouble(5, item.getPrice());
                    itemStmt.addBatch();
                }
                itemStmt.executeBatch();
            }

            conn.commit(); // Commit transaction
            logger.info("Menu created successfully: " + menu.getMenuId());
            return menu.getMenuId();

        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    logger.error("Failed to rollback transaction", ex);
                }
            }
            logger.error("Failed to create menu in database: " + e.getMessage(), e);
            throw e;
        } catch (RuntimeException e) {
            logger.error("Runtime error creating menu: " + e.getMessage(), e);
            throw e;
        } finally {
            if (itemStmt != null)
                itemStmt.close();
            if (stmt != null)
                stmt.close();
            if (conn != null)
                conn.close();
        }
    }

    /**
     * Get menus by hall and date
     */
    public List<Menu> getMenusByHallAndDate(String hallId, String date) throws SQLException {
        String sql = "SELECT * FROM menus WHERE hall_id = ? AND date = ? AND is_available = ?";
        List<Menu> menus = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, hallId);
            stmt.setString(2, date);
            stmt.setBoolean(3, true);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Menu menu = mapToMenu(rs);
                    // Fetch items for this menu
                    menu.setItems(getMenuItems(menu.getMenuId(), conn));
                    menus.add(menu);
                }
            }
            return menus;
        } catch (SQLException e) {
            logger.error("Failed to get menus by hall and date: " + e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Get all menus for a specific date (all halls)
     */
    public List<Menu> getAllMenusForDate(String date) throws SQLException {
        String sql = "SELECT * FROM menus WHERE date = ? AND is_available = ?";
        List<Menu> menus = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, date);
            stmt.setBoolean(2, true);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Menu menu = mapToMenu(rs);
                    menu.setItems(getMenuItems(menu.getMenuId(), conn));
                    menus.add(menu);
                }
            }
            return menus;
        } catch (SQLException e) {
            logger.error("Failed to get all menus for date: " + e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Get menu by ID
     */
    public Menu getMenuById(String menuId) throws SQLException {
        String sql = "SELECT * FROM menus WHERE menu_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, menuId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Menu menu = mapToMenu(rs);
                    menu.setItems(getMenuItems(menu.getMenuId(), conn));
                    return menu;
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get menu by ID: " + e.getMessage(), e);
            throw e;
        }
    }

    private Menu getMenuByHallDateMeal(String hallId, String date, String mealType) throws SQLException {
        String sql = "SELECT * FROM menus WHERE hall_id = ? AND date = ? AND meal_type = ? LIMIT 1";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, hallId);
            stmt.setString(2, date);
            stmt.setString(3, mealType);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Menu menu = mapToMenu(rs);
                    menu.setItems(getMenuItems(menu.getMenuId(), conn));
                    return menu;
                }
            }
        }
        return null;
    }

    /**
     * Update menu
     */
    public void updateMenu(Menu menu) throws SQLException {
        Connection conn = null;
        PreparedStatement stmt = null;
        PreparedStatement itemStmt = null;

        try {
            conn = DatabaseConfig.getInstance().getConnection();
            conn.setAutoCommit(false);

            String sql = "UPDATE menus SET hall_id=?, date=?, meal_type=?, price=?, is_available=?, updated_at=? WHERE menu_id=?";
            stmt = conn.prepareStatement(sql);

            stmt.setString(1, menu.getHallId());
            stmt.setString(2, menu.getDate());
            stmt.setString(3, menu.getMealType());
            stmt.setDouble(4, menu.getPrice());
            stmt.setBoolean(5, menu.isAvailable());
            stmt.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            stmt.setString(7, menu.getMenuId());

            stmt.executeUpdate();

            deleteMenuItems(menu.getMenuId(), conn);
            if (menu.getItems() != null && !menu.getItems().isEmpty()) {
                String itemSql = "INSERT INTO menu_items (menu_id, name, description, is_veg, price) VALUES (?, ?, ?, ?, ?)";
                itemStmt = conn.prepareStatement(itemSql);
                for (Menu.MenuItem item : menu.getItems()) {
                    itemStmt.setString(1, menu.getMenuId());
                    itemStmt.setString(2, item.getName());
                    itemStmt.setString(3, item.getDescription());
                    itemStmt.setBoolean(4, item.isVeg());
                    itemStmt.setDouble(5, item.getPrice());
                    itemStmt.addBatch();
                }
                itemStmt.executeBatch();
            }

            conn.commit();
            logger.info("Menu updated successfully: " + menu.getMenuId());
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackEx) {
                    logger.error("Failed rollback on updateMenu", rollbackEx);
                }
            }
            logger.error("Failed to update menu: " + menu.getMenuId(), e);
            throw e;
        } finally {
            if (itemStmt != null) itemStmt.close();
            if (stmt != null) stmt.close();
            if (conn != null) conn.close();
        }
    }

    private void deleteMenuItems(String menuId, Connection conn) throws SQLException {
        String sql = "DELETE FROM menu_items WHERE menu_id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, menuId);
            stmt.executeUpdate();
        }
    }

    /**
     * Delete menu
     */
    public void deleteMenu(String menuId) throws SQLException {
        String sql = "DELETE FROM menus WHERE menu_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, menuId);
            stmt.executeUpdate();
            logger.info("Menu deleted successfully: " + menuId);
        } catch (SQLException e) {
            logger.error("Failed to delete menu: " + menuId, e);
            throw e;
        }
    }

    private List<Menu.MenuItem> getMenuItems(String menuId, Connection conn) throws SQLException {
        String sql = "SELECT * FROM menu_items WHERE menu_id = ?";
        List<Menu.MenuItem> items = new ArrayList<>();

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, menuId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Menu.MenuItem item = new Menu.MenuItem();
                    item.setName(rs.getString("name"));
                    item.setDescription(rs.getString("description"));
                    item.setVeg(rs.getBoolean("is_veg"));
                    try {
                        item.setPrice(rs.getDouble("price"));
                    } catch (SQLException ignore) {
                        // Older schemas may not have price column; default to 0.0
                        item.setPrice(0.0);
                    }
                    items.add(item);
                }
            }
        }
        return items;
    }

    /**
     * Map ResultSet to Menu object
     */
    private Menu mapToMenu(ResultSet rs) throws SQLException {
        Menu menu = new Menu();
        menu.setMenuId(rs.getString("menu_id"));
        menu.setHallId(rs.getString("hall_id"));
        menu.setDate(rs.getString("date"));
        menu.setMealType(rs.getString("meal_type"));
        menu.setPrice(rs.getDouble("price"));
        menu.setAvailable(rs.getBoolean("is_available"));
        menu.setCreatedBy(rs.getString("created_by"));
        menu.setCreatedAt(rs.getTimestamp("created_at"));
        menu.setUpdatedAt(rs.getTimestamp("updated_at"));
        return menu;
    }
}
