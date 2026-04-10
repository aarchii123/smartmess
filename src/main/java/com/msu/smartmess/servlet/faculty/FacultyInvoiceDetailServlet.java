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
import java.sql.SQLException;

@WebServlet(name = "FacultyInvoiceDetailServlet", urlPatterns = {"/faculty/invoice-details"})
public class FacultyInvoiceDetailServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyInvoiceDetailServlet.class);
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
        String invoiceId = request.getParameter("id");
        Invoice invoice = null;
        if (invoiceId != null) {
            try {
                invoice = invoiceDAO.getInvoiceById(invoiceId);
            } catch (SQLException e) {
                logger.error("Database error fetching invoice: " + invoiceId, e);
                response.sendRedirect(request.getContextPath() + "/faculty/invoices?error=database_error");
                return;
            }
        }
        if (invoice == null) {
            response.sendRedirect(request.getContextPath() + "/faculty/invoices?error=invoice_not_found");
            return;
        }
        request.setAttribute("invoice", invoice);
        request.setAttribute("userName", session.getAttribute(Constants.SESSION_USER_NAME));
        request.getRequestDispatcher("/faculty/invoice-details.jsp").forward(request, response);
    }
}
