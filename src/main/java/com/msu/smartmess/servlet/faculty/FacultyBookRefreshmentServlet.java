package com.msu.smartmess.servlet.faculty;

import com.msu.smartmess.dao.BookingDAO;
import com.msu.smartmess.dao.DeliveryDAO;
import com.msu.smartmess.dao.InvoiceDAO;
import com.msu.smartmess.dao.PaymentDAO;
import com.msu.smartmess.model.Booking;
import com.msu.smartmess.model.Delivery;
import com.msu.smartmess.model.Invoice;
import com.msu.smartmess.model.Payment;
import com.msu.smartmess.service.EmailService;
import com.msu.smartmess.util.Constants;
import com.msu.smartmess.util.DateUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Handles faculty meal bookings:
 *   - bookingFor=SELF  -> personal meal booking (NO invoice generated)
 *   - bookingFor=GUEST -> guest/refreshment booking (invoice auto-generated)
 *
 * Invoice calculation:
 *   Subtotal = guestCount × pricePerHead (meal-type based)
 *   GST (5%) = Subtotal × 0.05
 *   Service Charge (10%) = Subtotal × 0.10
 *   Grand Total = Subtotal + GST + Service Charge
 */
@WebServlet(name = "FacultyBookRefreshmentServlet", urlPatterns = {"/faculty/book-refreshment"})
public class FacultyBookRefreshmentServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyBookRefreshmentServlet.class);
    private BookingDAO bookingDAO;
    private DeliveryDAO deliveryDAO;
    private InvoiceDAO invoiceDAO;
    private PaymentDAO paymentDAO;

    @Override
    public void init() throws ServletException {
        this.bookingDAO = new BookingDAO();
        this.deliveryDAO = new DeliveryDAO();
        this.invoiceDAO = new InvoiceDAO();
        this.paymentDAO = new PaymentDAO();
    }

    /**
     * Standard per-head rates for each meal type (in Rs.)
     * These must match the rates shown in the faculty dashboard UI.
     */
    private static final Map<String, Double> MEAL_RATES = new HashMap<>();
    static {
        MEAL_RATES.put("BREAKFAST", 50.0);
        MEAL_RATES.put("LUNCH",     85.0);
        MEAL_RATES.put("SNACKS",    45.0);
        MEAL_RATES.put("DINNER",    95.0);
    }

    private static final double GST_RATE            = 0.05;  // 5% GST
    private static final double SERVICE_CHARGE_RATE = 0.10;  // 10% service charge

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        String userId   = (String) session.getAttribute(Constants.SESSION_USER_ID);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
        if (userName == null) userName = "Faculty";

        String bookingFor = request.getParameter("bookingFor"); // "SELF" or "GUEST"
        boolean isSelf = "SELF".equalsIgnoreCase(bookingFor);

        String hallId            = request.getParameter("hallId");
        String date              = request.getParameter("date");
        String mealType          = request.getParameter("mealType");
        String instructions      = request.getParameter("instructions");
        String bookingMode       = request.getParameter("bookingMode"); // "single" or null/full
        String selectedItemName  = request.getParameter("selectedItemName");
        String selectedItemPrice = request.getParameter("selectedItemPrice");

        if (date == null || date.isEmpty())     date     = DateUtils.getCurrentDate();
        if (hallId == null || hallId.isEmpty()) hallId   = "central-canteen";
        if (mealType == null || mealType.isEmpty()) mealType = "LUNCH";
        mealType = mealType.toUpperCase();

        boolean isSingleDish = "single".equalsIgnoreCase(bookingMode)
                && selectedItemName != null && !selectedItemName.isEmpty();

        try {
            if (isSelf) {
                // ─── PERSONAL BOOKING (NO INVOICE) ─────────────────────────────
                Booking booking = new Booking();
                booking.setUserId(userId);
                booking.setHallId(hallId);
                booking.setMealType(mealType);
                booking.setDate(date);
                booking.setQuantity(1);
                booking.setGuestCount(0);
                booking.setStatus(Constants.BOOKING_CONFIRMED);
                booking.setBookingType(Constants.BOOKING_TYPE_FACULTY);

                if (isSingleDish) {
                    String itemNote = "Single Dish: " + selectedItemName
                            + (selectedItemPrice != null ? " (Rs." + selectedItemPrice + ")" : "");
                    booking.setSpecialInstructions(itemNote
                            + (instructions != null && !instructions.isEmpty() ? ". " + instructions : ""));
                } else {
                    booking.setSpecialInstructions(instructions != null ? instructions : "");
                }

                String bookingId = bookingDAO.createBooking(booking);

                Delivery delivery = new Delivery();
                delivery.setBookingId(bookingId);
                delivery.setStatus("PENDING");
                String deliveryId = deliveryDAO.createDelivery(delivery);

                booking.setDeliveryId(deliveryId);
                booking.setBookingId(bookingId);
                bookingDAO.updateBooking(booking);

                double amountForPayment = 0.0;
                if (isSingleDish) {
                    try {
                        amountForPayment = Double.parseDouble(selectedItemPrice != null ? selectedItemPrice : "0");
                    } catch (NumberFormatException ignored) {
                    }
                } else {
                    amountForPayment = MEAL_RATES.getOrDefault(mealType, 0.0);
                }

                Payment payment = new Payment();
                payment.setBookingId(bookingId);
                payment.setUserId(userId);
                payment.setAmount(amountForPayment);
                payment.setPaymentMethod("CASH");
                payment.setStatus("PENDING");
                paymentDAO.createPayment(payment);

                logger.info("Faculty SELF booking ({}): bookingId={}", isSingleDish ? "Single: " + selectedItemName : "Full Meal", bookingId);

                // Send email notification (async)
                final String fBookingId = bookingId;
                final String fMealType = mealType;
                final String fHallId = hallId;
                final String fDate = date;
                final String fDetails = isSingleDish ? "Single Dish: " + selectedItemName : "Full Meal";
                final String fUserName = userName;
                final String fUserEmail = (String) session.getAttribute("userEmail");
                new Thread(() -> {
                    try {
                        EmailService.getInstance().sendFacultyBookingConfirmation(
                                fUserEmail, fUserName, fBookingId, "Personal Meal", fMealType, fHallId, fDate, fDetails);
                    } catch (Exception ex) {
                        logger.warn("Faculty email notification failed: " + ex.getMessage());
                    }
                }).start();

                response.sendRedirect(request.getContextPath() + "/faculty/dashboard?message=self_booking_confirmed");

            } else {
                // ─── GUEST REFRESHMENT BOOKING (INVOICE GENERATED) ─────────────
                String guestCountStr = request.getParameter("guestCount");
                String occasionStr   = request.getParameter("occasion");
                String guestDetails  = request.getParameter("guestDetails");

                int guestCount = 1;
                try { guestCount = Math.max(1, Integer.parseInt(guestCountStr)); } catch (Exception ignored) {}

                // --- Invoice Calculation ---
                double pricePerHead = MEAL_RATES.getOrDefault(mealType, 85.0);
                if (isSingleDish) {
                    try {
                        pricePerHead = Double.parseDouble(selectedItemPrice != null && !selectedItemPrice.isEmpty() ? selectedItemPrice : String.valueOf(pricePerHead));
                    } catch (NumberFormatException ignored) {
                        // keep default if parse fails
                    }
                }
                double subtotal = isSingleDish ? pricePerHead : guestCount * pricePerHead;
                double gst = Math.round(subtotal * GST_RATE * 100.0) / 100.0;
                double serviceCharge = Math.round(subtotal * SERVICE_CHARGE_RATE * 100.0) / 100.0;
                double grandTotal = Math.round((subtotal + gst + serviceCharge) * 100.0) / 100.0;

                // Build special instructions
                StringBuilder instrBuilder = new StringBuilder();
                if (occasionStr != null && !occasionStr.isEmpty())
                    instrBuilder.append("Occasion: ").append(occasionStr).append(". ");
                if (guestDetails != null && !guestDetails.isEmpty())
                    instrBuilder.append("Guests: ").append(guestDetails).append(". ");
                if (isSingleDish) {
                    instrBuilder.append("Item: ").append(selectedItemName).append(". ");
                }
                if (instructions != null && !instructions.isEmpty())
                    instrBuilder.append(instructions);

                int bookingQuantity = isSingleDish ? 1 : guestCount;
                int bookingGuestCount = isSingleDish ? 1 : guestCount;

                // Create Booking
                Booking booking = new Booking();
                booking.setUserId(userId);
                booking.setHallId(hallId);
                booking.setMealType(mealType);
                booking.setDate(date);
                booking.setQuantity(bookingQuantity);
                booking.setGuestCount(bookingGuestCount);
                booking.setStatus(Constants.BOOKING_PENDING);
                booking.setBookingType(Constants.BOOKING_TYPE_FACULTY);
                booking.setSpecialInstructions(instrBuilder.toString());

                String bookingId = bookingDAO.createBooking(booking);

                Delivery delivery = new Delivery();
                delivery.setBookingId(bookingId);
                delivery.setStatus("PENDING");
                delivery.setCurrentLocationLat("22.3072");
                delivery.setCurrentLocationLng("73.1812");
                String deliveryId = deliveryDAO.createDelivery(delivery);
                booking.setDeliveryId(deliveryId);
                booking.setBookingId(bookingId);
                bookingDAO.updateBooking(booking);

                // ─── Build & store Invoice ───────────────────────────────────────
                Invoice invoice = new Invoice();
                invoice.setFacultyId(userId);
                invoice.setDepartmentId("cs"); // default; can be read from session
                invoice.setGeneratedFor(userName + " – Guest Refreshment");
                invoice.setGeneratedBy("SmartMess System");
                invoice.setSubtotal(subtotal);
                invoice.setTax(gst + serviceCharge);       // total tax field = GST + Service
                invoice.setTotalAmount(grandTotal);
                invoice.setStatus("PENDING");

                // Line items
                List<Invoice.InvoiceItem> items = new ArrayList<>();

                Invoice.InvoiceItem baseItem = new Invoice.InvoiceItem();
                if (isSingleDish) {
                    baseItem.setDescription("Single Item: " + selectedItemName + " (" + mealType + ")");
                    baseItem.setQuantity(1);
                } else {
                    baseItem.setDescription(mealType + " Refreshment" + (occasionStr != null && !occasionStr.isEmpty() ? " – " + occasionStr : ""));
                    baseItem.setQuantity(guestCount);
                }
                baseItem.setUnitPrice(pricePerHead);
                baseItem.setTotalPrice(subtotal);
                items.add(baseItem);

                Invoice.InvoiceItem gstItem = new Invoice.InvoiceItem();
                gstItem.setDescription("GST (5%)");
                gstItem.setQuantity(1);
                gstItem.setUnitPrice(gst);
                gstItem.setTotalPrice(gst);
                items.add(gstItem);

                Invoice.InvoiceItem svcItem = new Invoice.InvoiceItem();
                svcItem.setDescription("Service Charge (10%)");
                svcItem.setQuantity(1);
                svcItem.setUnitPrice(serviceCharge);
                svcItem.setTotalPrice(serviceCharge);
                items.add(svcItem);

                invoice.setItems(items);

                List<String> bookingIds = new ArrayList<>();
                bookingIds.add(bookingId);
                invoice.setBookingIds(bookingIds);

                String invoiceId = invoiceDAO.createInvoice(invoice);

                Payment payment = new Payment();
                payment.setBookingId(bookingId);
                payment.setInvoiceId(invoiceId);
                payment.setUserId(userId);
                payment.setAmount(grandTotal);
                payment.setPaymentMethod("CASH");
                payment.setStatus("PENDING");
                paymentDAO.createPayment(payment);

                logger.info("Faculty GUEST booking: bookingId={}, invoiceId={}, guests={}, mealType={}, total=Rs.{}",
                        bookingId, invoiceId, bookingGuestCount, mealType, grandTotal);

                // Send email notification (async)
                final String fBookingId = bookingId;
                final String fInvoiceId = invoiceId;
                final String fMealType = mealType;
                final String fHallId = hallId;
                final String fDate = date;
                final String fUserName = userName;
                final String fUserEmail = (String) session.getAttribute("userEmail");
                final int fGuestCount = bookingGuestCount;
                final double fTotalAmount = grandTotal;
                final String fItemDetails = isSingleDish ? "Single Item: " + selectedItemName : "Guests: " + bookingGuestCount;
                new Thread(() -> {
                    try {
                        EmailService.getInstance().sendFacultyBookingConfirmation(
                                fUserEmail, fUserName, fBookingId, "Guest Refreshment", fMealType, fHallId, fDate, fItemDetails);
                        EmailService.getInstance().sendFacultyInvoiceEmail(
                                fUserEmail, fUserName, fInvoiceId, fMealType, fGuestCount, fTotalAmount);
                    } catch (Exception ex) {
                        logger.warn("Faculty guest email notification failed: " + ex.getMessage());
                    }
                }).start();

                response.sendRedirect(request.getContextPath()
                        + "/faculty/invoices?message=booking_confirmed&invoiceId=" + invoiceId);
            }

        } catch (Exception e) {
            logger.error("Failed to book refreshment: ", e);
            response.sendRedirect(request.getContextPath() + "/faculty/dashboard?error=booking_failed");
        }
    }
}
