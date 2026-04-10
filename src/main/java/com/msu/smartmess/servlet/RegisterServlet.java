package com.msu.smartmess.servlet;

import com.msu.smartmess.dao.UserDAO;
import com.msu.smartmess.model.User;
import com.msu.smartmess.util.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet(name = "RegisterServlet", urlPatterns = { "/register" })
public class RegisterServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(RegisterServlet.class);
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        this.userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String role = request.getParameter("role");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String prn = request.getParameter("prn");
        String hallId = request.getParameter("hallId");

        // Basic validation
        if (name == null || name.trim().isEmpty() || role == null || role.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/register.jsp?error=missing_fields");
            return;
        }

        try {
            String userId = UUID.randomUUID().toString();
            User user = new User();
            user.setUserId(userId);
            user.setName(name.trim());
            user.setRole(role.trim());
            user.setPassword(password); // In production: hash with BCrypt

            if (Constants.ROLE_STUDENT.equals(role)) {
                // Students login with 10-digit PRN
                if (prn == null || !prn.matches("\\d{10}")) {
                    response.sendRedirect(request.getContextPath() + "/register.jsp?error=missing_fields");
                    return;
                }
                if (userDAO.prnExists(prn)) {
                    response.sendRedirect(request.getContextPath() + "/register.jsp?error=email_exists");
                    return;
                }
                user.setPrn(prn.trim());
                user.setEmail(prn + "@student.msu.ac.in"); // auto-generate email for students
            } else {
                // Faculty and Caterers use email
                if (email == null || email.trim().isEmpty()) {
                    response.sendRedirect(request.getContextPath() + "/register.jsp?error=missing_fields");
                    return;
                }
                if (userDAO.emailExists(email.trim())) {
                    response.sendRedirect(request.getContextPath() + "/register.jsp?error=email_exists");
                    return;
                }
                user.setEmail(email.trim());
            }

            if (hallId != null && !hallId.trim().isEmpty()) {
                user.setHallId(hallId.trim());
            }

            userDAO.createUser(user);

            logger.info("User registered: " + (prn != null ? "PRN=" + prn : "Email=" + email) + " Role=" + role);

            // Redirect to appropriate login
            if (Constants.ROLE_STUDENT.equals(role)) {
                response.sendRedirect(request.getContextPath() + "/student-login.jsp?message=registration_success");
            } else {
                response.sendRedirect(request.getContextPath() + "/login.jsp?message=registration_success");
            }

        } catch (SQLException e) {
            logger.error("Registration DB error", e);
            String reason = URLEncoder.encode(e.getMessage(), StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/register.jsp?error=database_error&reason=" + reason);
        } catch (Exception e) {
            logger.error("Registration error", e);
            String reason = URLEncoder.encode(e.getMessage(), StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/register.jsp?error=registration_failed&reason=" + reason);
        }
    }
}
