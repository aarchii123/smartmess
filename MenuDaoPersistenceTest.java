import com.msu.smartmess.dao.MenuDAO;
import com.msu.smartmess.model.Menu;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MenuDaoPersistenceTest {
    public static void main(String[] args) {
        MenuDAO dao = new MenuDAO();
        Menu menu = new Menu();
        menu.setHallId("central-canteen");
        menu.setDate("2026-04-07");
        menu.setMealType("LUNCH");
        menu.setCreatedBy("test-caterer");
        menu.setAvailable(true);
        List<Menu.MenuItem> items = new ArrayList<>();
        Menu.MenuItem item = new Menu.MenuItem();
        item.setName("Test Sabzi");
        item.setDescription("Test description");
        item.setVeg(true);
        item.setPrice(75.0);
        items.add(item);
        menu.setItems(items);
        menu.setPrice(75.0);
        try {
            String menuId = dao.createMenu(menu);
            System.out.println("MENU_CREATED:" + menuId);
        } catch (SQLException e) {
            System.err.println("MENU_CREATE_FAILED: " + e.getMessage());
        }
    }
}
