package com.msu.smartmess.servlet.caterer;

import com.msu.smartmess.dao.BookingDAO;
import com.msu.smartmess.model.Booking;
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
import java.util.List;
import java.util.stream.Collectors;

@WebServlet(name = "ViewBookingsServlet", urlPatterns = {"/caterer/view-bookings"})
public class ViewBookingsServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(ViewBookingsServlet.class);
    private BookingDAO bookingDAO;

    @Override
    public void init() throws ServletException {
        this.bookingDAO = new BookingDAO();
    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        String catererHallId = (String) session.getAttribute("hallId");
        if (catererHallId == null) catererHallId = "hansa-mehta";

        String filterDate = request.getParameter("date");
        if (filterDate == null || filterDate.isEmpty()) filterDate = DateUtils.getCurrentDate();

        String filterStatus = request.getParameter("status");

        List<Booking> bookings = new ArrayList<>();
        try {
            bookings = bookingDAO.getBookingsByHallAndDate(catererHallId, filterDate);
            if (filterStatus != null && !filterStatus.isEmpty() && !"ALL".equalsIgnoreCase(filterStatus)) {
                final String fs = filterStatus;
                bookings = bookings.stream().filter(b -> fs.equalsIgnoreCase(b.getStatus())).collect(Collectors.toList());
            }
        } catch (Exception e) {
            logger.warn("Could not load bookings: " + e.getMessage());
        }

        request.setAttribute("bookings", bookings);
        request.setAttribute("filterDate", filterDate);
        request.setAttribute("filterStatus", filterStatus);
        request.setAttribute("hallId", catererHallId);
        request.setAttribute("userName", session.getAttribute(Constants.SESSION_USER_NAME));
        request.getRequestDispatcher("/caterer/view-bookings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String bookingId = request.getParameter("bookingId");
        String newStatus = request.getParameter("status");
        if (bookingId != null && newStatus != null) {
            try {
                bookingDAO.updateBookingStatus(bookingId, newStatus);
            } catch (Exception e) {
                logger.error("Failed to update booking status: " + e.getMessage(), e);
            }
        }
        response.sendRedirect(request.getContextPath() + "/caterer/view-bookings?message=status_updated");
    }
}
