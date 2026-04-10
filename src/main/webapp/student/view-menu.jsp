<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.msu.smartmess.model.Menu" %>
<%@ include file="../includes/header.jsp" %>

<div class="row mb-4">
    <div class="col-12">
        <h2 class="mb-0"><i class="fas fa-utensils me-2 text-primary"></i>View Menu</h2>
        <p class="text-muted">Check out today's offerings! You can book the full meal or a single dish.</p>
    </div>
</div>

<% if (request.getParameter("message") != null) { %>
<div class="alert alert-success alert-dismissible fade show" role="alert">
    <%= request.getParameter("message") %>
    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
</div>
<% } %>

<div class="row">
    <div class="col-lg-10 mx-auto">
        <div class="card shadow-sm mb-4">
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/student/view-menu" method="get"
                    class="row align-items-center g-2">
                    <div class="col-md-4 col-sm-12">
                        <label for="date" class="form-label visually-hidden">Select Date</label>
                        <input type="date" class="form-control" name="date" id="date"
                            value="<%= request.getAttribute("selectedDate") %>">
                    </div>
                    <div class="col-md-5 col-sm-12">
                        <label for="hallId" class="form-label visually-hidden">Hall</label>
                        <select class="form-select" name="hallId" id="hallId">
                            <option value="ALL">All Halls</option>
                            <%
                                String selectedHallId = (String) request.getAttribute("selectedHallId");
                                String[] halls = new String[] {"hansa-mehta","kasturba-gandhi","pandita-gargi","sarojini-devi","central-canteen"};
                                String[] hallNames = new String[] {"Hansa Mehta Hall","Kasturba Gandhi Hall","Pandita Gargi Hall","Sarojini Devi Hall","Central Canteen"};
                                for (int hi = 0; hi < halls.length; hi++) {
                                    String sel = (selectedHallId != null && selectedHallId.equals(halls[hi])) ? "selected" : "";
                            %>
                            <option value="<%= halls[hi] %>" <%= sel %>><%= hallNames[hi] %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-md-3 col-sm-12">
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="fas fa-search me-2"></i> View
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <% List<Menu> menus = (List<Menu>) request.getAttribute("menus");
           Map<String, String> catererNames = (Map<String, String>) request.getAttribute("catererNames");
           if (menus != null && !menus.isEmpty()) { %>
        <div class="row g-4">
            <% for (Menu menu : menus) { %>
            <div class="col-md-6">
                <div class="card h-100">
                    <div class="card-header bg-white pb-0 pt-3">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <div>
                                <h5 class="card-title fw-bold text-primary mb-0">
                                    <%= menu.getMealType() %>
                                </h5>
                                <small class="text-muted">Hall: <%= menu.getHallId() %></small><br>
                                <small class="text-muted">Date: <%= menu.getDate() %></small><br>
                                <small class="text-muted">Caterer: <%= catererNames != null ? (catererNames.getOrDefault(menu.getCreatedBy(), menu.getCreatedBy())) : menu.getCreatedBy() %></small>
                            </div>
                        </div>
                    </div>
                    <div class="card-body">
                        <ul class="list-group list-group-flush">
                            <% if (menu.getItems() != null && !menu.getItems().isEmpty()) {
                                for (Menu.MenuItem item : menu.getItems()) { %>
                            <li class="list-group-item d-flex justify-content-between align-items-center border-0 px-0 py-2">
                                <div style="flex:1;">
                                    <span class="fw-medium"><%= item.getName() %></span>
                                    <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
                                    <small class="text-muted d-block"><%= item.getDescription() %></small>
                                    <% } %>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <span class="fw-semibold text-success">₹<%= String.format("%.2f", item.getPrice()) %></span>
                                    <form action="${pageContext.request.contextPath}/student/book-meal" method="post" style="display:inline;margin:0;">
                                        <input type="hidden" name="bookingMode" value="single">
                                        <input type="hidden" name="hallId" value="<%= menu.getHallId() %>">
                                        <input type="hidden" name="date" value="<%= menu.getDate() %>">
                                        <input type="hidden" name="mealType" value="<%= menu.getMealType() %>">
                                        <input type="hidden" name="menuId" value="<%= menu.getMenuId() %>">
                                        <input type="hidden" name="selectedItemName" value="<%= item.getName() %>">
                                        <input type="hidden" name="selectedItemPrice" value="<%= String.format("%.2f", item.getPrice()) %>">
                                        <button type="submit" class="btn btn-outline-success btn-sm" style="white-space:nowrap;font-size:0.72rem;padding:3px 8px;"
                                                title="Book only this dish">
                                            <i class="fas fa-plus"></i> Book Item
                                        </button>
                                    </form>
                                </div>
                            </li>
                            <% } } else { %>
                            <li class="list-group-item border-0 text-muted">No items described.</li>
                            <% } %>
                        </ul>
                    </div>
                    <div class="card-footer bg-white border-0 pt-0 pb-3">
                        <a href="${pageContext.request.contextPath}/student/book-meal?menuId=<%= menu.getMenuId() %>"
                            class="btn btn-outline-primary btn-sm w-100">
                            <i class="fas fa-plus me-1"></i> Book Full Meal
                        </a>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="text-center py-5">
            <i class="fas fa-search fa-3x text-muted mb-3 opacity-50"></i>
            <p class="text-muted lead">No menus found for this date.</p>
            <a href="${pageContext.request.contextPath}/student/view-menu"
                class="btn btn-sm btn-outline-secondary">View Today's Menu</a>
        </div>
        <% } %>
    </div>
</div>

<script>
// Block past dates on date input
(function() {
    var dateInput = document.getElementById('date');
    if (dateInput) {
        var today = new Date().toISOString().split('T')[0];
        dateInput.setAttribute('min', today);
    }
})();
</script>

<%@ include file="../includes/footer.jsp" %>