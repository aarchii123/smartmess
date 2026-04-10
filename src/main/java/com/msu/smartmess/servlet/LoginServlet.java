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
import java.sql.SQLException;

/**
 * Handles Faculty and Caterer login.
 * Uses database authentication only.
 */
@WebServlet(name = "LoginServlet", urlPatterns = { "/login" })
public class LoginServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(LoginServlet.class);
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.userDAO = new UserDAO();
        } catch (Exception e) {
            logger.warn("UserDAO init failed – will use fallback credentials: " + e.getMessage());
        }
    }

    /** GET → show login page */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    /** POST → authenticate */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=missing_credentials");
            return;
        }

        email = email.trim();
        password = password.trim();

        // ---- Authenticate using database ----
        try {
            User user = userDAO.validateUser(email, password);
            if (user != null) {
                createSession(request, user);
                logger.info("[LOGIN] " + email + " → " + user.getRole());
                response.sendRedirect(request.getContextPath() + "/" + getRedirectUrlByRole(user.getRole()));
                return;
            }
        } catch (SQLException e) {
            logger.error("Database error during login for: " + email, e);
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=database_error");
            return;
        }

        // ---- Login failed ----
        logger.warn("Login failed for: " + email);
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=invalid_credentials");
    }

    private void createSession(HttpServletRequest request, User user) {
        HttpSession session = request.getSession(true);
        session.setAttribute(Constants.SESSION_USER_ID, user.getUserId());
        session.setAttribute(Constants.SESSION_USER_ROLE, user.getRole());
        session.setAttribute(Constants.SESSION_USER_NAME, user.getName());
        session.setAttribute(Constants.SESSION_USER_EMAIL, user.getEmail());
        session.setAttribute(Constants.SESSION_USER, user);
    }

    private String getRedirectUrlByRole(String role) {
        if (role == null) return "login.jsp";
        switch (role) {
            case Constants.ROLE_STUDENT:  return "student/dashboard";
            case Constants.ROLE_CATERER:  return "caterer/dashboard";
            case Constants.ROLE_FACULTY:  return "faculty/dashboard";
            case "ADMIN":                 return "admin/dashboard";
            default:                      return "login.jsp";
        }
    }
}
