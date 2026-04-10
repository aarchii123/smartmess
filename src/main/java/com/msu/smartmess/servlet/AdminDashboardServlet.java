package com.msu.smartmess.servlet;

import com.msu.smartmess.dao.UserDAO;
import com.msu.smartmess.model.User;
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

@WebServlet(name = "AdminDashboardServlet", urlPatterns = { "/admin/dashboard", "/admin/users" })
public class AdminDashboardServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(AdminDashboardServlet.class);
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.userDAO = new UserDAO();
        } catch (Exception e) {
            logger.warn("UserDAO init failed – admin dashboard will show empty data: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Verify admin session
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute(Constants.SESSION_USER_ROLE))) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        String path = request.getServletPath();

        if ("/admin/users".equals(path)) {
            handleUsersPage(request, response);
        } else {
            handleDashboard(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute(Constants.SESSION_USER_ROLE))) {
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }

        String action = request.getParameter("action");
        if ("delete".equals(action) && userDAO != null) {
            String userId = request.getParameter("id");
            try {
                userDAO.deleteUser(userId);
                logger.info("Admin deleted user: " + userId);
            } catch (Exception e) {
                logger.error("Failed to delete user: " + userId, e);
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/users?filter=ALL");
    }

    private void handleDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        long students = 0, caterers = 0, faculty = 0;
        List<User> recent = new ArrayList<>();

        if (userDAO != null) {
            try {
                students = userDAO.countByRole(Constants.ROLE_STUDENT);
                caterers = userDAO.countByRole(Constants.ROLE_CATERER);
                faculty = userDAO.countByRole(Constants.ROLE_FACULTY);
                recent = userDAO.getAllUsers(10);
            } catch (Exception e) {
                logger.warn("Could not load user counts from DB: " + e.getMessage());
            }
        }

        request.setAttribute("totalStudents", students);
        request.setAttribute("totalCaterers", caterers);
        request.setAttribute("totalFaculty", faculty);
        request.setAttribute("totalBookings", students + caterers + faculty);
        request.setAttribute("recentUsers", recent);

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }

    private void handleUsersPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Handle delete action via GET
        String action = request.getParameter("action");
        if ("delete".equals(action) && userDAO != null) {
            String userId = request.getParameter("id");
            if (userId != null && !userId.isEmpty()) {
                try {
                    userDAO.deleteUser(userId);
                } catch (Exception e) {
                    logger.error("Failed to delete user: " + userId, e);
                }
            }
        }

        String filter = request.getParameter("filter");
        if (filter == null || filter.isEmpty())
            filter = "ALL";

        List<User> users = new ArrayList<>();
        long students = 0, caterers = 0, faculty = 0;

        if (userDAO != null) {
            try {
                if ("ALL".equals(filter)) {
                    users = userDAO.getAllUsers(100);
                } else {
                    users = userDAO.getUsersByRole(filter);
                }
                students = userDAO.countByRole(Constants.ROLE_STUDENT);
                caterers = userDAO.countByRole(Constants.ROLE_CATERER);
                faculty = userDAO.countByRole(Constants.ROLE_FACULTY);
            } catch (Exception e) {
                logger.warn("Could not load users from DB: " + e.getMessage());
            }
        }

        request.setAttribute("users", users);
        request.setAttribute("filter", filter);
        request.setAttribute("totalStudents", students);
        request.setAttribute("totalCaterers", caterers);
        request.setAttribute("totalFaculty", faculty);

        request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
    }
}
