<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Booking" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Bookings - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String cUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (cUserName == null) cUserName = "Caterer";
    String hallId = (String) request.getAttribute("hallId");
    if (hallId == null) hallId = "hansa-mehta";
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    String filterDate = (String) request.getAttribute("filterDate");
    String msgParam = request.getParameter("message");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/caterer/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/manage-menu" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-edit"></i> Manage Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/view-bookings" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-clipboard-list"></i> Bookings</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/update-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-truck"></i> Update Delivery</a></li>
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
            <h1><i class="fas fa-clipboard-list" style="color:#16a34a;"></i> Bookings</h1>
            <p>View and manage all meal bookings for <strong><%= hallId %></strong>.</p>
        </div>

        <% if ("status_updated".equals(msgParam)) { %>
        <div style="background:#dcfce7;color:#16a34a;border:1px solid #86efac;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle"></i> Booking status updated successfully.
        </div>
        <% } %>

        <!-- Filter Bar -->
        <div class="card" style="margin-bottom:20px;">
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/caterer/view-bookings" method="get" style="display:flex;gap:12px;align-items:flex-end;flex-wrap:wrap;">
                    <div>
                        <label class="form-label">Date</label>
                        <input type="date" class="form-control" name="date" value="<%= filterDate != null ? filterDate : "" %>">
                    </div>
                    <div>
                        <label class="form-label">Status</label>
                        <select class="form-select" name="status">
                            <option value="ALL">All Statuses</option>
                            <option value="PENDING">Pending</option>
                            <option value="CONFIRMED">Confirmed</option>
                            <option value="PREPARING">Preparing</option>
                            <option value="READY">Ready</option>
                            <option value="DELIVERED">Delivered</option>
                            <option value="CANCELLED">Cancelled</option>
                        </select>
                    </div>
                    <div>
                        <button type="submit" class="btn btn-primary"><i class="fas fa-search"></i> Filter</button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Bookings Table -->
        <div class="card">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-list" style="color:#16a34a;"></i> Bookings for <%= filterDate != null ? filterDate : "Today" %></span>
                <span style="font-size:0.85rem;color:#64748b;"><%= bookings != null ? bookings.size() : 0 %> total</span>
            </div>
            <div class="card-body" style="padding:0;">
                <% if (bookings != null && !bookings.isEmpty()) { %>
                <div style="overflow-x:auto;">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Booking ID</th>
                                <th>Meal</th>
                                <th>Type</th>
                                <th>Qty</th>
                                <th>Instructions</th>
                                <th>Status</th>
                                <th>Update</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Booking b : bookings) { %>
                            <tr>
                                <td style="font-weight:600;color:#64748b;font-size:0.8rem;">#<%= b.getBookingId().length() > 10 ? b.getBookingId().substring(0,10) : b.getBookingId() %></td>
                                <td><span class="badge meal-<%= b.getMealType() != null ? b.getMealType().toLowerCase() : "default" %>"><%= b.getMealType() %></span></td>
                                <td style="font-size:0.8rem;color:#64748b;"><%= "FACULTY_REFRESHMENT".equals(b.getBookingType()) ? "🎓 Faculty" : "🎒 Student" %></td>
                                <td><%= b.getQuantity() %></td>
                                <td style="max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-size:0.8rem;color:#64748b;" title="<%= b.getSpecialInstructions() != null ? b.getSpecialInstructions() : "" %>">
                                    <%= b.getSpecialInstructions() != null && !b.getSpecialInstructions().isEmpty() ? b.getSpecialInstructions() : "–" %>
                                </td>
                                <td><span class="badge status-<%= b.getStatus() != null ? b.getStatus().toLowerCase().replace("_","-") : "pending" %>"><%= b.getStatus() %></span></td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/caterer/view-bookings" method="post" style="display:inline-flex;gap:4px;align-items:center;">
                                        <input type="hidden" name="bookingId" value="<%= b.getBookingId() %>">
                                        <select name="status" class="form-select" style="font-size:0.75rem;padding:4px 8px;height:32px;min-width:120px;">
                                            <option value="CONFIRMED">Confirmed</option>
                                            <option value="PREPARING">Preparing</option>
                                            <option value="READY">Ready</option>
                                            <option value="DELIVERED">Delivered</option>
                                            <option value="CANCELLED">Cancelled</option>
                                        </select>
                                        <button type="submit" class="btn btn-outline btn-sm" title="Update Status"><i class="fas fa-check"></i></button>
                                    </form>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-inbox"></i></div>
                    <h3>No Bookings Found</h3>
                    <p>No bookings for the selected date/status filter.</p>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</div>

<footer class="smart-footer"><p>&copy; 2026 MSU Smart Mess Portal</p></footer>
<script>
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>
