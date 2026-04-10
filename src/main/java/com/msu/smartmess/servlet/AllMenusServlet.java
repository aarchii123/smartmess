package com.msu.smartmess.servlet;

import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.model.Menu;
import com.msu.smartmess.util.DateUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.util.List;

/**
 * Publicly accessible menu page – shows ALL mess menus from all halls.
 * No login required (open page).
 */
@WebServlet(name = "AllMenusServlet", urlPatterns = {"/all-menus"})
public class AllMenusServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(AllMenusServlet.class);
    private MenuDAO menuDAO;

    @Override
    public void init() throws ServletException {
        try {
            this.menuDAO = new MenuDAO();
        } catch (Exception e) {
            logger.warn("MenuDAO init failed: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String date = request.getParameter("date");
        if (date == null || date.isEmpty()) date = DateUtils.getCurrentDate();

        String hallId = request.getParameter("hallId");

        List<Menu> menus = null;
        try {
            if (hallId != null && !hallId.isEmpty() && !"ALL".equalsIgnoreCase(hallId)) {
                menus = menuDAO.getMenusByHallAndDate(hallId, date);
            } else {
                menus = menuDAO.getAllMenusForDate(date);
            }
        } catch (Exception e) {
            logger.warn("Could not load all menus: " + e.getMessage());
        }

        request.setAttribute("menus", menus);
        request.setAttribute("selectedDate", date);
        request.setAttribute("selectedHallId", hallId);
        request.getRequestDispatcher("/all-menus.jsp").forward(request, response);
    }
}
