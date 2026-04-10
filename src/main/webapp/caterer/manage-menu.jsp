<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.msu.smartmess.util.DateUtils" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Menu" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Menu - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <style>
        .meal-box {
            border: 2px solid #e2e8f0;
            border-radius: 16px;
            overflow: hidden;
            transition: all 0.3s ease;
            background: #fff;
        }
        .meal-box:hover {
            box-shadow: 0 8px 30px rgba(0,0,0,0.08);
            transform: translateY(-2px);
        }
        .meal-box-header {
            padding: 20px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            cursor: pointer;
        }
        .meal-box-header .meal-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3rem;
            color: #fff;
            flex-shrink: 0;
        }
        .meal-box.breakfast { border-color: #fde68a; }
        .meal-box.breakfast .meal-icon { background: linear-gradient(135deg, #f59e0b, #d97706); }
        .meal-box.lunch { border-color: #bbf7d0; }
        .meal-box.lunch .meal-icon { background: linear-gradient(135deg, #22c55e, #16a34a); }
        .meal-box.snacks { border-color: #c4b5fd; }
        .meal-box.snacks .meal-icon { background: linear-gradient(135deg, #8b5cf6, #7c3aed); }
        .meal-box.dinner { border-color: #93c5fd; }
        .meal-box.dinner .meal-icon { background: linear-gradient(135deg, #3b82f6, #1d4ed8); }

        .meal-box-body {
            padding: 0 24px 24px;
            display: none;
        }
        .meal-box-body.active {
            display: block;
            animation: slideDown 0.3s ease;
        }
        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .item-row {
            display: flex;
            gap: 10px;
            align-items: flex-end;
            margin-bottom: 12px;
            padding: 12px;
            background: #f8fafc;
            border-radius: 10px;
            border: 1px solid #e2e8f0;
        }
        .item-row .form-group { flex: 1; margin-bottom: 0; }
        .item-row .form-group label { font-size: 0.75rem; color: #64748b; margin-bottom: 4px; display: block; }
        .item-row .form-group input { font-size: 0.85rem; padding: 8px 12px; border: 1.5px solid #e2e8f0; border-radius: 8px; width: 100%; }
        .item-row .form-group input:focus { border-color: #1a56db; outline: none; }
        .btn-remove-item {
            background: #fee2e2;
            color: #dc2626;
            border: none;
            border-radius: 8px;
            padding: 8px 12px;
            cursor: pointer;
            font-size: 0.85rem;
            flex-shrink: 0;
            transition: all 0.2s;
        }
        .btn-remove-item:hover { background: #fecaca; }
        .existing-items-list {
            margin-top: 16px;
            border-top: 1px solid #e2e8f0;
            padding-top: 16px;
        }
        .existing-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 14px;
            background: #f0fdf4;
            border-radius: 8px;
            margin-bottom: 8px;
            font-size: 0.875rem;
        }
        .existing-item .item-name { font-weight: 600; color: #1e293b; }
        .existing-item .item-price { font-weight: 700; color: #16a34a; }
        .existing-item .item-desc { font-size: 0.78rem; color: #64748b; }
        .meal-count-badge {
            background: #e8f0fe;
            color: #1a56db;
            font-size: 0.75rem;
            padding: 4px 10px;
            border-radius: 20px;
            font-weight: 600;
        }
        .add-item-btn-row {
            display: flex;
            gap: 10px;
            margin-top: 12px;
        }
    </style>
</head>
<body>
<%
    String cUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (cUserName == null) cUserName = "Caterer";

    String selectedDateAttr = (String) request.getAttribute("selectedDate");
    String dateFieldValue;
    if (selectedDateAttr != null && !selectedDateAttr.isEmpty()) {
        dateFieldValue = selectedDateAttr;
    } else {
        dateFieldValue = DateUtils.getCurrentDate();
    }

    // Get existing menus for all 4 meal types
    java.util.List<Menu> existingMenus = (java.util.List<Menu>) request.getAttribute("existingMenus");
    if (existingMenus == null) existingMenus = new java.util.ArrayList<>();

    // Organize by meal type
    java.util.Map<String, Menu> menuByType = new java.util.LinkedHashMap<>();
    for (Menu m : existingMenus) {
        if (m.getMealType() != null) {
            menuByType.put(m.getMealType(), m);
        }
    }
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/caterer/dashboard"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/manage-menu"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-edit"></i> Manage Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/view-bookings"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-clipboard-list"></i> Bookings</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <span class="badge" style="background:#dcfce7;color:#16a34a;font-size:0.75rem;padding:6px 12px;">CATERER</span>
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar" style="background:#16a34a;"><%= cUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem; font-weight:600;"><%= cUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-edit" style="color:#1a56db;"></i> Manage Menu</h1>
            <p>Create or update daily menus. Select a date and add items for each meal type.</p>
        </div>

        <%
            String successMessage = request.getParameter("message");
            String errorMessage = request.getParameter("error") != null ? request.getParameter("error") : (String) request.getAttribute("error");
        %>
        <% if (successMessage != null) { %>
        <div style="background:#dcfce7;border:1px solid #86efac;border-radius:12px;padding:14px 18px;margin-bottom:20px;color:#15803d;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle"></i> Menu saved successfully!
        </div>
        <% } %>

        <% if (errorMessage != null) { %>
        <div style="background:#fee2e2;border:1px solid #fca5a5;border-radius:12px;padding:14px 18px;margin-bottom:20px;color:#dc2626;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-exclamation-circle"></i> <%= errorMessage %>
        </div>
        <% } %>

        <!-- Date Selector -->
        <div class="card" style="margin-bottom:24px;">
            <div class="card-body" style="padding:16px 20px;">
                <form action="${pageContext.request.contextPath}/caterer/manage-menu" method="get" style="display:flex;align-items:center;gap:16px;">
                    <label for="date" style="font-weight:600;font-size:0.9rem;white-space:nowrap;"><i class="fas fa-calendar-alt" style="color:#1a56db;margin-right:6px;"></i>Select Date:</label>
                    <input type="date" class="form-control" id="date" name="date" value="<%= dateFieldValue %>" style="max-width:200px;">
                    <button type="submit" class="btn btn-primary btn-sm"><i class="fas fa-search"></i> Load Menus</button>
                </form>
            </div>
        </div>

        <!-- 4 MEAL TYPE BOXES -->
        <div style="display:grid;grid-template-columns:repeat(2, 1fr);gap:20px;">

            <%
                String[] mealTypes = {"BREAKFAST", "LUNCH", "SNACKS", "DINNER"};
                String[] mealLabels = {"Breakfast", "Lunch", "Snacks", "Dinner"};
                String[] mealIcons = {"fa-sun", "fa-utensils", "fa-cookie-bite", "fa-moon"};
                String[] mealClasses = {"breakfast", "lunch", "snacks", "dinner"};
                String[] mealTimings = {"7:00 - 9:00 AM", "12:00 - 2:00 PM", "4:30 - 6:00 PM", "7:30 - 9:30 PM"};

                for (int idx = 0; idx < mealTypes.length; idx++) {
                    String mt = mealTypes[idx];
                    String label = mealLabels[idx];
                    String icon = mealIcons[idx];
                    String cls = mealClasses[idx];
                    String timing = mealTimings[idx];
                    Menu existingMenu = menuByType.get(mt);
                    int itemCount = (existingMenu != null && existingMenu.getItems() != null) ? existingMenu.getItems().size() : 0;
            %>
            <div class="meal-box <%= cls %>">
                <div class="meal-box-header" onclick="toggleMealBox('<%= mt %>')">
                    <div style="display:flex;align-items:center;gap:14px;">
                        <div class="meal-icon"><i class="fas <%= icon %>"></i></div>
                        <div>
                            <h3 style="margin:0;font-size:1.1rem;font-weight:700;color:#1e293b;"><%= label %></h3>
                            <span style="font-size:0.78rem;color:#64748b;"><%= timing %></span>
                        </div>
                    </div>
                    <div style="display:flex;align-items:center;gap:10px;">
                        <% if (itemCount > 0) { %>
                        <span class="meal-count-badge"><%= itemCount %> item<%= itemCount > 1 ? "s" : "" %></span>
                        <% } %>
                        <i class="fas fa-chevron-down" id="chevron-<%= mt %>" style="color:#94a3b8;transition:transform 0.3s;"></i>
                    </div>
                </div>

                <div class="meal-box-body" id="body-<%= mt %>">
                    <!-- Existing items -->
                    <% if (existingMenu != null && existingMenu.getItems() != null && !existingMenu.getItems().isEmpty()) { %>
                    <div class="existing-items-list" style="margin-top:0;border-top:none;padding-top:0;margin-bottom:16px;">
                        <p style="font-size:0.8rem;color:#64748b;font-weight:600;margin-bottom:8px;"><i class="fas fa-check-circle" style="color:#22c55e;"></i> Current Items:</p>
                        <% for (Menu.MenuItem item : existingMenu.getItems()) { %>
                        <div class="existing-item">
                            <div>
                                <span class="item-name"><%= item.getName() %></span>
                                <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
                                <span class="item-desc"> — <%= item.getDescription() %></span>
                                <% } %>
                            </div>
                            <span class="item-price">₹<%= String.format("%.2f", item.getPrice()) %></span>
                        </div>
                        <% } %>
                    </div>
                    <% } %>

                    <!-- Add new items form -->
                    <form action="${pageContext.request.contextPath}/caterer/manage-menu" method="post" onsubmit="return validateMenuForm(this)">
                        <input type="hidden" name="date" value="<%= dateFieldValue %>">
                        <input type="hidden" name="mealType" value="<%= mt %>">
                        <% if (existingMenu != null && existingMenu.getMenuId() != null) { %>
                        <input type="hidden" name="menuId" value="<%= existingMenu.getMenuId() %>">
                        <% } %>

                        <div id="items-container-<%= mt %>">
                            <div class="item-row">
                                <div class="form-group" style="flex:2;">
                                    <label>Item Name *</label>
                                    <input type="text" name="itemName" required placeholder="e.g. Paneer Butter Masala">
                                </div>
                                <div class="form-group" style="flex:2;">
                                    <label>Description</label>
                                    <input type="text" name="itemDescription" placeholder="Optional description">
                                </div>
                                <div class="form-group" style="flex:1;">
                                    <label>Price (₹) *</label>
                                    <input type="number" name="itemPrice" min="0" step="0.01" required placeholder="50">
                                </div>
                                <button type="button" class="btn-remove-item" onclick="removeItemRow(this)" disabled>
                                    <i class="fas fa-times"></i>
                                </button>
                            </div>
                        </div>

                        <div class="add-item-btn-row">
                            <button type="button" class="btn btn-outline btn-sm" onclick="addItemRow('<%= mt %>')">
                                <i class="fas fa-plus"></i> Add Another Item
                            </button>
                            <button type="submit" class="btn btn-primary btn-sm" style="margin-left:auto;">
                                <i class="fas fa-save"></i> Save <%= label %> Menu
                            </button>
                        </div>
                    </form>
                </div>
            </div>
            <% } %>
        </div>

    </div>
</div>

<footer class="smart-footer">
    <p>&copy; 2026 MSU Smart Mess Portal</p>
</footer>

<script>
    function toggleMealBox(mealType) {
        var body = document.getElementById('body-' + mealType);
        var chevron = document.getElementById('chevron-' + mealType);
        if (body.classList.contains('active')) {
            body.classList.remove('active');
            chevron.style.transform = 'rotate(0deg)';
        } else {
            body.classList.add('active');
            chevron.style.transform = 'rotate(180deg)';
        }
    }

    function addItemRow(mealType) {
        var container = document.getElementById('items-container-' + mealType);
        var firstRow = container.querySelector('.item-row');
        var newRow = firstRow.cloneNode(true);
        newRow.querySelectorAll('input').forEach(function(input) { input.value = ''; });
        var removeBtn = newRow.querySelector('.btn-remove-item');
        removeBtn.disabled = false;
        removeBtn.onclick = function() { removeItemRow(removeBtn); };
        container.appendChild(newRow);
    }

    function removeItemRow(btn) {
        var row = btn.closest('.item-row');
        var container = row.parentElement;
        if (container.querySelectorAll('.item-row').length > 1) {
            row.remove();
        }
    }

    function validateMenuForm(form) {
        // Find all item rows
        var itemNames = form.querySelectorAll('input[name="itemName"]');
        var itemPrices = form.querySelectorAll('input[name="itemPrice"]');
        
        var hasValidItem = false;
        for (var i = 0; i < itemNames.length; i++) {
            var name = itemNames[i].value.trim();
            var price = itemPrices[i] ? itemPrices[i].value.trim() : '';
            
            if (name.length > 0) {
                if (!price || isNaN(parseFloat(price)) || parseFloat(price) <= 0) {
                    alert('Please enter a valid price for: ' + name);
                    return false;
                }
                hasValidItem = true;
            }
        }
        
        if (!hasValidItem) {
            alert('Please add at least one item to the menu.');
            return false;
        }
        
        return true;
    }

    // Smooth page load
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() {
        document.body.style.opacity = '1';
        var dateEl = document.getElementById('date');
        if (dateEl) {
            var today = new Date().toISOString().split('T')[0];
            dateEl.setAttribute('min', today);
        }
    };
</script>
</body>
</html>