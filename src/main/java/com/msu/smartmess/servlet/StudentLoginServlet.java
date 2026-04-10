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
 * Handles student login using 10-digit PRN number.
 * Uses database authentication only.
 */
@WebServlet(name = "StudentLoginServlet", urlPatterns = { "/student-login" })
public class StudentLoginServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(StudentLoginServlet.class);
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.userDAO = new UserDAO();
        } catch (Exception e) {
            logger.warn("UserDAO init failed – running in dummy-only mode: " + e.getMessage());
        }
    }

    /** GET → show student login page */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // If already logged in, go straight to dashboard
        HttpSession session = request.getSession(false);
        if (session != null && Constants.ROLE_STUDENT.equals(session.getAttribute(Constants.SESSION_USER_ROLE))) {
            response.sendRedirect(request.getContextPath() + "/student/dashboard");
            return;
        }
        request.getRequestDispatcher("/student-login.jsp").forward(request, response);
    }

    /** POST → authenticate student by PRN */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String prn = request.getParameter("prn");
        String password = request.getParameter("password");

        if (prn == null || prn.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=missing_credentials");
            return;
        }

        prn = prn.trim();
        password = password.trim();

        // Must be exactly 10 digits
        if (!prn.matches("\\d{10}")) {
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=invalid_prn");
            return;
        }

        // ---- Validate using database ----
        try {
            User user = userDAO.validateStudentByPrn(prn, password);
            if (user != null && Constants.ROLE_STUDENT.equals(user.getRole())) {
                createSession(request, user, prn);
                logger.info("[LOGIN] Student PRN=" + prn);
                response.sendRedirect(request.getContextPath() + "/student/dashboard");
                return;
            }
        } catch (SQLException e) {
            logger.error("Database error during student login for PRN: " + prn, e);
            response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=database_error");
            return;
        }

        // ---- Login failed ----
        logger.warn("Student login failed for PRN: " + prn);
        response.sendRedirect(request.getContextPath() + "/student-login.jsp?error=invalid_credentials");
    }

    private void createSession(HttpServletRequest request, User user, String prn) {
        HttpSession session = request.getSession(true);
        session.setAttribute(Constants.SESSION_USER_ID, user.getUserId());
        session.setAttribute(Constants.SESSION_USER_ROLE, user.getRole());
        session.setAttribute(Constants.SESSION_USER_NAME, user.getName());
        session.setAttribute(Constants.SESSION_USER_EMAIL, user.getEmail());
        session.setAttribute(Constants.SESSION_USER, user);
        session.setAttribute("prn", prn);
    }
}
