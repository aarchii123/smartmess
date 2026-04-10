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

/**
 * Admin login servlet.
 * Tries database first, then falls back to hardcoded credentials.
 *
 * ADMIN CREDENTIALS:
 * Email: admin@msu.ac.in / Password: admin123
 */
@WebServlet(name = "AdminLoginServlet", urlPatterns = { "/admin/login" })
public class AdminLoginServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(AdminLoginServlet.class);
    private UserDAO userDAO;

    // Hardcoded fallback credentials
    private static final String ADMIN_EMAIL = "admin@msu.ac.in";
    private static final String ADMIN_PASSWORD = "admin123";
    private static final String ADMIN_NAME = "System Admin";
    private static final String ADMIN_ID = "admin-001";

    @Override
    public void init() throws ServletException {
        try {
            this.userDAO = new UserDAO();
        } catch (Exception e) {
            logger.warn("UserDAO init failed – will use fallback credentials: " + e.getMessage());
        }
    }

    /** GET → show admin login page */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && "ADMIN".equals(session.getAttribute(Constants.SESSION_USER_ROLE))) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            return;
        }
        request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
    }

    /** POST → authenticate admin */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || password == null
                || email.trim().isEmpty() || password.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/login?error=missing_credentials");
            return;
        }

        email = email.trim();
        password = password.trim();

        // ---- Step 1: Try database login ----
        if (userDAO != null) {
            try {
                User user = userDAO.validateUser(email, password);
                if (user != null && "ADMIN".equals(user.getRole())) {
                    createAdminSession(request, user.getUserId(), user.getName());
                    logger.info("[DB LOGIN] Admin: " + email);
                    response.sendRedirect(request.getContextPath() + "/admin/dashboard");
                    return;
                }
            } catch (Exception e) {
                logger.warn("DB admin login error (will try fallback): " + e.getMessage());
            }
        }

        // ---- Step 2: Fallback to hardcoded credentials ----
        if (ADMIN_EMAIL.equalsIgnoreCase(email) && ADMIN_PASSWORD.equals(password)) {
            createAdminSession(request, ADMIN_ID, ADMIN_NAME);
            logger.info("[FALLBACK LOGIN] Admin: " + email);
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            return;
        }

        // ---- Login failed ----
        logger.warn("Admin login failed for: " + email);
        response.sendRedirect(request.getContextPath() + "/admin/login?error=invalid_credentials");
    }

    private void createAdminSession(HttpServletRequest request, String userId, String name) {
        HttpSession session = request.getSession(true);
        session.setAttribute(Constants.SESSION_USER_ID, userId);
        session.setAttribute(Constants.SESSION_USER_ROLE, "ADMIN");
        session.setAttribute(Constants.SESSION_USER_NAME, name);
        User u = new User();
        u.setUserId(userId);
        u.setName(name);
        u.setRole("ADMIN");
        session.setAttribute(Constants.SESSION_USER, u);
    }
}
