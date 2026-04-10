<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Booking" %>
<%@ page import="com.msu.smartmess.model.Delivery" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Track Orders - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String sUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (sUserName == null) sUserName = "Student";
    List<Object[]> bookingWithDelivery = (List<Object[]>) request.getAttribute("bookingWithDelivery");
    String msgParam = request.getParameter("message");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/student/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/student/view-menu" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-book-open"></i> Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/student/book-meal" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-plus-circle"></i> Book Meal</a></li>
        <li><a href="${pageContext.request.contextPath}/student/track-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-truck"></i> Track Orders</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar"><%= sUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem; font-weight:600;"><%= sUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-truck" style="color:#1a56db;"></i> Track My Orders</h1>
            <p>Live status of your meal bookings and deliveries.</p>
        </div>

        <% if ("booking_success".equals(msgParam)) { %>
        <div style="background:#dcfce7;color:#16a34a;border:1px solid #86efac;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle fa-lg"></i>
            <strong>Booking confirmed!</strong> Your meal has been booked. The caterer will start preparation soon.
        </div>
        <% } %>

        <!-- Status Legend -->
        <div class="card" style="margin-bottom:20px;">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-info-circle" style="color:#0369a1;"></i> Order Status Guide</span>
            </div>
            <div class="card-body">
                <div style="display:flex;flex-wrap:wrap;gap:12px;">
                    <span class="badge status-pending" style="padding:8px 14px;font-size:0.8rem;">⏳ PENDING – Booking received</span>
                    <span class="badge status-confirmed" style="padding:8px 14px;font-size:0.8rem;background:#eff6ff;color:#1d4ed8;">✅ CONFIRMED – Caterer confirmed</span>
                    <span class="badge status-preparing" style="padding:8px 14px;font-size:0.8rem;background:#fef9c3;color:#854d0e;">👨‍🍳 PREPARING – Being cooked</span>
                    <span class="badge status-ready" style="padding:8px 14px;font-size:0.8rem;background:#d1fae5;color:#065f46;">🍽️ READY – Ready for pickup</span>
                    <span class="badge status-paid" style="padding:8px 14px;font-size:0.8rem;background:#f5f3ff;color:#6d28d9;">🚚 OUT FOR DELIVERY</span>
                    <span style="background:#f0fdf4;color:#15803d;border-radius:20px;padding:8px 14px;font-size:0.8rem;font-weight:600;">✔️ DELIVERED</span>
                </div>
            </div>
        </div>

        <!-- Bookings List -->
        <% if (bookingWithDelivery != null && !bookingWithDelivery.isEmpty()) { %>
        <div style="display:flex;flex-direction:column;gap:16px;">
            <% for (Object[] pair : bookingWithDelivery) {
                Booking b = (Booking) pair[0];
                Delivery d = (Delivery) pair[1];
                String status = b.getStatus() != null ? b.getStatus() : "PENDING";
                String statusClass = "status-" + status.toLowerCase().replace("_", "-");
            %>
            <div class="card" style="border-left:4px solid <%= "DELIVERED".equals(status) ? "#22c55e" : "PREPARING".equals(status) ? "#d97706" : "CONFIRMED".equals(status) ? "#1a56db" : "#94a3b8" %>;">
                <div class="card-body">
                    <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:12px;">
                        <div>
                            <div style="font-size:0.8rem;color:#94a3b8;font-weight:600;margin-bottom:4px;">BOOKING #<%= b.getBookingId().length() > 12 ? b.getBookingId().substring(0,12) : b.getBookingId() %></div>
                            <div style="font-size:1.1rem;font-weight:700;color:#1e293b;margin-bottom:6px;">
                                <%= b.getMealType() != null ? b.getMealType() : "–" %>
                                <span style="font-size:0.85rem;color:#64748b;font-weight:400;margin-left:8px;"><i class="fas fa-map-marker-alt"></i> <%= b.getHallId() != null ? b.getHallId() : "–" %></span>
                            </div>
                            <div style="font-size:0.85rem;color:#64748b;"><i class="fas fa-calendar"></i> <%= b.getDate() != null ? b.getDate() : "–" %>
                                <% if (b.getSpecialInstructions() != null && !b.getSpecialInstructions().isEmpty()) { %>
                                &nbsp;·&nbsp; <i class="fas fa-sticky-note"></i> <%= b.getSpecialInstructions() %>
                                <% } %>
                            </div>
                        </div>
                        <span class="badge <%= statusClass %>" style="padding:8px 16px;font-size:0.85rem;"><%= status %></span>
                    </div>

                    <!-- Progress Steps -->
                    <div style="margin-top:16px;">
                        <div style="display:flex;align-items:center;justify-content:space-between;position:relative;">
                            <% String[] steps = {"PENDING","CONFIRMED","PREPARING","READY","DELIVERED"};
                               String[] stepIcons = {"fas fa-clock","fas fa-check","fas fa-fire","fas fa-box","fas fa-check-circle"};
                               String[] stepLabels = {"Pending","Confirmed","Preparing","Ready","Delivered"};
                               int currentIdx = 0;
                               for (int si = 0; si < steps.length; si++) {
                                   if (steps[si].equals(status)) currentIdx = si;
                               }
                               for (int si = 0; si < steps.length; si++) {
                                   boolean done = si <= currentIdx;
                            %>
                            <div style="display:flex;flex-direction:column;align-items:center;gap:4px;flex:1;position:relative;">
                                <div style="width:32px;height:32px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:0.75rem;background:<%= done ? "#1a56db" : "#e2e8f0" %>;color:<%= done ? "#fff" : "#94a3b8" %>;font-weight:700;z-index:1;">
                                    <i class="<%= stepIcons[si] %>"></i>
                                </div>
                                <span style="font-size:0.7rem;color:<%= done ? "#1a56db" : "#94a3b8" %>;font-weight:<%= done ? "600" : "400" %>;text-align:center;"><%= stepLabels[si] %></span>
                            </div>
                            <% if (si < steps.length - 1) { %>
                            <div style="height:2px;background:<%= si < currentIdx ? "#1a56db" : "#e2e8f0" %>;flex:1;position:relative;top:-12px;"></div>
                            <% } %>
                            <% } %>
                        </div>
                    </div>

                    <% if (d != null) { %>
                    <div style="margin-top:12px;padding:10px 14px;background:#f8fafc;border-radius:8px;font-size:0.85rem;color:#64748b;">
                        <i class="fas fa-truck" style="color:#1a56db;margin-right:6px;"></i>
                        <strong>Delivery status:</strong> <%= d.getStatus() %>
                        <% if (d.getNotes() != null && !d.getNotes().isEmpty()) { %>
                        &nbsp;·&nbsp; <%= d.getNotes() %>
                        <% } %>
                    </div>
                    <% } %>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="empty-state">
            <div class="empty-icon"><i class="fas fa-box-open"></i></div>
            <h3>No Orders Yet</h3>
            <p>Your meal bookings will appear here. Book a meal to get started.</p>
            <a href="${pageContext.request.contextPath}/student/view-menu" class="btn btn-primary"><i class="fas fa-book-open"></i> View Today's Menu</a>
        </div>
        <% } %>
    </div>
</div>

<footer class="smart-footer">
    <p>&copy; 2026 MSU Smart Mess Portal</p>
</footer>

<script>
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>