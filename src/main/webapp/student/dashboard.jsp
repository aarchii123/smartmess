<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ page import="java.util.List" %>
        <%@ page import="com.msu.smartmess.model.Booking" %>
            <%@ page import="com.msu.smartmess.util.Constants" %>
                <!DOCTYPE html>
                <html lang="en">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Student Dashboard - MSU Smart Mess</title>
                    <link
                        href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
                        rel="stylesheet">
                    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"
                        rel="stylesheet">
                    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
                </head>

                <body>
                    <% String sUserName=(String) request.getAttribute("userName"); if (sUserName==null)
                        sUserName=(String) session.getAttribute(Constants.SESSION_USER_NAME); if (sUserName==null)
                        sUserName="Student" ; Integer totalBookings=(Integer) request.getAttribute("totalBookings"); if
                        (totalBookings==null) totalBookings=0; List<Booking> todayBookings = (List<Booking>)
                            request.getAttribute("todayBookings");
                            List<Booking> recentBookings = (List<Booking>) request.getAttribute("recentBookings");
                                    %>

                                    <!-- Navbar -->
                                    <nav class="smart-navbar">
                                        <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
                                            <i class="fas fa-utensils"></i> MSU Smart Mess <span
                                                class="brand-dot"></span>
                                        </a>
                                        <ul
                                            style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
                                            <li><a href="${pageContext.request.contextPath}/student/dashboard"
                                                    style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i
                                                        class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                                            <li><a href="${pageContext.request.contextPath}/student/view-menu"
                                                    style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
                                                    onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
                                                    onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i
                                                        class="fas fa-book-open"></i> Today's Menu</a></li>
                                            <li><a href="${pageContext.request.contextPath}/student/track-delivery"
                                                    style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
                                                    onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
                                                    onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i
                                                        class="fas fa-truck"></i> Track Orders</a></li>
                                        </ul>
                                        <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
                                            <a href="#" class="nav-user-btn">
                                                <div class="nav-avatar">
                                                    <%= sUserName.substring(0,1).toUpperCase() %>
                                                </div>
                                                <span style="font-size:0.875rem; font-weight:600;">
                                                    <%= sUserName %>
                                                </span>
                                            </a>
                                            <a href="${pageContext.request.contextPath}/logout"
                                                class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i>
                                                Logout</a>
                                        </div>
                                    </nav>

                                    <div style="padding-top:64px; min-height:100vh;">
                                        <div class="main-content">

                                            <!-- Page Header -->
                                            <div class="page-header">
                                                <h1>Welcome, <%= sUserName %>! 👋</h1>
                                                <p>Here's your meal activity overview for today.</p>
                                            </div>

                                            <!-- Stats -->
                                            <div class="row g-3" style="margin-bottom:24px;">
                                                <div class="col-md-4">
                                                    <div class="stat-card">
                                                        <div class="stat-number">
                                                            <%= totalBookings %>
                                                        </div>
                                                        <p class="stat-label">Total Bookings</p>
                                                        <i class="fas fa-calendar-check stat-icon"></i>
                                                    </div>
                                                </div>
                                                <div class="col-md-4">
                                                    <div class="stat-card">
                                                        <div class="stat-number">
                                                            <%= todayBookings !=null ? todayBookings.size() : 0 %>
                                                        </div>
                                                        <p class="stat-label">Today's Bookings</p>
                                                        <i class="fas fa-utensils stat-icon"></i>
                                                    </div>
                                                </div>
                                                <div class="col-md-4">
                                                    <div class="stat-card">
                                                        <div class="stat-number">5</div>
                                                        <p class="stat-label">Available Halls</p>
                                                        <i class="fas fa-building stat-icon"></i>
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
                                                            <a href="${pageContext.request.contextPath}/student/view-menu"
                                                                class="btn btn-primary btn-full"
                                                                style="padding:16px; font-size:0.9rem;">
                                                                <i class="fas fa-book-open"></i> View Today's Menu
                                                            </a>
                                                        </div>
                                                        <div class="col-md-4">
                                                            <a href="${pageContext.request.contextPath}/student/track-delivery"
                                                                class="btn btn-outline btn-full"
                                                                style="padding:16px; font-size:0.9rem;">
                                                                <i class="fas fa-truck"></i> Track My Deliveries
                                                            </a>
                                                        </div>
                                                        <div class="col-md-4">
                                                            <a href="${pageContext.request.contextPath}/student/view-menu"
                                                                class="btn btn-primary btn-full"
                                                                style="padding:16px; font-size:0.9rem;">
                                                                <i class="fas fa-plus-circle"></i> Book a Meal
                                                            </a>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- Recent Bookings -->
                                            <div class="card">
                                                <div class="card-header">
                                                    <span class="card-title"><i class="fas fa-history"
                                                            style="color:#1a56db;"></i> Recent Bookings</span>
                                                    <a href="${pageContext.request.contextPath}/student/track-delivery"
                                                        class="btn btn-outline btn-sm">View All</a>
                                                </div>
                                                <div class="card-body" style="padding:0;">
                                                    <% if (recentBookings !=null && !recentBookings.isEmpty()) { %>
                                                        <div style="overflow-x:auto;">
                                                            <table class="table table-hover">
                                                                <thead>
                                                                    <tr>
                                                                        <th>Date</th>
                                                                        <th>Meal Type</th>
                                                                        <th>Hall</th>
                                                                        <th>Status</th>
                                                                    </tr>
                                                                </thead>
                                                                <tbody>
                                                                    <% for (Booking booking : recentBookings) { %>
                                                                        <tr>
                                                                            <td style="font-weight:500;">
                                                                                <%= booking.getDate() %>
                                                                            </td>
                                                                            <td>
                                                                                <span class="badge meal-<%= booking.getMealType() != null ? booking.getMealType().toLowerCase() : "default" %>">
                                                                                    <%= booking.getMealType() %>
                                                                                </span>
                                                                            </td>
                                                                            <td style="color:#64748b;">
                                                                                <%= booking.getHallId() %>
                                                                            </td>
                                                                            <td>
                                                                                <span class="badge status-<%= booking.getStatus() != null ? booking.getStatus().toLowerCase() : "default" %>">
                                                                                    <%= booking.getStatus() %>
                                                                                </span>
                                                                            </td>
                                                                        </tr>
                                                                        <% } %>
                                                                </tbody>
                                                            </table>
                                                        </div>
                                                        <% } else { %>
                                                            <div class="empty-state">
                                                                <div class="empty-icon"><i
                                                                        class="fas fa-calendar-times"></i></div>
                                                                <h3>No Bookings Yet</h3>
                                                                <p>Start by viewing today's menu and booking a meal.</p>
                                                                <a href="${pageContext.request.contextPath}/student/view-menu"
                                                                    class="btn btn-primary"><i
                                                                        class="fas fa-book-open"></i> View Menu</a>
                                                            </div>
                                                            <% } %>
                                                </div>
                                            </div>

                                        </div>
                                    </div>

                                    <footer class="smart-footer">
                                        <p>&copy; 2026 MSU Smart Mess Portal</p>
                                    </footer>
                                    <%@ include file="../includes/chatbot.jsp" %>
                                    <script>
                                        document.body.style.opacity = '0'; document.body.style.transition = 'opacity 0.4s ease';
                                        window.onload = function () { document.body.style.opacity = '1'; var cards = document.querySelectorAll('.stat-card'); cards.forEach(function (c, i) { c.style.opacity = '0'; c.style.transform = 'translateY(20px)'; c.style.transition = 'all 0.4s ease'; setTimeout(function () { c.style.opacity = '1'; c.style.transform = 'translateY(0)'; }, 100 + i * 100); }); };
                                    </script>
                </body>

                </html>