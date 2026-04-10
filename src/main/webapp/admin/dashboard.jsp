<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ page import="com.msu.smartmess.util.Constants" %>
        <%@ page import="java.util.List" %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Admin Dashboard - MSU Smart Mess</title>
                <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
                    rel="stylesheet">
                <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
                <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
            </head>

            <body>
                <%
                    String adminName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
                    if (adminName == null) adminName = "Admin";

                    Long totalStudents = (Long) request.getAttribute("totalStudents");
                    Long totalCaterers = (Long) request.getAttribute("totalCaterers");
                    Long totalFaculty = (Long) request.getAttribute("totalFaculty");
                    Long totalBookings = (Long) request.getAttribute("totalBookings");

                    if (totalStudents == null) totalStudents = 0L;
                    if (totalCaterers == null) totalCaterers = 0L;
                    if (totalFaculty == null) totalFaculty = 0L;
                    if (totalBookings == null) totalBookings = 0L;
                %>

                    <!-- Navbar -->
                    <nav class="smart-navbar">
                        <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
                            <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
                        </a>
                        <div style="margin-left:auto; display:flex; align-items:center; gap:16px;">
                            <span
                                style="display:flex;align-items:center;gap:6px;font-size:0.8rem;background:#fee2e2;color:#dc2626;padding:5px 12px;border-radius:20px;font-weight:700;">
                                <i class="fas fa-shield-alt"></i> ADMIN
                            </span>
                            <a href="#" class="nav-user-btn">
                                <div class="nav-avatar" style="background:#dc2626;">
                                    <%= adminName.substring(0,1).toUpperCase() %>
                                </div>
                                <span style="font-size:0.875rem; font-weight:600;">
                                    <%= adminName %>
                                </span>
                            </a>
                            <a href="${pageContext.request.contextPath}/logout" class="btn btn-danger btn-sm"><i
                                    class="fas fa-sign-out-alt"></i> Logout</a>
                        </div>
                    </nav>

                    <div style="display:flex; padding-top:64px; min-height:100vh;">
                        <!-- Sidebar -->
                        <div class="sidebar">
                            <div class="sidebar-section">
                                <div class="sidebar-label">Main</div>
                                <a class="sidebar-item active"
                                    href="${pageContext.request.contextPath}/admin/dashboard">
                                    <i class="fas fa-tachometer-alt item-icon"></i> Dashboard
                                </a>
                            </div>
                            <div class="sidebar-section">
                                <div class="sidebar-label">User Management</div>
                                <a class="sidebar-item"
                                    href="${pageContext.request.contextPath}/admin/users?filter=ALL">
                                    <i class="fas fa-users item-icon"></i> All Users
                                </a>
                                <a class="sidebar-item"
                                    href="${pageContext.request.contextPath}/admin/users?filter=STUDENT">
                                    <i class="fas fa-user-graduate item-icon"></i> Students
                                </a>
                                <a class="sidebar-item"
                                    href="${pageContext.request.contextPath}/admin/users?filter=FACULTY">
                                    <i class="fas fa-chalkboard-teacher item-icon"></i> Faculty
                                </a>
                                <a class="sidebar-item"
                                    href="${pageContext.request.contextPath}/admin/users?filter=CATERER">
                                    <i class="fas fa-concierge-bell item-icon"></i> Caterers
                                </a>
                            </div>
                            <div class="sidebar-section">
                                <div class="sidebar-label">System</div>
                                <a class="sidebar-item" href="${pageContext.request.contextPath}/admin/reports">
                                    <i class="fas fa-chart-bar item-icon"></i> Reports
                                </a>
                            </div>
                            <div class="sidebar-section"
                                style="border-top:1px solid #dde3f0; padding-top:8px; margin-top:8px;">
                                <a class="sidebar-item" href="${pageContext.request.contextPath}/logout"
                                    style="color:#dc2626;">
                                    <i class="fas fa-sign-out-alt item-icon"></i> Logout
                                </a>
                            </div>
                        </div>

                        <!-- Main -->
                        <div class="dashboard-main">
                            <!-- Header -->
                            <div class="page-header">
                                <h1><i class="fas fa-tachometer-alt"
                                        style="color:#1a56db;margin-right:10px; font-size:1.4rem;"></i>Admin Dashboard
                                </h1>
                                <p>Welcome back, <strong>
                                        <%= adminName %>
                                    </strong>! Here's the system overview.</p>
                            </div>

                            <!-- Stats Row -->
                            <div class="row g-3" style="margin-bottom:24px;">
                                <div class="col-md-3">
                                    <div class="stat-card">
                                        <div class="stat-number">
                                            <%= totalStudents %>
                                        </div>
                                        <p class="stat-label">Total Students</p>
                                        <i class="fas fa-user-graduate stat-icon"></i>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="stat-card">
                                        <div class="stat-number">
                                            <%= totalFaculty %>
                                        </div>
                                        <p class="stat-label">Faculty Members</p>
                                        <i class="fas fa-chalkboard-teacher stat-icon"></i>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="stat-card">
                                        <div class="stat-number">
                                            <%= totalCaterers %>
                                        </div>
                                        <p class="stat-label">Caterers</p>
                                        <i class="fas fa-concierge-bell stat-icon"></i>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="stat-card">
                                        <div class="stat-number">
                                            <%= totalBookings %>
                                        </div>
                                        <p class="stat-label">Total Bookings</p>
                                        <i class="fas fa-calendar-check stat-icon"></i>
                                    </div>
                                </div>
                            </div>

                            <!-- Admin Action Cards -->
                            <div class="row g-3" style="margin-bottom:24px;">
                                <div class="col-md-4">
                                    <div class="card" style="border:1.5px solid #dde3f0;">
                                        <div class="card-body" style="padding:24px;">
                                            <div
                                                style="display:flex; align-items:center; gap:14px; margin-bottom:16px;">
                                                <div
                                                    style="width:48px;height:48px;border-radius:14px;background:#dbeafe;color:#1a56db;display:flex;align-items:center;justify-content:center;font-size:1.3rem;">
                                                    <i class="fas fa-users"></i></div>
                                                <div>
                                                    <div style="font-weight:700;font-size:0.95rem;">User Management
                                                    </div>
                                                    <div style="font-size:0.8rem;color:#64748b;">Manage all user
                                                        accounts</div>
                                                </div>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/admin/users?filter=ALL"
                                                class="btn btn-primary btn-full">
                                                <i class="fas fa-arrow-right"></i> View All Users
                                            </a>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="card" style="border:1.5px solid #dde3f0;">
                                        <div class="card-body" style="padding:24px;">
                                            <div
                                                style="display:flex; align-items:center; gap:14px; margin-bottom:16px;">
                                                <div
                                                    style="width:48px;height:48px;border-radius:14px;background:#dcfce7;color:#16a34a;display:flex;align-items:center;justify-content:center;font-size:1.3rem;">
                                                    <i class="fas fa-book-open"></i></div>
                                                <div>
                                                    <div style="font-weight:700;font-size:0.95rem;">View Menus</div>
                                                    <div style="font-size:0.8rem;color:#64748b;">Daily menus from all
                                                        halls</div>
                                                </div>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/student/view-menu"
                                                class="btn btn-outline btn-full">
                                                <i class="fas fa-arrow-right"></i> View Menus
                                            </a>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="card" style="border:1.5px solid #dde3f0;">
                                        <div class="card-body" style="padding:24px;">
                                            <div
                                                style="display:flex; align-items:center; gap:14px; margin-bottom:16px;">
                                                <div
                                                    style="width:48px;height:48px;border-radius:14px;background:#fee2e2;color:#dc2626;display:flex;align-items:center;justify-content:center;font-size:1.3rem;">
                                                    <i class="fas fa-chart-bar"></i></div>
                                                <div>
                                                    <div style="font-weight:700;font-size:0.95rem;">Reports</div>
                                                    <div style="font-size:0.8rem;color:#64748b;">System-wide analytics
                                                    </div>
                                                </div>
                                            </div>
                                            <a href="${pageContext.request.contextPath}/admin/reports"
                                                class="btn btn-outline btn-full">
                                                <i class="fas fa-arrow-right"></i> View Reports
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- All Users Table -->
                            <div class="card">
                                <div class="card-header">
                                    <span class="card-title"><i class="fas fa-users" style="color:#1a56db;"></i> Recent
                                        Users</span>
                                    <a href="${pageContext.request.contextPath}/admin/users?filter=ALL"
                                        class="btn btn-outline btn-sm">View All</a>
                                </div>
                                <div class="card-body" style="padding:0;">
                                    <% List<?> recentUsers = (List
                                        <?>) request.getAttribute("recentUsers");
                    if (recentUsers != null && !recentUsers.isEmpty()) {
                %>
                <div style="overflow-x:auto;">
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email / PRN</th>
                            <th>Role</th>
                            <th>Hall</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        for (Object userObj : recentUsers) {
                            com.msu.smartmess.model.User u = (com.msu.smartmess.model.User) userObj;
                    %>
                        <tr>
                            <td>
                                <div style="display:flex;align-items:center;gap:10px;">
                                    <div class="user-avatar"><%= u.getName() != null ? u.getName().substring(0,1).toUpperCase() : "?" %></div>
                                    <span style="font-weight:600;"><%= u.getName() %></span>
                                </div>
                            </td>
                            <td style="color:#64748b;font-size:0.875rem;"><%= u.getEmail() != null ? u.getEmail() : (u.getPrn() != null ? u.getPrn() : "-") %></td>
                            <td>
                                <span class="badge role-badge-<%= u.getRole() != null ? u.getRole().toLowerCase() : "default" %>">
                                    <%= u.getRole() %>
                                </span>
                            </td>
                            <td style="color:#64748b;font-size:0.875rem;"><%= u.getHallId() != null ? u.getHallId() : "-" %></td>
                            <td>
                                <a href="${pageContext.request.contextPath}/admin/users?action=delete&id=<%= u.getUserId() %>"
                                   class="btn btn-danger btn-sm"
                                   onclick="return confirm('Delete user <%= u.getName() %>?')">
                                    <i class="fas fa-trash"></i>
                                </a>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                </div>
                <% } else { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-users"></i></div>
                    <h3>No Users Found</h3>
                    <p>Users will appear here once registered.</p>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-primary">
                        <i class="fas fa-user-plus"></i> Register First User
                    </a>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</div>

<footer class="smart-footer" style="margin-left:250px;">
    <p>&copy; 2026 MSU Smart Mess Portal &mdash; Admin Panel</p>
</footer>

<script>
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function () { document.body.style.opacity = '1'; };
</script>
</body>
</html>