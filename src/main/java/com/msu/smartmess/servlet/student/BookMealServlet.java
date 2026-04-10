package com.msu.smartmess.servlet.student;

import com.msu.smartmess.dao.BookingDAO;
import com.msu.smartmess.dao.DeliveryDAO;
import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.dao.PaymentDAO;
import com.msu.smartmess.model.Booking;
import com.msu.smartmess.model.Delivery;
import com.msu.smartmess.model.Menu;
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

@WebServlet(name = "BookMealServlet", urlPatterns = {"/student/book-meal"})
public class BookMealServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(BookMealServlet.class);
    private MenuDAO menuDAO;
    private BookingDAO bookingDAO;
    private DeliveryDAO deliveryDAO;
    private PaymentDAO paymentDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.menuDAO = new MenuDAO();
            this.bookingDAO = new BookingDAO();
            this.deliveryDAO = new DeliveryDAO();
            this.paymentDAO = new PaymentDAO();
        } catch (Exception e) {
            logger.warn("DB DAO initialization failed: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp");
            return;
        }
        // GET: Show the book-meal form, optionally pre-loading a specific menu
        String menuId = request.getParameter("menuId");
        if (menuId != null && menuDAO != null) {
            try {
                Menu menu = menuDAO.getMenuById(menuId);
                request.setAttribute("selectedMenu", menu);
            } catch (Exception e) {
                logger.warn("Could not load menu: " + e.getMessage());
            }
        }
        request.getRequestDispatcher("/student/book-meal.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp");
            return;
        }

        String bookingMode        = request.getParameter("bookingMode"); // "full" or "single"
        String menuId             = request.getParameter("menuId");
        String hallId             = request.getParameter("hallId");
        String mealType           = request.getParameter("mealType");
        String date               = request.getParameter("date");
        String specialInstructions= request.getParameter("specialInstructions");
        // Single-dish specific params
        String selectedItemName   = request.getParameter("selectedItemName");
        String selectedItemPrice  = request.getParameter("selectedItemPrice");

        if (date    == null || date.isEmpty())    date    = DateUtils.getCurrentDate();
        if (mealType== null || mealType.isEmpty()) mealType = "LUNCH";
        if (hallId  == null || hallId.isEmpty())  hallId  = "hansa-mehta";

        boolean isSingleItem = "single".equalsIgnoreCase(bookingMode);

        // Validate single item selection
        if (isSingleItem && (selectedItemName == null || selectedItemName.isEmpty())) {
            response.sendRedirect(request.getContextPath()
                    + "/student/book-meal?error=Please+select+a+dish+first");
            return;
        }

        try {
            // If a menuId is given for full-meal, fetch details from menu
            if (!isSingleItem && menuId != null && !menuId.isEmpty() && menuDAO != null) {
                try {
                    Menu menu = menuDAO.getMenuById(menuId);
                    if (menu != null) {
                        hallId   = menu.getHallId();
                        mealType = menu.getMealType();
                        date     = menu.getDate();
                    }
                } catch (Exception ex) {
                    logger.warn("Could not load menu details: " + ex.getMessage());
                }
            }

            // Build booking
            Booking booking = new Booking();
            booking.setUserId(userId);
            booking.setMenuId(menuId);
            booking.setHallId(hallId);
            booking.setMealType(mealType);
            booking.setDate(date);
            booking.setQuantity(1);
            booking.setStatus(Constants.BOOKING_CONFIRMED);
            booking.setBookingType(Constants.BOOKING_TYPE_STUDENT);

            // For single-item: embed item name into special instructions
            if (isSingleItem) {
                String itemNote = "Single Dish: " + selectedItemName
                        + (selectedItemPrice != null && !selectedItemPrice.isEmpty()
                           ? " (₹" + selectedItemPrice + ")" : "");
                String combined = itemNote
                        + (specialInstructions != null && !specialInstructions.isEmpty()
                           ? ". " + specialInstructions : "");
                booking.setSpecialInstructions(combined);
            } else {
                booking.setSpecialInstructions(specialInstructions);
            }

            String bookingId;
            String deliveryId;
            double amount = 0.0;

            if (isSingleItem) {
                try {
                    amount = Double.parseDouble(selectedItemPrice != null && !selectedItemPrice.isEmpty() ? selectedItemPrice : "0");
                } catch (NumberFormatException ex) {
                    amount = 0.0;
                }
            } else {
                if (menuId != null && !menuId.isEmpty() && menuDAO != null) {
                    Menu menu = menuDAO.getMenuById(menuId);
                    if (menu != null) amount = menu.getPrice();
                }
            }

            if (bookingDAO == null || deliveryDAO == null || paymentDAO == null) {
                throw new IllegalStateException("Required DAO is not initialized");
            }

            bookingId = bookingDAO.createBooking(booking);

            // No delivery for students (self-service)

            Payment payment = new Payment();
            payment.setBookingId(bookingId);
            payment.setUserId(userId);
            payment.setAmount(amount);
            payment.setPaymentMethod("CASH");
            payment.setStatus("PENDING");
            paymentDAO.createPayment(payment);

            String mode = isSingleItem ? "Single dish (" + selectedItemName + ")" : "Full meal";
            logger.info(mode + " booked for user: " + userId + ", bookingId: " + bookingId);

            // Send email notification (async - non-blocking)
            final String fBookingId = bookingId;
            final String fMealType = mealType;
            final String fHallId = hallId;
            final String fDate = date;
            final String fItemDetails = isSingleItem ? selectedItemName : "Full Meal";
            String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
            String userEmail = (String) session.getAttribute("userEmail");
            if (userName == null) userName = "Student";
            final String fUserName = userName;
            final String fUserEmail = userEmail;
            new Thread(() -> {
                try {
                    EmailService.getInstance().sendStudentBookingConfirmation(
                            fUserEmail, fUserName, fBookingId, fMealType, fHallId, fDate, fItemDetails);
                } catch (Exception ex) {
                    logger.warn("Email notification failed: " + ex.getMessage());
                }
            }).start();

            response.sendRedirect(request.getContextPath()
                    + "/student/dashboard?message=booking_success&id=" + bookingId);

        } catch (Exception e) {
            logger.error("Failed to book meal for user: " + userId, e);
            response.sendRedirect(request.getContextPath()
                    + "/student/book-meal?error=booking_failed");
        }
    }
}
