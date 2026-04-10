package com.msu.smartmess.servlet.faculty;

import com.msu.smartmess.dao.BookingDAO;
import com.msu.smartmess.dao.DeliveryDAO;
import com.msu.smartmess.model.Booking;
import com.msu.smartmess.model.Delivery;
import com.msu.smartmess.util.Constants;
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
import java.util.List;

@WebServlet(name = "FacultyTrackDeliveryServlet", urlPatterns = {"/faculty/track-delivery"})
public class FacultyTrackDeliveryServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyTrackDeliveryServlet.class);
    private BookingDAO bookingDAO;
    private DeliveryDAO deliveryDAO;

    @Override
    public void init() throws ServletException {
        this.bookingDAO = new BookingDAO();
        this.deliveryDAO = new DeliveryDAO();
    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }
        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);

        // Get all FACULTY_REFRESHMENT bookings for this user
        List<Booking> facultyBookings = new ArrayList<>();
        List<Object[]> bookingWithDelivery = new ArrayList<>();
        try {
            List<Booking> all = bookingDAO.getBookingsByUser(userId);
            for (Booking b : all) {
                if (Constants.BOOKING_TYPE_FACULTY.equals(b.getBookingType())) {
                    facultyBookings.add(b);
                    Delivery d = deliveryDAO.getDeliveryByBookingId(b.getBookingId());
                    bookingWithDelivery.add(new Object[]{b, d});
                }
            }
        } catch (Exception e) {
            logger.warn("Could not load faculty bookings: " + e.getMessage());
        }

        request.setAttribute("userName", userName);
        request.setAttribute("facultyBookings", facultyBookings);
        request.setAttribute("bookingWithDelivery", bookingWithDelivery);
        request.getRequestDispatcher("/faculty/track-delivery.jsp").forward(request, response);
    }
}
