package com.msu.smartmess.servlet.caterer;

import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.model.Menu;
import com.msu.smartmess.model.User;
import com.msu.smartmess.util.Constants;
import com.msu.smartmess.util.DateUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "ManageMenuServlet", urlPatterns = {"/caterer/manage-menu"})
public class ManageMenuServlet extends HttpServlet {
    
    private static final Logger logger = LoggerFactory.getLogger(ManageMenuServlet.class);
    private MenuDAO menuDAO;
    
    @Override
    public void init() throws ServletException {
        this.menuDAO = new MenuDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        User user = (User) session.getAttribute(Constants.SESSION_USER);
        if (user == null || !Constants.ROLE_CATERER.equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=forbidden");
            return;
        }

        // Use caterer's hall or default when not set (dummy DB / demo)
        String effectiveHallId = (user.getHallId() != null && !user.getHallId().trim().isEmpty())
                ? user.getHallId().trim() : Constants.HALL_CENTRAL_CANTEEN;

        String date = request.getParameter("date");
        if (date == null || date.isEmpty()) {
            date = DateUtils.getCurrentDate();
        }

        // If edit mode, load existing menu
        String menuId = request.getParameter("menuId");
        if (menuId != null && !menuId.trim().isEmpty()) {
            try {
                Menu editMenu = menuDAO.getMenuById(menuId.trim());
                if (editMenu != null) {
                    request.setAttribute("editMenu", editMenu);
                    request.setAttribute("selectedDate", editMenu.getDate());
                }
            } catch (SQLException e) {
                logger.warn("Failed to load menu for editing: " + menuId, e);
            }
        }

        // Load existing menus for this caterer hall & date
        try {
            List<Menu> existingMenus = menuDAO.getMenusByHallAndDate(effectiveHallId, date);
            request.setAttribute("existingMenus", existingMenus != null ? existingMenus : new ArrayList<>());
        } catch (SQLException e) {
            logger.warn("Failed to load existing menus for hall/date", e);
            request.setAttribute("existingMenus", new ArrayList<Menu>());
        }

        request.setAttribute("selectedDate", request.getAttribute("selectedDate") != null ? request.getAttribute("selectedDate") : date);
        request.getRequestDispatcher("/caterer/manage-menu.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute(Constants.SESSION_USER);
        if (user == null || !Constants.ROLE_CATERER.equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String date = request.getParameter("date");
        String mealType = request.getParameter("mealType");
        String menuId = request.getParameter("menuId");
        try {
            String effectiveHallId = (user.getHallId() != null && !user.getHallId().trim().isEmpty())
                    ? user.getHallId().trim() : Constants.HALL_CENTRAL_CANTEEN;
            
            if (date != null) date = date.trim();
            if (mealType != null) mealType = mealType.trim().toUpperCase();
            
            // Validate required fields
            if (date == null || date.isEmpty() || mealType == null || mealType.isEmpty()) {
                String error = URLEncoder.encode("Please fill all required fields (Date and Meal Type)", StandardCharsets.UTF_8);
                response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?error=" + error);
                return;
            }

            // Build Menu object (create or update)
            Menu menu = new Menu();
            if (menuId != null && !menuId.trim().isEmpty()) {
                menu.setMenuId(menuId.trim());
            }
            menu.setHallId(effectiveHallId);
            menu.setDate(date);
            menu.setMealType(mealType);
            String createdBy = user.getUserId();
            menu.setCreatedBy(createdBy != null && !createdBy.isEmpty() ? createdBy : "caterer");
            menu.setAvailable(true);
            
            // Collect Items and compute menu price
            List<Menu.MenuItem> items = new ArrayList<>();
            String[] itemNames = request.getParameterValues("itemName");
            String[] itemDescriptions = request.getParameterValues("itemDescription");
            String[] itemPrices = request.getParameterValues("itemPrice");
            double totalPrice = 0.0;
            
            if (itemNames != null && itemNames.length > 0) {
                for (int i = 0; i < itemNames.length; i++) {
                    if (itemNames[i] != null && !itemNames[i].trim().isEmpty()) {
                        Menu.MenuItem item = new Menu.MenuItem();
                        item.setName(itemNames[i].trim());
                        item.setDescription(itemDescriptions != null && i < itemDescriptions.length ? itemDescriptions[i].trim() : "");

                        double itemPrice;
                        if (itemPrices != null && i < itemPrices.length && itemPrices[i] != null && !itemPrices[i].trim().isEmpty()) {
                            try {
                                itemPrice = Double.parseDouble(itemPrices[i].trim());
                                if (itemPrice < 0) {
                                    String error = URLEncoder.encode("Item price cannot be negative.", StandardCharsets.UTF_8);
                                    response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                                            + "&error=" + error);
                                    return;
                                }
                            } catch (NumberFormatException ex) {
                                String error = URLEncoder.encode("Invalid price for item: " + itemNames[i], StandardCharsets.UTF_8);
                                response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                                        + "&error=" + error);
                                return;
                            }
                        } else {
                            String error = URLEncoder.encode("Please enter a price for: " + itemNames[i], StandardCharsets.UTF_8);
                            response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                                    + "&error=" + error);
                            return;
                        }
                        item.setPrice(itemPrice);
                        totalPrice += itemPrice;
                        item.setVeg(true);
                        items.add(item);
                    }
                }
            }
            menu.setPrice(totalPrice);
            menu.setItems(items);
            
            // Ensure at least one item is submitted
            if (items.isEmpty()) {
                String error = URLEncoder.encode("Please add at least one item to the menu.", StandardCharsets.UTF_8);
                response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                        + "&error=" + error);
                return;
            }
            
            if (menu.getMenuId() != null && !menu.getMenuId().trim().isEmpty()) {
                menuDAO.updateMenu(menu);
            } else {
                menuDAO.createMenu(menu);
            }
            logger.info("Menu saved for hall " + effectiveHallId + " on " + date + " (" + mealType + ")");
            
            // Redirect back to manage menu so caterer can see saved menus
            response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                    + "&message=menu_saved");
            
        } catch (NumberFormatException e) {
            logger.warn("Invalid menu item price format", e);
            String error = URLEncoder.encode("Invalid item price entered. Please enter numeric values.", StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(date, StandardCharsets.UTF_8)
                    + "&error=" + error);
        } catch (SQLException e) {
            logger.error("Database error while saving menu", e);
            String error = URLEncoder.encode("Database error: " + e.getMessage(), StandardCharsets.UTF_8);
            response.sendRedirect(request.getContextPath() + "/caterer/manage-menu?date=" + URLEncoder.encode(request.getParameter("date"), StandardCharsets.UTF_8)
                    + "&error=" + error);
        }
    }
}
