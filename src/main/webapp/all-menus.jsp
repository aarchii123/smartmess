<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Menu" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>All Mess Menus - MSU Smart Mess Portal</title>
    <meta name="description" content="Browse all MSU mess hall menus for breakfast, lunch, snacks and dinner. Open to all without login.">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <style>
        .hall-badge { background: linear-gradient(135deg,#1a56db,#4f46e5); color:#fff; border-radius:20px; padding:4px 14px; font-size:0.75rem; font-weight:600; text-transform:capitalize; }
        .meal-type-filter { display:flex; gap:8px; flex-wrap:wrap; margin-bottom:20px; }
        .meal-filter-btn { padding:8px 20px; border-radius:20px; border:1px solid #e2e8f0; background:#fff; color:#64748b; font-weight:500; cursor:pointer; font-size:0.875rem; transition:all 0.2s; }
        .meal-filter-btn.active, .meal-filter-btn:hover { background:#1a56db; color:#fff; border-color:#1a56db; }
        .hall-section-title { font-size:1.4rem; font-weight:700; color:#1e293b; margin-bottom:16px; padding-bottom:10px; border-bottom:2px solid #e2e8f0; }
        .item-veg::before { content:"🟢 "; }
        .item-nonveg::before { content:"🔴 "; }
        .public-header { background: linear-gradient(135deg,#1a56db 0%, #4f46e5 50%, #7c3aed 100%); color: white; padding: 60px 24px; text-align: center; }
        .public-header h1 { font-size: 2.5rem; font-weight: 800; margin-bottom: 12px; }
        .public-header p { font-size: 1.1rem; opacity: 0.85; max-width: 600px; margin: 0 auto 24px; }
    </style>
</head>
<body style="background:#f8fafc;">
<%
    List<Menu> menus = (List<Menu>) request.getAttribute("menus");
    String selectedDate = (String) request.getAttribute("selectedDate");
    String selectedHallId = (String) request.getAttribute("selectedHallId");
    String[] halls = {"hansa-mehta","kasturba-gandhi","pandita-gargi","sarojini-devi","central-canteen"};
    String[] hallLabels = {"Hansa Mehta Hall","Kasturba Gandhi Hall","Pandita Gargi Hall","Sarojini Devi Hall","Central Canteen"};
%>

<!-- Public Top Bar -->
<div style="background:#1e293b;color:#fff;padding:10px 24px;display:flex;justify-content:space-between;align-items:center;">
    <a href="${pageContext.request.contextPath}/" style="color:#fff;font-weight:700;text-decoration:none;">
        <i class="fas fa-utensils"></i> MSU Smart Mess
    </a>
    <div style="display:flex;gap:12px;font-size:0.875rem;">
        <a href="${pageContext.request.contextPath}/student-login.jsp" style="color:#93c5fd;text-decoration:none;"><i class="fas fa-user-graduate"></i> Student Login</a>
        <a href="${pageContext.request.contextPath}/login.jsp" style="color:#86efac;text-decoration:none;"><i class="fas fa-users"></i> Staff Login</a>
    </div>
</div>

<!-- Hero Header -->
<div class="public-header">
    <h1><i class="fas fa-utensils"></i> MSU Mess Menus</h1>
    <p>Browse all mess hall menus openly — no login required. Select a date and hall to find what's cooking today.</p>
    <a href="${pageContext.request.contextPath}/student-login.jsp" style="background:rgba(255,255,255,0.2);color:#fff;border:2px solid rgba(255,255,255,0.5);border-radius:10px;padding:10px 24px;text-decoration:none;font-weight:600;">
        <i class="fas fa-sign-in-alt"></i> Login to Book a Meal →
    </a>
</div>

<div style="max-width:1200px;margin:0 auto;padding:32px 24px;">

    <!-- Filter Bar -->
    <div class="card" style="margin-bottom:24px;">
        <div class="card-body">
            <form action="${pageContext.request.contextPath}/all-menus" method="get" style="display:flex;gap:12px;flex-wrap:wrap;align-items:flex-end;">
                <div>
                    <label class="form-label">Select Date</label>
                    <input type="date" class="form-control" name="date" value="<%= selectedDate != null ? selectedDate : "" %>">
                </div>
                <div>
                    <label class="form-label">Select Hall</label>
                    <select class="form-select" name="hallId">
                        <option value="ALL" <%= (selectedHallId == null || "ALL".equalsIgnoreCase(selectedHallId)) ? "selected" : "" %>>All Halls</option>
                        <% for (int i = 0; i < halls.length; i++) { %>
                        <option value="<%= halls[i] %>" <%= halls[i].equals(selectedHallId) ? "selected" : "" %>><%= hallLabels[i] %></option>
                        <% } %>
                    </select>
                </div>
                <button type="submit" class="btn btn-primary"><i class="fas fa-search"></i> View Menus</button>
                <a href="${pageContext.request.contextPath}/all-menus" class="btn btn-outline">Today's Menus</a>
            </form>
        </div>
    </div>

    <!-- Meal Type Quick Filters (JS-based) -->
    <div class="meal-type-filter">
        <button class="meal-filter-btn active" onclick="filterMeals('ALL')"><i class="fas fa-utensils"></i> All Meals</button>
        <button class="meal-filter-btn" onclick="filterMeals('BREAKFAST')">🌅 Breakfast</button>
        <button class="meal-filter-btn" onclick="filterMeals('LUNCH')">☀️ Lunch</button>
        <button class="meal-filter-btn" onclick="filterMeals('SNACKS')">🍪 Snacks</button>
        <button class="meal-filter-btn" onclick="filterMeals('DINNER')">🌙 Dinner</button>
    </div>

    <!-- Menus Display -->
    <% if (menus != null && !menus.isEmpty()) {
        // Group by hallId
        java.util.Map<String, List<Menu>> byHall = new java.util.LinkedHashMap<>();
        for (Menu m : menus) {
            byHall.computeIfAbsent(m.getHallId(), k -> new java.util.ArrayList<>()).add(m);
        }
        for (java.util.Map.Entry<String, List<Menu>> entry : byHall.entrySet()) {
            String h = entry.getKey();
            List<Menu> hallMenus = entry.getValue();
            // Find label
            String hLabel = h;
            for (int i = 0; i < halls.length; i++) { if (halls[i].equals(h)) hLabel = hallLabels[i]; }
    %>
    <div class="hall-section" style="margin-bottom:36px;">
        <div class="hall-section-title">
            <i class="fas fa-building" style="color:#1a56db;margin-right:8px;"></i>
            <%= hLabel %>
        </div>
        <div class="row g-3">
            <% for (Menu m : hallMenus) { %>
            <div class="col-md-6 col-lg-4 menu-card-item" data-meal="<%= m.getMealType() %>">
                <div class="card h-100" style="border-top:3px solid <%= "BREAKFAST".equals(m.getMealType()) ? "#f59e0b" : "LUNCH".equals(m.getMealType()) ? "#1a56db" : "DINNER".equals(m.getMealType()) ? "#7c3aed" : "#16a34a" %>;">
                    <div class="card-header" style="background:transparent;padding:16px 16px 8px;">
                        <div style="display:flex;justify-content:space-between;align-items:center;">
                            <span style="font-weight:700;font-size:1rem;color:#1e293b;">
                                <%= "BREAKFAST".equals(m.getMealType()) ? "🌅" : "LUNCH".equals(m.getMealType()) ? "☀️" : "SNACKS".equals(m.getMealType()) ? "🍪" : "🌙" %>
                                <%= m.getMealType() %>
                            </span>
                            <span style="background:#dcfce7;color:#16a34a;border-radius:20px;padding:4px 12px;font-weight:700;font-size:0.9rem;">
                                ₹<%= String.format("%.2f", m.getPrice()) %>
                            </span>
                        </div>
                    </div>
                    <div class="card-body" style="padding:12px 16px 16px;">
                        <% if (m.getItems() != null && !m.getItems().isEmpty()) {
                            for (Menu.MenuItem item : m.getItems()) { %>
                        <div style="display:flex;justify-content:space-between;align-items:center;padding:7px 0;border-bottom:1px solid #f1f5f9;">
                            <div>
                                <span class="<%= item.isVeg() ? "item-veg" : "item-nonveg" %>" style="font-weight:500;font-size:0.875rem;"><%= item.getName() %></span>
                                <% if (item.getDescription() != null && !item.getDescription().isEmpty()) { %>
                                <div style="font-size:0.75rem;color:#94a3b8;"><%= item.getDescription() %></div>
                                <% } %>
                            </div>
                            <% if (item.getPrice() > 0) { %>
                            <span style="font-size:0.8rem;color:#64748b;white-space:nowrap;">₹<%= String.format("%.0f", item.getPrice()) %></span>
                            <% } %>
                        </div>
                        <% } } else { %>
                        <div style="text-align:center;color:#94a3b8;padding:20px;font-size:0.85rem;"><i class="fas fa-utensils"></i> Menu details coming soon</div>
                        <% } %>

                        <a href="${pageContext.request.contextPath}/student-login.jsp" style="display:flex;align-items:center;justify-content:center;gap:8px;margin-top:16px;padding:10px;background:#eff6ff;color:#1a56db;border-radius:8px;text-decoration:none;font-weight:600;font-size:0.875rem;" onmouseover="this.style.background='#dbeafe'" onmouseout="this.style.background='#eff6ff'">
                            <i class="fas fa-sign-in-alt"></i> Login to Book This Meal
                        </a>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    </div>
    <% } } else { %>
    <div style="text-align:center;padding:80px 20px;">
        <i class="fas fa-search fa-4x" style="color:#d1d5db;margin-bottom:20px;display:block;"></i>
        <h2 style="color:#4b5563;margin-bottom:12px;">No Menus Found</h2>
        <p style="color:#9ca3af;margin-bottom:24px;">The caterers haven't added menus for this date yet. Check back soon or try a different date.</p>
        <a href="${pageContext.request.contextPath}/all-menus" class="btn btn-primary"><i class="fas fa-calendar-day"></i> View Today's Menus</a>
    </div>
    <% } %>

    <!-- CTA Banner -->
    <div style="background:linear-gradient(135deg,#1a56db,#7c3aed);border-radius:16px;padding:40px;text-align:center;color:#fff;margin-top:20px;">
        <h2 style="font-size:1.8rem;font-weight:800;margin-bottom:8px;">Ready to Book Your Meal?</h2>
        <p style="opacity:0.85;margin-bottom:24px;">Students and faculty can book meals, track delivery, and generate invoices.</p>
        <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap;">
            <a href="${pageContext.request.contextPath}/student-login.jsp" style="background:#fff;color:#1a56db;border-radius:10px;padding:12px 28px;text-decoration:none;font-weight:700;">
                <i class="fas fa-user-graduate"></i> Student Login
            </a>
            <a href="${pageContext.request.contextPath}/login.jsp" style="background:rgba(255,255,255,0.2);color:#fff;border:2px solid rgba(255,255,255,0.5);border-radius:10px;padding:12px 28px;text-decoration:none;font-weight:700;">
                <i class="fas fa-users"></i> Faculty / Caterer Login
            </a>
        </div>
    </div>
</div>

<footer style="background:#1e293b;color:#94a3b8;text-align:center;padding:24px;margin-top:40px;font-size:0.875rem;">
    <p>&copy; 2026 MSU Smart Mess Portal — Maharaja Sayajirao University, Baroda</p>
</footer>

<script>
    function filterMeals(type) {
        document.querySelectorAll('.meal-filter-btn').forEach(b => b.classList.remove('active'));
        event.target.classList.add('active');
        document.querySelectorAll('.menu-card-item').forEach(card => {
            if (type === 'ALL' || card.dataset.meal === type) {
                card.style.display = '';
            } else {
                card.style.display = 'none';
            }
        });
    }

    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>
