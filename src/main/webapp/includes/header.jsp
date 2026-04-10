<%@ page language="java" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MSU Smart Mess Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String userRole = (String) session.getAttribute(Constants.SESSION_USER_ROLE);
    String userName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
%>

<!-- Smart Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils" style="font-size:1.1rem;"></i>
        MSU Smart Mess
        <span class="brand-dot"></span>
    </a>

    <ul class="nav-links ms-auto" style="margin-left:auto; display:flex; align-items:center; gap:4px; list-style:none; padding:0; margin:0 auto 0 32px;">
        <% if (userRole != null) { %>
            <li><a href="${pageContext.request.contextPath}/" class="nav-links a"><i class="fas fa-home"></i> Home</a></li>

            <% if (Constants.ROLE_STUDENT.equals(userRole)) { %>
                <li><a href="${pageContext.request.contextPath}/student/dashboard"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/student/view-menu"><i class="fas fa-book-open"></i> Today's Menu</a></li>
                <li><a href="${pageContext.request.contextPath}/student/track-delivery"><i class="fas fa-truck"></i> Track Orders</a></li>
            <% } else if (Constants.ROLE_CATERER.equals(userRole)) { %>
                <li><a href="${pageContext.request.contextPath}/caterer/dashboard"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/caterer/manage-menu"><i class="fas fa-edit"></i> Manage Menu</a></li>
                <li><a href="${pageContext.request.contextPath}/caterer/view-bookings"><i class="fas fa-clipboard-list"></i> Bookings</a></li>
            <% } else if (Constants.ROLE_FACULTY.equals(userRole)) { %>
                <li><a href="${pageContext.request.contextPath}/faculty/dashboard"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/faculty/view-menu"><i class="fas fa-book-open"></i> View Menu</a></li>
                <li><a href="${pageContext.request.contextPath}/faculty/invoices"><i class="fas fa-file-invoice"></i> Invoices</a></li>
            <% } else if ("ADMIN".equals(userRole)) { %>
                <li><a href="${pageContext.request.contextPath}/admin/dashboard"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/users"><i class="fas fa-users"></i> Users</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/reports"><i class="fas fa-chart-bar"></i> Reports</a></li>
            <% } %>
        <% } else { %>
            <li><a href="${pageContext.request.contextPath}/login.jsp"><i class="fas fa-sign-in-alt"></i> Login</a></li>
            <li><a href="${pageContext.request.contextPath}/register.jsp"><i class="fas fa-user-plus"></i> Register</a></li>
        <% } %>
        <li><a href="${pageContext.request.contextPath}/all-menus" style="color:#22c55e !important;font-weight:600;"><i class="fas fa-table-cells" style="color:#22c55e;"></i> All Menus</a></li>
    </ul>

    <% if (userRole != null) { %>
    <div style="position:relative; margin-left:16px;">
        <a href="#" class="nav-user-btn" onclick="toggleUserMenu(event)">
            <div class="nav-avatar"><%= userName != null ? userName.substring(0,1).toUpperCase() : "U" %></div>
            <span style="font-size:0.875rem; font-weight:600; max-width:120px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"><%= userName != null ? userName : "User" %></span>
            <i class="fas fa-chevron-down" style="font-size:0.7rem; color:#64748b;"></i>
        </a>
        <div id="userDropdown" style="display:none; position:absolute; right:0; top:calc(100% + 8px); background:white; border:1.5px solid #dde3f0; border-radius:12px; box-shadow:0 10px 40px rgba(26,86,219,0.15); min-width:180px; z-index:999; overflow:hidden; animation:scaleIn 0.2s ease;">
            <div style="padding:12px 16px; border-bottom:1px solid #dde3f0; font-size:0.75rem; color:#64748b; font-weight:600; text-transform:uppercase; letter-spacing:0.5px;"><%= userRole %></div>
            <a href="${pageContext.request.contextPath}/logout" style="display:flex; align-items:center; gap:8px; padding:12px 16px; color:#dc2626; text-decoration:none; font-size:0.875rem; font-weight:600; transition:all 0.2s;" onmouseover="this.style.background='#fee2e2'" onmouseout="this.style.background='transparent'">
                <i class="fas fa-sign-out-alt"></i> Logout
            </a>
        </div>
    </div>
    <% } %>
</nav>

<div class="page-wrapper">
<div class="main-content">

<script>
function toggleUserMenu(e) {
    e.preventDefault();
    var menu = document.getElementById('userDropdown');
    menu.style.display = menu.style.display === 'block' ? 'none' : 'block';
}
document.addEventListener('click', function(e) {
    var menu = document.getElementById('userDropdown');
    if (menu && !e.target.closest('.nav-user-btn')) menu.style.display = 'none';
});
</script>