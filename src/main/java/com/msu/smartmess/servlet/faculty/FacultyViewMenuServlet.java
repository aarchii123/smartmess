package com.msu.smartmess.servlet.faculty;

import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.dao.UserDAO;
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
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet(name = "FacultyViewMenuServlet", urlPatterns = {"/faculty/view-menu"})
public class FacultyViewMenuServlet extends HttpServlet {

    private static final Logger logger = LoggerFactory.getLogger(FacultyViewMenuServlet.class);
    private MenuDAO menuDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        this.menuDAO = new MenuDAO();
        this.userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute(Constants.SESSION_USER_ID) == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }
        String role = (String) session.getAttribute(Constants.SESSION_USER_ROLE);
        if (!Constants.ROLE_FACULTY.equals(role)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=forbidden");
            return;
        }

        String targetDate = request.getParameter("date");
        if (targetDate == null || targetDate.isEmpty()) {
            targetDate = DateUtils.getCurrentDate();
        }
        String hallId = request.getParameter("hallId");
        final String queryDate = targetDate;

        try {
            List<Menu> menus = menuDAO.getAllMenusForDate(queryDate);
            if (hallId != null && !hallId.isEmpty() && !"ALL".equalsIgnoreCase(hallId)) {
                String finalHallId = hallId;
                menus = menus.stream().filter(m -> finalHallId.equals(m.getHallId()))
                        .collect(Collectors.toList());
            }

            // Filter menus based on booking availability
            menus = menus.stream().filter(m -> DateUtils.isBookingAllowed(m.getMealType(), queryDate))
                    .collect(Collectors.toList());

            Map<String, String> catererNames = new HashMap<>();
            for (Menu menu : menus) {
                String catererId = menu.getCreatedBy();
                if (catererId != null && !catererId.isEmpty() && !catererNames.containsKey(catererId)) {
                    try {
                        User caterer = userDAO.getUserById(catererId);
                        catererNames.put(catererId, caterer != null ? caterer.getName() : catererId);
                    } catch (SQLException e) {
                        catererNames.put(catererId, catererId);
                        logger.warn("Unable to resolve caterer name for " + catererId, e);
                    }
                }
            }

            request.setAttribute("menus", menus);
            request.setAttribute("catererNames", catererNames);
            request.setAttribute("selectedDate", targetDate);
            request.setAttribute("selectedHallId", hallId);
            request.getRequestDispatcher("/faculty/view-menu.jsp").forward(request, response);
        } catch (SQLException e) {
            logger.error("Error loading faculty menus", e);
            request.setAttribute("error", "Failed to load menus.");
            request.getRequestDispatcher("/faculty/view-menu.jsp").forward(request, response);
        }
    }
}

