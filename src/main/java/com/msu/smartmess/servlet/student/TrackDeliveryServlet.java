package com.msu.smartmess.servlet.student;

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

@WebServlet(name = "TrackDeliveryServlet", urlPatterns = {"/student/track-delivery"})
public class TrackDeliveryServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(TrackDeliveryServlet.class);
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
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=unauthorized");
            return;
        }

        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);

        List<Booking> bookings = new ArrayList<>();
        try {
            bookings = bookingDAO.getBookingsByUser(userId);
        } catch (Exception e) {
            logger.warn("Could not load bookings: " + e.getMessage());
        }

        List<Object[]> bookingWithDelivery = new ArrayList<>();
        for (Booking b : bookings) {
            Delivery d = null;
            try {
                if (b.getDeliveryId() != null) {
                    d = deliveryDAO.getDeliveryById(b.getDeliveryId());
                }
                if (d == null) {
                    d = deliveryDAO.getDeliveryByBookingId(b.getBookingId());
                }
            } catch (Exception e) {
                logger.warn("Could not load delivery for booking " + b.getBookingId() + ": " + e.getMessage());
            }
            bookingWithDelivery.add(new Object[]{b, d});
        }

        request.setAttribute("userName", userName);
        request.setAttribute("bookings", bookings);
        request.setAttribute("bookingWithDelivery", bookingWithDelivery);
        request.getRequestDispatcher("/student/track-delivery.jsp").forward(request, response);
    }
}
