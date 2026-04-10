package com.msu.smartmess.filter;

import com.msu.smartmess.util.Constants;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;

@WebFilter(filterName = "AuthFilter", urlPatterns = {
        "/student/*", "/caterer/*", "/faculty/*", "/admin/*"
})
public class AuthFilter implements Filter {

    private static final Logger logger = LoggerFactory.getLogger(AuthFilter.class);

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        logger.info("AuthFilter initialized");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();

        // Allow admin login page to pass through without auth
        if (requestURI.equals(contextPath + "/admin/login")
                || requestURI.equals(contextPath + "/admin/login.jsp")) {
            chain.doFilter(request, response);
            return;
        }

        // Check if user is logged in at all
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            logger.warn("Unauthorized access attempt to: " + requestURI);
            // Send students to student login; others to staff login
            if (requestURI.startsWith(contextPath + "/student/")) {
                httpResponse.sendRedirect(contextPath + "/student-login.jsp?error=unauthorized");
            } else if (requestURI.startsWith(contextPath + "/admin/")) {
                httpResponse.sendRedirect(contextPath + "/admin/login");
            } else {
                httpResponse.sendRedirect(contextPath + "/login.jsp?error=unauthorized");
            }
            return;
        }

        String userRole = (String) session.getAttribute(Constants.SESSION_USER_ROLE);

        // --- ADMIN can access ALL areas ---
        if ("ADMIN".equals(userRole)) {
            chain.doFilter(request, response);
            return;
        }

        // --- Student area ---
        if (requestURI.startsWith(contextPath + "/student/")
                && !Constants.ROLE_STUDENT.equals(userRole)) {
            logger.warn("Student area denied for role: " + userRole);
            httpResponse.sendRedirect(contextPath + "/login.jsp?error=forbidden");
            return;
        }

        // --- Caterer area ---
        if (requestURI.startsWith(contextPath + "/caterer/")
                && !Constants.ROLE_CATERER.equals(userRole)) {
            logger.warn("Caterer area denied for role: " + userRole);
            httpResponse.sendRedirect(contextPath + "/login.jsp?error=forbidden");
            return;
        }

        // --- Faculty area ---
        if (requestURI.startsWith(contextPath + "/faculty/")
                && !Constants.ROLE_FACULTY.equals(userRole)) {
            logger.warn("Faculty area denied for role: " + userRole);
            httpResponse.sendRedirect(contextPath + "/login.jsp?error=forbidden");
            return;
        }

        // --- Admin area (non-admin user) ---
        if (requestURI.startsWith(contextPath + "/admin/")) {
            logger.warn("Admin area denied for role: " + userRole);
            httpResponse.sendRedirect(contextPath + "/admin/login");
            return;
        }

        // All checks passed – continue
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        logger.info("AuthFilter destroyed");
    }
}
