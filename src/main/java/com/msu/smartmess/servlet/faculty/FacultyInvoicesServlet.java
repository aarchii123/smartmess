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

@WebServlet(name = "FacultyInvoicesServlet", urlPatterns = {"/faculty/invoices"})
public class FacultyInvoicesServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyInvoicesServlet.class);
    private InvoiceDAO invoiceDAO;

    @Override
    public void init() throws ServletException {
        this.invoiceDAO = new InvoiceDAO();
    }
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
        double totalPending = 0.0;
        double totalPaid = 0.0;
        try {
            invoices = invoiceDAO.getInvoicesByFaculty(userId);
            for (Invoice inv : invoices) {
                if ("PAID".equalsIgnoreCase(inv.getStatus())) totalPaid += inv.getTotalAmount();
                else totalPending += inv.getTotalAmount();
            }
        } catch (Exception e) {
            logger.warn("Could not load invoices: " + e.getMessage());
        }

        request.setAttribute("userName", userName);
        request.setAttribute("invoices", invoices);
        request.setAttribute("totalPending", totalPending);
        request.setAttribute("totalPaid", totalPaid);
        request.getRequestDispatcher("/faculty/invoices.jsp").forward(request, response);
    }
}
