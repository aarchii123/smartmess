package com.msu.smartmess.servlet.student;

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

@WebServlet(name = "StudentDashboardServlet", urlPatterns = { "/student/dashboard" })
public class StudentDashboardServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(StudentDashboardServlet.class);
    private BookingDAO bookingDAO;

    @Override
    public void init() throws ServletException {
        this.bookingDAO = new BookingDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=unauthorized");
            return;
        }

        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);

        List<Booking> allBookings = new ArrayList<>();
        List<Booking> recentBookings = new ArrayList<>();
        List<Booking> todayBookings = new ArrayList<>();

        try {
            allBookings = bookingDAO.getBookingsByUser(userId);
            String today = DateUtils.getCurrentDate();
            recentBookings = allBookings.stream().limit(5).collect(Collectors.toList());
            todayBookings = allBookings.stream()
                    .filter(b -> today.equals(b.getDate()))
                    .collect(Collectors.toList());
        } catch (Exception e) {
            logger.warn("Could not load bookings: " + e.getMessage());
        }

        request.setAttribute("userName", userName);
        request.setAttribute("recentBookings", recentBookings);
        request.setAttribute("todayBookings", todayBookings);
        request.setAttribute("totalBookings", allBookings.size());

        request.getRequestDispatcher("/student/dashboard.jsp").forward(request, response);
    }
}

