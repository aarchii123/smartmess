package com.msu.smartmess.servlet.faculty;

import com.msu.smartmess.dao.InvoiceDAO;
import com.msu.smartmess.model.Invoice;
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

@WebServlet(name = "FacultyGenerateReportServlet", urlPatterns = {"/faculty/generate-report"})
public class FacultyGenerateReportServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyGenerateReportServlet.class);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }
        String userId = (String) session.getAttribute(Constants.SESSION_USER_ID);
        String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);

        List<Invoice> invoices = new ArrayList<>();
        double totalSpend = 0.0;
        try {
            invoices = new InvoiceDAO().getInvoicesByFaculty(userId);
            for (Invoice inv : invoices) {
                totalSpend += inv.getTotalAmount();
            }
        } catch (Exception e) {
            logger.error("Could not load report data: " + e.getMessage(), e);
        }

        request.setAttribute("userName", userName);
        request.setAttribute("invoices", invoices);
        request.setAttribute("totalSpend", totalSpend);
        request.getRequestDispatcher("/faculty/generate-report.jsp").forward(request, response);
    }
}
