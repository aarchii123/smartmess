package com.msu.smartmess.dao;

import com.msu.smartmess.config.DatabaseConfig;
import com.msu.smartmess.model.Invoice;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.*;
import java.util.*;

public class InvoiceDAO {

    private static final Logger logger = LoggerFactory.getLogger(InvoiceDAO.class);

    public InvoiceDAO() {
    }

    /**
     * Create a new invoice
     */
    public String createInvoice(Invoice invoice) throws SQLException {
        if (invoice.getInvoiceId() == null) {
            invoice.setInvoiceId(UUID.randomUUID().toString());
        }

        Connection conn = null;
        PreparedStatement stmt = null;
        PreparedStatement itemStmt = null;
        PreparedStatement linkStmt = null;

        try {
            conn = DatabaseConfig.getInstance().getConnection();
            conn.setAutoCommit(false); // Start transaction

            // Insert Invoice
            String sql = "INSERT INTO invoices (invoice_id, faculty_id, department_id, subtotal, tax, total_amount, generated_by, generated_for, invoice_date, status, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, invoice.getInvoiceId());
            stmt.setString(2, invoice.getFacultyId());
            stmt.setString(3, invoice.getDepartmentId());
            stmt.setDouble(4, invoice.getSubtotal());
            stmt.setDouble(5, invoice.getTax());
            stmt.setDouble(6, invoice.getTotalAmount());
            stmt.setString(7, invoice.getGeneratedBy());
            stmt.setString(8, invoice.getGeneratedFor());
            stmt.setTimestamp(9, new Timestamp(invoice.getInvoiceDate().getTime()));
            stmt.setString(10, invoice.getStatus());
            stmt.setTimestamp(11, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(12, new Timestamp(System.currentTimeMillis()));
            stmt.executeUpdate();

            // Insert Invoice Items
            if (invoice.getItems() != null && !invoice.getItems().isEmpty()) {
                String itemSql = "INSERT INTO invoice_items (invoice_id, description, quantity, unit_price, total_price) VALUES (?, ?, ?, ?, ?)";
                itemStmt = conn.prepareStatement(itemSql);

                for (Invoice.InvoiceItem item : invoice.getItems()) {
                    itemStmt.setString(1, invoice.getInvoiceId());
                    itemStmt.setString(2, item.getDescription());
                    itemStmt.setInt(3, item.getQuantity());
                    itemStmt.setDouble(4, item.getUnitPrice());
                    itemStmt.setDouble(5, item.getTotalPrice());
                    itemStmt.addBatch();
                }
                itemStmt.executeBatch();
            }

            // Link Bookings
            if (invoice.getBookingIds() != null && !invoice.getBookingIds().isEmpty()) {
                String linkSql = "INSERT INTO invoice_bookings (invoice_id, booking_id) VALUES (?, ?)";
                linkStmt = conn.prepareStatement(linkSql);

                for (String bookingId : invoice.getBookingIds()) {
                    linkStmt.setString(1, invoice.getInvoiceId());
                    linkStmt.setString(2, bookingId);
                    linkStmt.addBatch();
                }
                linkStmt.executeBatch();
            }

            conn.commit();
            logger.info("Invoice created successfully: " + invoice.getInvoiceId());
            return invoice.getInvoiceId();

        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    logger.error("Failed to rollback transaction", ex);
                }
            }
            logger.error("Failed to create invoice", e);
            throw e;
        } finally {
            if (itemStmt != null)
                itemStmt.close();
            if (linkStmt != null)
                linkStmt.close();
            if (stmt != null)
                stmt.close();
            if (conn != null)
                conn.close();
        }
    }

    /**
     * Get invoices by faculty ID
     */
    public List<Invoice> getInvoicesByFaculty(String facultyId) throws SQLException {
        String sql = "SELECT * FROM invoices WHERE faculty_id = ? ORDER BY invoice_date DESC";
        List<Invoice> invoices = new ArrayList<>();

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, facultyId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Invoice invoice = mapToInvoice(rs);
                    // Fetch items and bookings (could be optimized with JOINS but keeping simple
                    // for now)
                    invoice.setItems(getInvoiceItems(invoice.getInvoiceId(), conn));
                    invoice.setBookingIds(getInvoiceBookingIds(invoice.getInvoiceId(), conn));
                    invoices.add(invoice);
                }
            }
            return invoices;
        } catch (SQLException e) {
            logger.error("Failed to get invoices for faculty: " + facultyId, e);
            throw e;
        }
    }

    /**
     * Get invoice by ID
     */
    public Invoice getInvoiceById(String invoiceId) throws SQLException {
        String sql = "SELECT * FROM invoices WHERE invoice_id = ?";

        try (Connection conn = DatabaseConfig.getInstance().getConnection();
                PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Invoice invoice = mapToInvoice(rs);
                    invoice.setItems(getInvoiceItems(invoice.getInvoiceId(), conn));
                    invoice.setBookingIds(getInvoiceBookingIds(invoice.getInvoiceId(), conn));
                    return invoice;
                }
            }
            return null;
        } catch (SQLException e) {
            logger.error("Failed to get invoice by ID: " + invoiceId, e);
            throw e;
        }
    }

    private List<Invoice.InvoiceItem> getInvoiceItems(String invoiceId, Connection conn) throws SQLException {
        String sql = "SELECT * FROM invoice_items WHERE invoice_id = ?";
        List<Invoice.InvoiceItem> items = new ArrayList<>();

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Invoice.InvoiceItem item = new Invoice.InvoiceItem();
                    item.setDescription(rs.getString("description"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setUnitPrice(rs.getDouble("unit_price"));
                    item.setTotalPrice(rs.getDouble("total_price"));
                    items.add(item);
                }
            }
        }
        return items;
    }

    private List<String> getInvoiceBookingIds(String invoiceId, Connection conn) throws SQLException {
        String sql = "SELECT booking_id FROM invoice_bookings WHERE invoice_id = ?";
        List<String> bookingIds = new ArrayList<>();

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, invoiceId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    bookingIds.add(rs.getString("booking_id"));
                }
            }
        }
        return bookingIds;
    }

    /**
     * Map ResultSet to Invoice object
     */
    private Invoice mapToInvoice(ResultSet rs) throws SQLException {
        Invoice invoice = new Invoice();
        invoice.setInvoiceId(rs.getString("invoice_id"));
        invoice.setFacultyId(rs.getString("faculty_id"));
        invoice.setDepartmentId(rs.getString("department_id"));
        invoice.setSubtotal(rs.getDouble("subtotal"));
        invoice.setTax(rs.getDouble("tax"));
        invoice.setTotalAmount(rs.getDouble("total_amount"));
        invoice.setGeneratedBy(rs.getString("generated_by"));
        invoice.setGeneratedFor(rs.getString("generated_for"));
        invoice.setInvoiceDate(rs.getTimestamp("invoice_date"));
        invoice.setStatus(rs.getString("status"));
        invoice.setCreatedAt(rs.getTimestamp("created_at"));
        invoice.setUpdatedAt(rs.getTimestamp("updated_at"));
        return invoice;
    }
}
