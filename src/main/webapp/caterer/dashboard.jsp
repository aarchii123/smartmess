<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ page import="java.util.List" %>
        <%@ page import="com.msu.smartmess.model.Booking" %>
            <%@ page import="com.msu.smartmess.model.Menu" %>
                <%@ page import="com.msu.smartmess.util.Constants" %>
                    <!DOCTYPE html>
                    <html lang="en">

                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <title>Caterer Dashboard - MSU Smart Mess</title>
                        <link
                            href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
                            rel="stylesheet">
                        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"
                            rel="stylesheet">
                        <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
                    </head>

                    <body>
                        <% String cUserName=(String) request.getAttribute("userName"); if (cUserName==null)
                            cUserName=(String) session.getAttribute(Constants.SESSION_USER_NAME); if (cUserName==null)
                            cUserName="Caterer" ; String hallId=(String) request.getAttribute("hallId"); if
                            (hallId==null) hallId="Not Assigned" ; Integer cTotalBookings=(Integer)
                            request.getAttribute("totalBookings"); if (cTotalBookings==null) cTotalBookings=0;
                            List<Menu> todayMenus = (List<Menu>) request.getAttribute("todayMenus");
                                List<Booking> todayBookings = (List<Booking>) request.getAttribute("todayBookings");
                                        %>

                                        <!-- Navbar -->
                                        <nav class="smart-navbar">
                                            <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
                                                <i class="fas fa-utensils"></i> MSU Smart Mess <span
                                                    class="brand-dot"></span>
                                            </a>
                                            <ul
                                                style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
                                                <li><a href="${pageContext.request.contextPath}/caterer/dashboard"
                                                        style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i
                                                            class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                                                <li><a href="${pageContext.request.contextPath}/caterer/manage-menu"
                                                        style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
                                                        onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
                                                        onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i
                                                            class="fas fa-edit"></i> Manage Menu</a></li>
                                                <li><a href="${pageContext.request.contextPath}/caterer/view-bookings"
                                                        style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
                                                        onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
                                                        onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i
                                                            class="fas fa-clipboard-list"></i> Bookings</a></li>
                                            </ul>
                                            <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
                                                <span class="badge"
                                                    style="background:#dcfce7;color:#16a34a;font-size:0.75rem;padding:6px 12px;">CATERER</span>
                                                <a href="#" class="nav-user-btn">
                                                    <div class="nav-avatar" style="background:#16a34a;">
                                                        <%= cUserName.substring(0,1).toUpperCase() %>
                                                    </div>
                                                    <span style="font-size:0.875rem; font-weight:600;">
                                                        <%= cUserName %>
                                                    </span>
                                                </a>
                                                <a href="${pageContext.request.contextPath}/logout"
                                                    class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i>
                                                    Logout</a>
                                            </div>
                                        </nav>

                                        <div style="padding-top:64px; min-height:100vh;">
                                            <div class="main-content">

                                                <div class="page-header">
                                                    <h1>Welcome, <%= cUserName %>! 🍽️</h1>
                                                    <p>Managing Hall: <strong>
                                                            <%= hallId %>
                                                        </strong> &mdash; Today's overview</p>
                                                </div>

                                                <!-- Stats -->
                                                <div class="row g-3" style="margin-bottom:24px;">
                                                    <div class="col-md-4">
                                                        <div class="stat-card">
                                                            <div class="stat-number">
                                                                <%= cTotalBookings %>
                                                            </div>
                                                            <p class="stat-label">Today's Bookings</p>
                                                            <i class="fas fa-clipboard-list stat-icon"></i>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="stat-card">
                                                            <div class="stat-number">
                                                                <%= todayMenus !=null ? todayMenus.size() : 0 %>
                                                            </div>
                                                            <p class="stat-label">Menus Added Today</p>
                                                            <i class="fas fa-book-open stat-icon"></i>
                                                        </div>
                                                    </div>
                                                    <div class="col-md-4">
                                                        <div class="stat-card">
                                                            <div class="stat-number">4</div>
                                                            <p class="stat-label">Meal Types Served</p>
                                                            <i class="fas fa-utensils stat-icon"></i>
                                                        </div>
                                                    </div>
                                                </div>

                                                <!-- Quick Actions -->
                                                <div class="card" style="margin-bottom:24px;">
                                                    <div class="card-header">
                                                        <span class="card-title"><i class="fas fa-bolt"
                                                                style="color:#d97706;"></i> Quick Actions</span>
                                                    </div>
                                                    <div class="card-body">
                                                        <div class="row g-3">
                                                            <div class="col-md-4">
                                                                <a href="${pageContext.request.contextPath}/caterer/manage-menu"
                                                                    class="btn btn-primary btn-full"
                                                                    style="padding:16px; font-size:0.9rem;">
                                                                    <i class="fas fa-plus"></i> Add New Menu
                                                                </a>
                                                            </div>
                                                            <div class="col-md-4">
                                                                <a href="${pageContext.request.contextPath}/caterer/view-bookings"
                                                                    class="btn btn-outline btn-full"
                                                                    style="padding:16px; font-size:0.9rem;">
                                                                    <i class="fas fa-list"></i> View All Bookings
                                                                </a>
                                                            </div>
                                                            <div class="col-md-4">
                                                                <a href="${pageContext.request.contextPath}/caterer/view-bookings"
                                                                    class="btn btn-primary btn-full"
                                                                    style="padding:16px; font-size:0.9rem;">
                                                                    <i class="fas fa-check-circle"></i> Update Delivery
                                                                    Status
                                                                </a>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>

                                                <!-- Today's Bookings -->
                                                <div class="card">
                                                    <div class="card-header">
                                                        <span class="card-title"><i class="fas fa-clipboard-check"
                                                                style="color:#1a56db;"></i> Today's Bookings</span>
                                                        <a href="${pageContext.request.contextPath}/caterer/view-bookings"
                                                            class="btn btn-outline btn-sm">View Full List</a>
                                                    </div>
                                                    <div class="card-body" style="padding:0;">
                                                        <% if (todayBookings !=null && !todayBookings.isEmpty()) { %>
                                                            <div style="overflow-x:auto;">
                                                                <table class="table table-hover">
                                                                    <thead>
                                                                        <tr>
                                                                            <th>Booking ID</th>
                                                                            <th>Meal Type</th>
                                                                            <th>Quantity</th>
                                                                            <th>Status</th>
                                                                            <th>Action</th>
                                                                        </tr>
                                                                    </thead>
                                                                    <tbody>
                                                                        <% for (Booking b : todayBookings) { %>
                                                                            <tr>
                                                                                <td
                                                                                    style="font-weight:600; color:#64748b; font-size:0.8rem;">
                                                                                    #<%= b.getBookingId().length()> 8 ?
                                                                                        b.getBookingId().substring(0,8)
                                                                                        : b.getBookingId() %></td>
                                                                                <td>
                                                                                    <span class="badge meal-<%= b.getMealType() != null ? b.getMealType().toLowerCase() : "default" %>">
                                                                                        <%= b.getMealType() %>
                                                                                    </span>
                                                                                </td>
                                                                                <td>
                                                                                    <%= b.getQuantity() %>
                                                                                </td>
                                                                                <td>
                                                                                    <span class="badge status-<%= b.getStatus() != null ? b.getStatus().toLowerCase() : "default" %>">
                                                                                        <%= b.getStatus() %>
                                                                                    </span>
                                                                                </td>
                                                                                <td>
                                                                                    <a href="${pageContext.request.contextPath}/caterer/view-bookings?id=<%= b.getBookingId() %>"
                                                                                        class="btn btn-outline btn-sm">
                                                                                        <i class="fas fa-eye"></i>
                                                                                        Details
                                                                                    </a>
                                                                                </td>
                                                                            </tr>
                                                                            <% } %>
                                                                    </tbody>
                                                                </table>
                                                            </div>
                                                            <% } else { %>
                                                                <div class="empty-state">
                                                                    <div class="empty-icon"><i class="fas fa-inbox"></i>
                                                                    </div>
                                                                    <h3>No Bookings Today</h3>
                                                                    <p>No bookings received for today yet.</p>
                                                                </div>
                                                                <% } %>
                                                    </div>
                                                </div>

                                            </div>
                                        </div>
                                        <footer class="smart-footer">
                                            <p>&copy; 2026 MSU Smart Mess Portal</p>
                                        </footer>
                                        <script>
                                            document.body.style.opacity = '0'; document.body.style.transition = 'opacity 0.4s ease';
                                            window.onload = function () { document.body.style.opacity = '1'; var cards = document.querySelectorAll('.stat-card'); cards.forEach(function (c, i) { c.style.opacity = '0'; c.style.transform = 'translateY(20px)'; c.style.transition = 'all 0.4s ease'; setTimeout(function () { c.style.opacity = '1'; c.style.transform = 'translateY(0)'; }, 100 + i * 100); }); };
                                        </script>
                    </body>

                    </html>