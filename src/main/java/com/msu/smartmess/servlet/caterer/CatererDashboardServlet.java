package com.msu.smartmess.servlet.caterer;

import com.msu.smartmess.dao.BookingDAO;
import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.model.Booking;
import com.msu.smartmess.model.Menu;
import com.msu.smartmess.model.User;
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

@WebServlet(name = "CatererDashboardServlet", urlPatterns = { "/caterer/dashboard" })
public class CatererDashboardServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(CatererDashboardServlet.class);
    private BookingDAO bookingDAO;
    private MenuDAO menuDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.bookingDAO = new BookingDAO();
            this.menuDAO = new MenuDAO();
        } catch (Exception e) {
            logger.warn("DAO init failed – caterer dashboard will show empty data: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        String role = (String) session.getAttribute(Constants.SESSION_USER_ROLE);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);

        // Role guard — also allow ADMIN to view
        if (!Constants.ROLE_CATERER.equals(role) && !"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=forbidden");
            return;
        }

        // Get hall ID — from User object in session or default
        String hallId = "hansa-mehta"; // default for demo
        Object userObj = session.getAttribute(Constants.SESSION_USER);
        if (userObj instanceof User) {
            User user = (User) userObj;
            if (user.getHallId() != null && !user.getHallId().isEmpty()) {
                hallId = user.getHallId();
            }
        }

        List<Booking> todayBookings = new ArrayList<>();
        List<Menu> todayMenus = new ArrayList<>();

        // Try loading from DB — silently ignore if not connected
        if (bookingDAO != null && menuDAO != null) {
            try {
                String today = DateUtils.getCurrentDate();
                todayBookings = bookingDAO.getBookingsByHallAndDate(hallId, today);
                todayMenus = menuDAO.getMenusByHallAndDate(hallId, today);
            } catch (Exception e) {
                logger.warn("Could not load caterer dashboard data from DB: " + e.getMessage());
            }
        }

        request.setAttribute("userName", userName);
        request.setAttribute("hallId", hallId);
        request.setAttribute("todayBookings", todayBookings);
        request.setAttribute("totalBookings", todayBookings.size());
        request.setAttribute("todayMenus", todayMenus);

        request.getRequestDispatcher("/caterer/dashboard.jsp").forward(request, response);
    }
}
