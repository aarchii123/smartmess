package com.msu.smartmess.servlet.student;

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
import java.io.PrintWriter;
import java.util.List;

/**
 * AJAX endpoint: returns menu items as JSON for a given hall + date + mealType.
 * Used by the Single Dish booking feature on book-meal.jsp.
 *
 * URL: /student/menu-items?hallId=...&date=...&mealType=...
 */
@WebServlet(name = "MenuItemsServlet", urlPatterns = {"/student/menu-items"})
public class MenuItemsServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(MenuItemsServlet.class);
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

        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");

        String hallId   = request.getParameter("hallId");
        String date     = request.getParameter("date");
        String mealType = request.getParameter("mealType");

        if (date == null || date.isEmpty()) date = DateUtils.getCurrentDate();

        PrintWriter out = response.getWriter();

        try {
            if (hallId == null || hallId.isEmpty() || mealType == null || mealType.isEmpty() || menuDAO == null) {
                out.print("[]");
                return;
            }

            List<Menu> menus = menuDAO.getMenusByHallAndDate(hallId, date);

            // Find the matching meal
            Menu matched = null;
            for (Menu m : menus) {
                if (mealType.equalsIgnoreCase(m.getMealType())) {
                    matched = m;
                    break;
                }
            }

            if (matched == null || matched.getItems() == null || matched.getItems().isEmpty()) {
                out.print("[]");
                return;
            }

            // Build JSON array manually (no external JSON library needed)
            StringBuilder sb = new StringBuilder("[");
            List<Menu.MenuItem> items = matched.getItems();
            for (int i = 0; i < items.size(); i++) {
                Menu.MenuItem item = items.get(i);
                sb.append("{");
                sb.append("\"name\":").append(jsonStr(item.getName())).append(",");
                sb.append("\"description\":").append(jsonStr(item.getDescription())).append(",");
                sb.append("\"isVeg\":").append(item.isVeg()).append(",");
                sb.append("\"price\":").append(item.getPrice());
                sb.append("}");
                if (i < items.size() - 1) sb.append(",");
            }
            sb.append("]");

            out.print(sb.toString());

        } catch (Exception e) {
            logger.error("Error fetching menu items", e);
            out.print("[]");
        }
    }

    private String jsonStr(String s) {
        if (s == null) return "\"\"";
        return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"")
                       .replace("\n", "\\n").replace("\r", "\\r") + "\"";
    }
}
