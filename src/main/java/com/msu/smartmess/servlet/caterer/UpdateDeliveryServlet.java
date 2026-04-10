package com.msu.smartmess.servlet.caterer;

import com.msu.smartmess.dao.DeliveryDAO;
import com.msu.smartmess.model.Delivery;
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
import java.util.List;

@WebServlet(name = "UpdateDeliveryServlet", urlPatterns = {"/caterer/update-delivery"})
public class UpdateDeliveryServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(UpdateDeliveryServlet.class);
    private DeliveryDAO deliveryDAO;

    @Override
    public void init() throws ServletException {
        this.deliveryDAO = new DeliveryDAO();
    }
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }
        String hallId = (String) session.getAttribute("hallId");
        if (hallId == null) hallId = "hansa-mehta";

        List<Delivery> deliveries;
        try {
            deliveries = deliveryDAO.getDeliveriesByHall(hallId);
        } catch (Exception e) {
            logger.warn("Could not load deliveries: " + e.getMessage());
            deliveries = new java.util.ArrayList<>();
        }
        request.setAttribute("deliveries", deliveries);
        request.setAttribute("userName", session.getAttribute(Constants.SESSION_USER_NAME));
        request.setAttribute("hallId", hallId);
        request.getRequestDispatcher("/caterer/update-delivery.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }
        String deliveryId = request.getParameter("deliveryId");
        String status = request.getParameter("status");

        if (deliveryId != null && status != null) {
            try {
                deliveryDAO.updateDeliveryStatus(deliveryId, status, session.getAttribute(Constants.SESSION_USER_ID).toString());
                logger.info("Delivery " + deliveryId + " updated to " + status);
            } catch (Exception e) {
                logger.error("Failed to update delivery status: " + e.getMessage(), e);
            }
        }

        // Respond with JSON for AJAX or redirect
        String accept = request.getHeader("Accept");
        if (accept != null && accept.contains("application/json")) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\":true,\"status\":\"" + status + "\"}");
        } else {
            response.sendRedirect(request.getContextPath() + "/caterer/update-delivery?message=updated");
        }
    }
}
