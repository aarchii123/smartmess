package com.msu.smartmess.servlet.faculty;

import com.msu.smartmess.dao.FacultyDAO;
import com.msu.smartmess.dao.InvoiceDAO;
import com.msu.smartmess.model.Faculty;
import com.msu.smartmess.model.Invoice;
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

@WebServlet(name = "FacultyDashboardServlet", urlPatterns = { "/faculty/dashboard" })
public class FacultyDashboardServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyDashboardServlet.class);
    private InvoiceDAO invoiceDAO;
    private FacultyDAO facultyDAO;

    @Override
    public void init() throws ServletException {
        this.invoiceDAO = new InvoiceDAO();
        this.facultyDAO = new FacultyDAO();
    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);

        // Role guard — also allow ADMIN to view
        String role = (String) session.getAttribute(Constants.SESSION_USER_ROLE);
        if (!Constants.ROLE_FACULTY.equals(role) && !"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=forbidden");
            return;
        }

        List<Invoice> invoices = new ArrayList<>();
        double pendingAmount = 0.0;
        Faculty facultyProfile = null;

        try {
            invoices = invoiceDAO.getInvoicesByFaculty(userId);
            pendingAmount = invoices.stream()
                    .filter(i -> "PENDING".equalsIgnoreCase(i.getStatus()))
                    .mapToDouble(Invoice::getTotalAmount)
                    .sum();
        } catch (Exception e) {
            logger.warn("Could not load invoices: " + e.getMessage());
        }

        if (Constants.ROLE_FACULTY.equals(role)) {
            try {
                User sessionUser = (User) session.getAttribute(Constants.SESSION_USER);
                String facultyId = null;
                if (sessionUser != null && sessionUser.getFacultyId() != null && !sessionUser.getFacultyId().isEmpty()) {
                    facultyId = sessionUser.getFacultyId();
                }
                if (facultyId == null || facultyId.isEmpty()) {
                    facultyId = userId;
                }
                facultyProfile = facultyDAO.getFacultyById(facultyId);
            } catch (Exception e) {
                logger.warn("Could not load faculty profile: " + e.getMessage());
            }
        }

        request.setAttribute("invoices", invoices);
        request.setAttribute("pendingAmount", pendingAmount);
        request.setAttribute("userName", userName);
        request.setAttribute("facultyProfile", facultyProfile);

        request.getRequestDispatcher("/faculty/dashboard.jsp").forward(request, response);
    }
}
