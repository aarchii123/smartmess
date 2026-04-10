<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ page import="java.util.List" %>
        <%@ page import="com.msu.smartmess.model.User" %>
            <%@ page import="com.msu.smartmess.util.Constants" %>
                <!DOCTYPE html>
                <html lang="en">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>Users - MSU Smart Mess Admin</title>
                    <link
                        href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
                        rel="stylesheet">
                    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css"
                        rel="stylesheet">
                    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
                </head>

                <body>
                    <% String adminName=(String) session.getAttribute(Constants.SESSION_USER_NAME); if (adminName==null)
                        adminName="Admin" ; List<User> users = (List<User>) request.getAttribute("users");
                            String filter = (String) request.getAttribute("filter");
                            if (filter == null) filter = "ALL";
                            Long totalStudents = (Long) request.getAttribute("totalStudents");
                            Long totalCaterers = (Long) request.getAttribute("totalCaterers");
                            Long totalFaculty = (Long) request.getAttribute("totalFaculty");
                            if (totalStudents == null) totalStudents = 0L;
                            if (totalCaterers == null) totalCaterers = 0L;
                            if (totalFaculty == null) totalFaculty = 0L;
                            %>

                            <nav class="smart-navbar">
                                <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
                                    <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
                                </a>
                                <div style="margin-left:auto; display:flex; align-items:center; gap:16px;">
                                    <span
                                        style="display:flex;align-items:center;gap:6px;font-size:0.8rem;background:#fee2e2;color:#dc2626;padding:5px 12px;border-radius:20px;font-weight:700;"><i
                                            class="fas fa-shield-alt"></i> ADMIN</span>
                                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-danger btn-sm"><i
                                            class="fas fa-sign-out-alt"></i> Logout</a>
                                </div>
                            </nav>

                            <div style="display:flex; padding-top:64px; min-height:100vh;">
                                <!-- Sidebar -->
                                <div class="sidebar">
                                    <div class="sidebar-section">
                                        <div class="sidebar-label">Main</div>
                                        <a class="sidebar-item"
                                            href="${pageContext.request.contextPath}/admin/dashboard"><i
                                                class="fas fa-tachometer-alt item-icon"></i> Dashboard</a>
                                    </div>
                                    <div class="sidebar-section">
                                        <div class="sidebar-label">User Management</div>
                                        <a class="sidebar-item <%= " ALL".equals(filter) ? "active" : "" %>"
                                            href="${pageContext.request.contextPath}/admin/users?filter=ALL"><i
                                                class="fas fa-users item-icon"></i> All Users</a>
                                        <a class="sidebar-item <%= " STUDENT".equals(filter) ? "active" : "" %>"
                                            href="${pageContext.request.contextPath}/admin/users?filter=STUDENT"><i
                                                class="fas fa-user-graduate item-icon"></i> Students (<%= totalStudents
                                                %>)</a>
                                        <a class="sidebar-item <%= " FACULTY".equals(filter) ? "active" : "" %>"
                                            href="${pageContext.request.contextPath}/admin/users?filter=FACULTY"><i
                                                class="fas fa-chalkboard-teacher item-icon"></i> Faculty (<%=
                                                totalFaculty %>)</a>
                                        <a class="sidebar-item <%= " CATERER".equals(filter) ? "active" : "" %>"
                                            href="${pageContext.request.contextPath}/admin/users?filter=CATERER"><i
                                                class="fas fa-concierge-bell item-icon"></i> Caterers (<%= totalCaterers
                                                %>)</a>
                                    </div>
                                    <div class="sidebar-section"
                                        style="border-top:1px solid #dde3f0;padding-top:8px;margin-top:8px;">
                                        <a class="sidebar-item" href="${pageContext.request.contextPath}/logout"
                                            style="color:#dc2626;"><i class="fas fa-sign-out-alt item-icon"></i>
                                            Logout</a>
                                    </div>
                                </div>

                                <!-- Main -->
                                <div class="dashboard-main">
                                    <div class="page-header"
                                        style="display:flex;align-items:center;justify-content:space-between;">
                                        <div>
                                            <h1><i class="fas fa-users"
                                                    style="color:#1a56db;margin-right:10px;font-size:1.4rem;"></i>
                                                <% if ("ALL".equals(filter)) { %>All Users
                                                    <% } else { %>
                                                        <%= filter.charAt(0) + filter.substring(1).toLowerCase() %>s<% }
                                                                %>
                                            </h1>
                                            <p>Manage all registered users in the system.</p>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/register.jsp"
                                            class="btn btn-primary">
                                            <i class="fas fa-user-plus"></i> Add User
                                        </a>
                                    </div>

                                    <!-- Filter Buttons -->
                                    <div style="display:flex; gap:10px; margin-bottom:20px; flex-wrap:wrap;">
                                        <a href="${pageContext.request.contextPath}/admin/users?filter=ALL"
                                            class="btn <%= " ALL".equals(filter) ? "btn-primary" : "btn-outline" %>
                                            btn-sm">All (<%= totalStudents + totalCaterers + totalFaculty %>)</a>
                                        <a href="${pageContext.request.contextPath}/admin/users?filter=STUDENT"
                                            class="btn <%= " STUDENT".equals(filter) ? "btn-primary" : "btn-outline" %>
                                            btn-sm"><i class="fas fa-user-graduate"></i> Students (<%= totalStudents %>
                                                )</a>
                                        <a href="${pageContext.request.contextPath}/admin/users?filter=FACULTY"
                                            class="btn <%= " FACULTY".equals(filter) ? "btn-primary" : "btn-outline" %>
                                            btn-sm"><i class="fas fa-chalkboard-teacher"></i> Faculty (<%= totalFaculty
                                                %>)</a>
                                        <a href="${pageContext.request.contextPath}/admin/users?filter=CATERER"
                                            class="btn <%= " CATERER".equals(filter) ? "btn-primary" : "btn-outline" %>
                                            btn-sm"><i class="fas fa-concierge-bell"></i> Caterers (<%= totalCaterers %>
                                                )</a>
                                    </div>

                                    <!-- Users Table -->
                                    <div class="card">
                                        <div class="card-header">
                                            <span class="card-title"><i class="fas fa-list" style="color:#1a56db;"></i>
                                                <%= users !=null ? users.size() : 0 %> User(s) Found
                                            </span>
                                        </div>
                                        <div class="card-body" style="padding:0;">
                                            <% if (users !=null && !users.isEmpty()) { %>
                                                <div style="overflow-x:auto;">
                                                    <table class="table table-hover">
                                                        <thead>
                                                            <tr>
                                                                <th>Name</th>
                                                                <th>Email / PRN</th>
                                                                <th>Role</th>
                                                                <th>Hall</th>
                                                                <th>Registered</th>
                                                                <th>Actions</th>
                                                            </tr>
                                                        </thead>
                                                        <tbody>
                                                            <% for (User u : users) { %>
                                                                <tr>
                                                                    <td>
                                                                        <div
                                                                            style="display:flex;align-items:center;gap:10px;">
                                                                            <div class="user-avatar">
                                                                                <%= u.getName() !=null ?
                                                                                    u.getName().substring(0,1).toUpperCase()
                                                                                    : "?" %>
                                                                            </div>
                                                                            <div>
                                                                                <div style="font-weight:600;">
                                                                                    <%= u.getName() %>
                                                                                </div>
                                                                                <div
                                                                                    style="font-size:0.75rem;color:#94a3b8;">
                                                                                    <%= u.getUserId().length()> 12 ?
                                                                                        u.getUserId().substring(0,12) +
                                                                                        "..." : u.getUserId() %>
                                                                                </div>
                                                                            </div>
                                                                        </div>
                                                                    </td>
                                                                    <td style="color:#64748b;font-size:0.875rem;">
                                                                        <% if (u.getPrn() !=null &&
                                                                            !u.getPrn().isEmpty()) { %>
                                                                            <span
                                                                                style="font-family:monospace;font-weight:600;color:#1a56db;">PRN:
                                                                                <%= u.getPrn() %></span>
                                                                            <% } else { %>
                                                                                <%= u.getEmail() !=null ? u.getEmail()
                                                                                    : "-" %>
                                                                                    <% } %>
                                                                    </td>
                                                                    <td>
                                                                        <span class="badge role-badge-<%= u.getRole() != null ? u.getRole().toLowerCase() : "default" %>">
                                                                            <i class="fas <%= "STUDENT".equals(u.getRole())
                                                                                    ? "fa-user-graduate"
                                                                                    : "FACULTY".equals(u.getRole())
                                                                                            ? "fa-chalkboard-teacher"
                                                                                            : "fa-concierge-bell" %>"></i>
                                                                            <%= u.getRole() %>
                                                                        </span>
                                                                    </td>
                                                                    <td style="color:#64748b;font-size:0.875rem;">
                                                                        <%= u.getHallId() !=null ? u.getHallId() : "-"
                                                                            %>
                                                                    </td>
                                                                    <td style="color:#94a3b8;font-size:0.8rem;">
                                                                        <%= u.getCreatedAt() !=null ?
                                                                            u.getCreatedAt().toString().substring(0, 10)
                                                                            : "-" %>
                                                                    </td>
                                                                    <td>
                                                                        <a href="${pageContext.request.contextPath}/admin/users?action=delete&id=<%= u.getUserId() %>&filter=<%= filter %>"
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
                                                        <p>
                                                            <%= "ALL" .equals(filter) ? "No users registered yet."
                                                                : "No " + filter.toLowerCase() + "s registered yet." %>
                                                        </p>
                                                        <a href="${pageContext.request.contextPath}/register.jsp"
                                                            class="btn btn-primary"><i class="fas fa-user-plus"></i>
                                                            Register User</a>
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
                                document.body.style.opacity = '0'; document.body.style.transition = 'opacity 0.4s ease';
                                window.onload = function () { document.body.style.opacity = '1'; };
                            </script>
                </body>

                </html>