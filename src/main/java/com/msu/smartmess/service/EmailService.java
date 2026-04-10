package com.msu.smartmess.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Email notification service for booking confirmations.
 * Sends confirmation emails to students and faculty upon meal booking.
 *
 * NOTE: For production, configure real SMTP credentials via environment variables:
 *   SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASSWORD, SMTP_FROM
 *
 * Currently uses a mock/log-based approach so the app works without an SMTP server.
 */
public class EmailService {

    private static final Logger logger = LoggerFactory.getLogger(EmailService.class);
    private static final EmailService INSTANCE = new EmailService();

    private final String smtpHost;
    private final String smtpPort;
    private final String smtpUser;
    private final String smtpPassword;
    private final String fromEmail;
    private final boolean enabled;

    private EmailService() {
        this.smtpHost = getEnv("SMTP_HOST", "smtp.gmail.com");
        this.smtpPort = getEnv("SMTP_PORT", "587");
        this.smtpUser = getEnv("SMTP_USER", "");
        this.smtpPassword = getEnv("SMTP_PASSWORD", "");
        this.fromEmail = getEnv("SMTP_FROM", "noreply@smartmess.msu.ac.in");
        this.enabled = !smtpUser.isEmpty() && !smtpPassword.isEmpty();

        if (enabled) {
            logger.info("EmailService initialized with SMTP: {}:{}", smtpHost, smtpPort);
        } else {
            logger.info("EmailService running in MOCK mode (no SMTP credentials configured). " +
                    "Set SMTP_USER and SMTP_PASSWORD environment variables for real emails.");
        }
    }

    public static EmailService getInstance() {
        return INSTANCE;
    }

    /**
     * Send a booking confirmation email to a student.
     */
    public void sendStudentBookingConfirmation(String toEmail, String studentName,
                                                String bookingId, String mealType,
                                                String hallId, String date,
                                                String itemDetails) {
        String subject = "Booking Confirmed - " + mealType + " | MSU Smart Mess";
        String body = buildStudentEmailBody(studentName, bookingId, mealType, hallId, date, itemDetails);
        sendEmail(toEmail, subject, body);
    }

    /**
     * Send a booking confirmation email to a faculty member.
     */
    public void sendFacultyBookingConfirmation(String toEmail, String facultyName,
                                                String bookingId, String bookingType,
                                                String mealType, String hallId,
                                                String date, String details) {
        String subject = "Booking Confirmed - " + bookingType + " | MSU Smart Mess";
        String body = buildFacultyEmailBody(facultyName, bookingId, bookingType, mealType, hallId, date, details);
        sendEmail(toEmail, subject, body);
    }

    /**
     * Send a faculty guest refreshment invoice email.
     */
    public void sendFacultyInvoiceEmail(String toEmail, String facultyName,
                                         String invoiceId, String mealType,
                                         int guestCount, double totalAmount) {
        String subject = "Invoice Generated - " + invoiceId + " | MSU Smart Mess";
        String body = buildInvoiceEmailBody(facultyName, invoiceId, mealType, guestCount, totalAmount);
        sendEmail(toEmail, subject, body);
    }

    // ─── Email Sending ────────────────────────────────────────────────────

    private void sendEmail(String to, String subject, String htmlBody) {
        if (to == null || to.trim().isEmpty()) {
            logger.warn("Cannot send email: recipient address is empty");
            return;
        }

        if (!enabled) {
            // MOCK MODE: Log the email instead of sending
            logger.info("═══════════════════════════════════════════════════");
            logger.info("📧 EMAIL NOTIFICATION (Mock Mode)");
            logger.info("   To: {}", to);
            logger.info("   Subject: {}", subject);
            logger.info("   Body length: {} chars", htmlBody.length());
            logger.info("═══════════════════════════════════════════════════");
            return;
        }

        // Real SMTP sending using Jakarta Mail
        try {
            java.util.Properties props = new java.util.Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", smtpHost);
            props.put("mail.smtp.port", smtpPort);
            props.put("mail.smtp.ssl.trust", smtpHost);

            jakarta.mail.Session session = jakarta.mail.Session.getInstance(props,
                    new jakarta.mail.Authenticator() {
                        protected jakarta.mail.PasswordAuthentication getPasswordAuthentication() {
                            return new jakarta.mail.PasswordAuthentication(smtpUser, smtpPassword);
                        }
                    });

            jakarta.mail.internet.MimeMessage message = new jakarta.mail.internet.MimeMessage(session);
            message.setFrom(new jakarta.mail.internet.InternetAddress(fromEmail, "MSU Smart Mess"));
            message.setRecipients(jakarta.mail.Message.RecipientType.TO,
                    jakarta.mail.internet.InternetAddress.parse(to));
            message.setSubject(subject);
            message.setContent(htmlBody, "text/html; charset=utf-8");

            jakarta.mail.Transport.send(message);
            logger.info("✅ Email sent successfully to: {}", to);

        } catch (Exception e) {
            logger.error("❌ Failed to send email to {}: {}", to, e.getMessage());
            // Don't throw - email failure should not break booking flow
        }
    }

    // ─── Email Templates ──────────────────────────────────────────────────

    private String buildStudentEmailBody(String name, String bookingId, String mealType,
                                          String hallId, String date, String itemDetails) {
        return "<!DOCTYPE html><html><head><meta charset='UTF-8'></head><body style='font-family:Inter,Arial,sans-serif;margin:0;padding:0;background:#f8fafc;'>" +
                "<div style='max-width:560px;margin:20px auto;background:#fff;border-radius:16px;overflow:hidden;box-shadow:0 4px 20px rgba(0,0,0,0.08);'>" +
                // Header
                "<div style='background:linear-gradient(135deg,#1a56db,#0284c7);padding:32px 28px;text-align:center;'>" +
                "<div style='width:56px;height:56px;border-radius:50%;background:rgba(255,255,255,0.2);display:inline-flex;align-items:center;justify-content:center;margin-bottom:12px;'>" +
                "<span style='font-size:1.5rem;'>🍽️</span></div>" +
                "<h1 style='color:#fff;margin:0;font-size:1.4rem;font-weight:700;'>Booking Confirmed!</h1>" +
                "<p style='color:rgba(255,255,255,0.85);margin:6px 0 0;font-size:0.9rem;'>MSU Smart Mess Portal</p>" +
                "</div>" +
                // Body
                "<div style='padding:28px;'>" +
                "<p style='color:#374151;font-size:0.95rem;'>Hi <strong>" + escapeHtml(name) + "</strong>,</p>" +
                "<p style='color:#64748b;font-size:0.9rem;'>Your meal has been successfully booked. Here are the details:</p>" +
                "<div style='background:#f0f9ff;border:1px solid #bae6fd;border-radius:12px;padding:20px;margin:20px 0;'>" +
                "<table style='width:100%;font-size:0.9rem;border-collapse:collapse;'>" +
                "<tr><td style='padding:8px 0;color:#64748b;'>Booking ID</td><td style='padding:8px 0;font-weight:700;color:#1a56db;text-align:right;'>" + escapeHtml(bookingId) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Meal Type</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + escapeHtml(mealType) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Hall</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + escapeHtml(hallId) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Date</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + escapeHtml(date) + "</td></tr>" +
                (itemDetails != null && !itemDetails.isEmpty() ?
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Items</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + escapeHtml(itemDetails) + "</td></tr>" : "") +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Status</td><td style='padding:8px 0;text-align:right;border-top:1px solid #e0f2fe;'><span style='background:#dcfce7;color:#16a34a;padding:4px 12px;border-radius:20px;font-weight:700;font-size:0.8rem;'>CONFIRMED</span></td></tr>" +
                "</table></div>" +
                "<p style='color:#64748b;font-size:0.85rem;'>You can track your order status from your dashboard.</p>" +
                "</div>" +
                // Footer
                "<div style='background:#f8fafc;padding:20px 28px;border-top:1px solid #e2e8f0;text-align:center;'>" +
                "<p style='color:#94a3b8;font-size:0.78rem;margin:0;'>© 2026 MSU Smart Mess Portal — Maharaja Sayajirao University of Baroda</p>" +
                "</div></div></body></html>";
    }

    private String buildFacultyEmailBody(String name, String bookingId, String bookingType,
                                          String mealType, String hallId, String date, String details) {
        return "<!DOCTYPE html><html><head><meta charset='UTF-8'></head><body style='font-family:Inter,Arial,sans-serif;margin:0;padding:0;background:#f8fafc;'>" +
                "<div style='max-width:560px;margin:20px auto;background:#fff;border-radius:16px;overflow:hidden;box-shadow:0 4px 20px rgba(0,0,0,0.08);'>" +
                "<div style='background:linear-gradient(135deg,#7c3aed,#4f46e5);padding:32px 28px;text-align:center;'>" +
                "<h1 style='color:#fff;margin:0;font-size:1.4rem;font-weight:700;'>Booking Confirmed!</h1>" +
                "<p style='color:rgba(255,255,255,0.85);margin:6px 0 0;font-size:0.9rem;'>" + escapeHtml(bookingType) + "</p>" +
                "</div>" +
                "<div style='padding:28px;'>" +
                "<p style='color:#374151;font-size:0.95rem;'>Dear <strong>" + escapeHtml(name) + "</strong>,</p>" +
                "<p style='color:#64748b;font-size:0.9rem;'>Your " + escapeHtml(bookingType.toLowerCase()) + " has been confirmed.</p>" +
                "<div style='background:#f5f3ff;border:1px solid #ddd6fe;border-radius:12px;padding:20px;margin:20px 0;'>" +
                "<table style='width:100%;font-size:0.9rem;border-collapse:collapse;'>" +
                "<tr><td style='padding:8px 0;color:#64748b;'>Booking ID</td><td style='padding:8px 0;font-weight:700;color:#7c3aed;text-align:right;'>" + escapeHtml(bookingId) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #ede9fe;'>Meal</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #ede9fe;'>" + escapeHtml(mealType) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #ede9fe;'>Hall</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #ede9fe;'>" + escapeHtml(hallId) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #ede9fe;'>Date</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #ede9fe;'>" + escapeHtml(date) + "</td></tr>" +
                (details != null && !details.isEmpty() ?
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #ede9fe;'>Details</td><td style='padding:8px 0;font-weight:500;text-align:right;border-top:1px solid #ede9fe;'>" + escapeHtml(details) + "</td></tr>" : "") +
                "</table></div></div>" +
                "<div style='background:#f8fafc;padding:20px 28px;border-top:1px solid #e2e8f0;text-align:center;'>" +
                "<p style='color:#94a3b8;font-size:0.78rem;margin:0;'>© 2026 MSU Smart Mess Portal</p></div></div></body></html>";
    }

    private String buildInvoiceEmailBody(String name, String invoiceId, String mealType,
                                          int guestCount, double totalAmount) {
        return "<!DOCTYPE html><html><head><meta charset='UTF-8'></head><body style='font-family:Inter,Arial,sans-serif;margin:0;padding:0;background:#f8fafc;'>" +
                "<div style='max-width:560px;margin:20px auto;background:#fff;border-radius:16px;overflow:hidden;box-shadow:0 4px 20px rgba(0,0,0,0.08);'>" +
                "<div style='background:linear-gradient(135deg,#0ea5e9,#0284c7);padding:32px 28px;text-align:center;'>" +
                "<h1 style='color:#fff;margin:0;font-size:1.4rem;'>Invoice Generated</h1>" +
                "</div><div style='padding:28px;'>" +
                "<p style='color:#374151;'>Dear <strong>" + escapeHtml(name) + "</strong>,</p>" +
                "<p style='color:#64748b;font-size:0.9rem;'>An invoice has been generated for your guest refreshment booking.</p>" +
                "<div style='background:#f0f9ff;border:1px solid #bae6fd;border-radius:12px;padding:20px;margin:20px 0;'>" +
                "<table style='width:100%;font-size:0.9rem;border-collapse:collapse;'>" +
                "<tr><td style='padding:8px 0;color:#64748b;'>Invoice ID</td><td style='padding:8px 0;font-weight:700;color:#0284c7;text-align:right;'>" + escapeHtml(invoiceId) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Meal Type</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + escapeHtml(mealType) + "</td></tr>" +
                "<tr><td style='padding:8px 0;color:#64748b;border-top:1px solid #e0f2fe;'>Guests</td><td style='padding:8px 0;font-weight:600;text-align:right;border-top:1px solid #e0f2fe;'>" + guestCount + "</td></tr>" +
                "<tr><td style='padding:10px 0;color:#1e293b;font-weight:700;border-top:2px solid #0284c7;font-size:1rem;'>Total Amount</td><td style='padding:10px 0;font-weight:800;color:#0284c7;text-align:right;border-top:2px solid #0284c7;font-size:1.1rem;'>₹" + String.format("%.2f", totalAmount) + "</td></tr>" +
                "</table></div></div>" +
                "<div style='background:#f8fafc;padding:20px 28px;border-top:1px solid #e2e8f0;text-align:center;'>" +
                "<p style='color:#94a3b8;font-size:0.78rem;margin:0;'>© 2026 MSU Smart Mess Portal</p></div></div></body></html>";
    }

    // ─── Helpers ──────────────────────────────────────────────────────────

    private static String getEnv(String key, String defaultValue) {
        String val = System.getenv(key);
        return (val != null && !val.isEmpty()) ? val : defaultValue;
    }

    private static String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                   .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
