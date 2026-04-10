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
    <title>Track Guest Delivery - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <style>
        #deliveryMap { height: 320px; border-radius: 12px; margin-top: 12px; }
    </style>
</head>
<body>
<%
    String fUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (fUserName == null) fUserName = "Faculty Member";
    List<Object[]> bookingWithDelivery = (List<Object[]>) request.getAttribute("bookingWithDelivery");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/faculty/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/view-menu" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-book-open"></i> View Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/invoices" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-file-invoice"></i> Invoices</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/track-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-route"></i> Track Delivery</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <span class="badge" style="background:#f3e8ff;color:#7c3aed;font-size:0.75rem;padding:6px 12px;">FACULTY</span>
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar" style="background:#7c3aed;"><%= fUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem;font-weight:600;"><%= fUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-route" style="color:#0ea5e9;"></i> Guest Order Tracking</h1>
            <p>Live delivery status and location for your guest refreshment orders. Only faculty and caterers can view location details.</p>
        </div>

        <% if (bookingWithDelivery != null && !bookingWithDelivery.isEmpty()) { %>
        <div style="display:flex;flex-direction:column;gap:20px;">
            <% for (Object[] pair : bookingWithDelivery) {
                Booking b = (Booking) pair[0];
                Delivery d = (Delivery) pair[1];
                String delivStatus = d != null ? d.getStatus() : "PENDING";
                String lat = (d != null && d.getCurrentLocationLat() != null) ? d.getCurrentLocationLat() : "22.3072";
                String lng = (d != null && d.getCurrentLocationLng() != null) ? d.getCurrentLocationLng() : "73.1812";
                String delivNote = (d != null && d.getNotes() != null) ? d.getNotes() : "No additional updates.";
            %>
            <div class="card">
                <div class="card-header">
                    <span class="card-title">
                        <i class="fas fa-mug-hot" style="color:#22c55e;margin-right:6px;"></i>
                        <%= b.getMealType() %> — <%= b.getHallId() %> &nbsp;
                        <span class="badge status-<%= delivStatus.toLowerCase() %>"><%= delivStatus %></span>
                    </span>
                    <span style="font-size:0.8rem;color:#94a3b8;"><%= b.getDate() %> · <%= b.getGuestCount() != null ? b.getGuestCount() : b.getQuantity() %> guests</span>
                </div>
                <div class="card-body">
                    <% if (b.getSpecialInstructions() != null && !b.getSpecialInstructions().isEmpty()) { %>
                    <div style="background:#f8fafc;border-radius:8px;padding:10px 14px;margin-bottom:16px;font-size:0.875rem;color:#64748b;">
                        <i class="fas fa-sticky-note"></i> <%= b.getSpecialInstructions() %>
                    </div>
                    <% } %>

                    <!-- Progress Steps -->
                    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:16px;">
                        <% String[] steps = {"PENDING","PREPARING","READY","OUT_FOR_DELIVERY","DELIVERED"};
                           String[] stepLabels = {"Ordered","Preparing","Ready","On the Way","Delivered"};
                           String[] stepIcons = {"fas fa-clock","fas fa-fire","fas fa-box","fas fa-truck","fas fa-check-circle"};
                           int curIdx = 0;
                           for (int si = 0; si < steps.length; si++) {
                               if (steps[si].equals(delivStatus)) curIdx = si;
                           }
                           for (int si = 0; si < steps.length; si++) {
                               boolean done = si <= curIdx;
                        %>
                        <div style="display:flex;flex-direction:column;align-items:center;gap:4px;flex:1;">
                            <div style="width:36px;height:36px;border-radius:50%;display:flex;align-items:center;justify-content:center;background:<%= done ? "#7c3aed" : "#e2e8f0" %>;color:<%= done ? "#fff" : "#94a3b8" %>;">
                                <i class="<%= stepIcons[si] %>"></i>
                            </div>
                            <span style="font-size:0.7rem;color:<%= done ? "#7c3aed" : "#94a3b8" %>;font-weight:<%= done ? "600" : "400" %>;text-align:center;"><%= stepLabels[si] %></span>
                        </div>
                        <% if (si < steps.length - 1) { %><div style="height:2px;background:<%= si < curIdx ? "#7c3aed" : "#e2e8f0" %>;flex:1;position:relative;top:-12px;"></div><% } %>
                        <% } %>
                    </div>

                    <% if (d != null) { %>
                    <!-- Delivery Note -->
                    <div style="display:flex;gap:10px;align-items:flex-start;padding:12px 14px;background:#f0f9ff;border-radius:8px;margin-bottom:16px;">
                        <i class="fas fa-info-circle" style="color:#0369a1;margin-top:2px;"></i>
                        <div style="font-size:0.875rem;color:#0369a1;"><%= delivNote %></div>
                    </div>

                    <!-- Map (Location Tracking - Faculty Only Access) -->
                    <div style="background:#fef9c3;border:1px solid #fde68a;border-radius:8px;padding:10px 14px;margin-bottom:8px;font-size:0.8rem;color:#854d0e;">
                        <i class="fas fa-lock"></i> <strong>Location Tracking</strong> — Only visible to Faculty &amp; Caterers.
                        Coordinates: <%= lat %>, <%= lng %>
                    </div>
                    <div id="map-<%= b.getBookingId().replaceAll("[^a-zA-Z0-9]","") %>" style="height:280px;border-radius:12px;border:1px solid #e2e8f0;"></div>
                    <script>
                        document.addEventListener('DOMContentLoaded', function() {
                            try {
                                var map = L.map('map-<%= b.getBookingId().replaceAll("[^a-zA-Z0-9]","") %>').setView([<%= lat %>, <%= lng %>], 16);
                                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                                    attribution: '© OpenStreetMap contributors'
                                }).addTo(map);
                                var marker = L.marker([<%= lat %>, <%= lng %>]).addTo(map);
                                marker.bindPopup('<b><%= b.getHallId() %></b><br>Status: <%= delivStatus %>').openPopup();
                            } catch(e) { console.warn('Map error:', e); }
                        });
                    </script>
                    <% } %>
                </div>
            </div>
            <% } %>
        </div>
        <% } else { %>
        <div class="empty-state">
            <div class="empty-icon"><i class="fas fa-route" style="color:#7c3aed;"></i></div>
            <h3>No Guest Orders Yet</h3>
            <p>Book guest refreshments from your dashboard to track delivery here.</p>
            <a href="${pageContext.request.contextPath}/faculty/dashboard#guest-refreshment-section" class="btn btn-primary">
                <i class="fas fa-mug-hot"></i> Book Refreshments
            </a>
        </div>
        <% } %>
    </div>
</div>

<footer class="smart-footer"><p>&copy; 2026 MSU Smart Mess Portal</p></footer>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>
