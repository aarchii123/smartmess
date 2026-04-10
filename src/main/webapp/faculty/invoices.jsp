<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Invoice" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Invoices - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String fUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (fUserName == null) fUserName = "Faculty Member";
    List<Invoice> invoices = (List<Invoice>) request.getAttribute("invoices");
    Double totalPending = (Double) request.getAttribute("totalPending");
    Double totalPaid = (Double) request.getAttribute("totalPaid");
    if (totalPending == null) totalPending = 0.0;
    if (totalPaid == null) totalPaid = 0.0;
    String msgParam = request.getParameter("message");
    String invoiceIdParam = request.getParameter("invoiceId");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/faculty/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/view-menu" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-book-open"></i> View Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/invoices" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-file-invoice"></i> Invoices</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/track-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-route"></i> Track Delivery</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/generate-report" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-chart-bar"></i> Reports</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <span class="badge" style="background:#f3e8ff;color:#7c3aed;font-size:0.75rem;padding:6px 12px;">FACULTY</span>
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar" style="background:#7c3aed;"><%= fUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem; font-weight:600;"><%= fUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-file-invoice-dollar" style="color:#7c3aed;"></i> My Invoices</h1>
            <p>All invoices generated for guest refreshments and departmental bookings.</p>
        </div>

        <% if ("booking_confirmed".equals(msgParam)) { %>
        <div style="background:#dcfce7;color:#16a34a;border:1px solid #86efac;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle fa-lg"></i>
            <span><strong>Booking confirmed &amp; Invoice generated!</strong>
            <% if (invoiceIdParam != null) { %> Invoice ID: <strong>#<%= invoiceIdParam.length() > 12 ? invoiceIdParam.substring(0,12) : invoiceIdParam %></strong><% } %>
            </span>
        </div>
        <% } %>

        <!-- Stats -->
        <div class="row g-3" style="margin-bottom:24px;">
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number"><%= invoices != null ? invoices.size() : 0 %></div>
                    <p class="stat-label">Total Invoices</p>
                    <i class="fas fa-file-invoice stat-icon"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number">₹<%= String.format("%.2f", totalPending) %></div>
                    <p class="stat-label">Pending Amount</p>
                    <i class="fas fa-money-bill-wave stat-icon"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number">₹<%= String.format("%.2f", totalPaid) %></div>
                    <p class="stat-label">Total Paid</p>
                    <i class="fas fa-check-circle stat-icon"></i>
                </div>
            </div>
        </div>

        <!-- Invoice Table -->
        <div class="card">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-list" style="color:#7c3aed;"></i> Invoice History</span>
                <a href="${pageContext.request.contextPath}/faculty/generate-report" class="btn btn-outline btn-sm"><i class="fas fa-chart-bar"></i> Generate Report</a>
            </div>
            <div class="card-body" style="padding:0;">
                <% if (invoices != null && !invoices.isEmpty()) { %>
                <div style="overflow-x:auto;">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Invoice ID</th>
                                <th>Date</th>
                                <th>Description</th>
                                <th>Subtotal</th>
                                <th>Tax (5%)</th>
                                <th>Total</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Invoice inv : invoices) {
                                boolean isPaid = "PAID".equalsIgnoreCase(inv.getStatus());
                                String firstDesc = (inv.getItems() != null && !inv.getItems().isEmpty()) ? inv.getItems().get(0).getDescription() : "Guest Refreshment";
                            %>
                            <tr>
                                <td style="font-weight:600;color:#64748b;font-size:0.8rem;">#<%= inv.getInvoiceId().length() > 10 ? inv.getInvoiceId().substring(0,10) : inv.getInvoiceId() %></td>
                                <td><%= inv.getInvoiceDate() != null ? new java.text.SimpleDateFormat("dd MMM yyyy").format(inv.getInvoiceDate()) : "–" %></td>
                                <td style="max-width:220px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="<%= firstDesc %>"><%= firstDesc %></td>
                                <td>₹<%= String.format("%.2f", inv.getSubtotal()) %></td>
                                <td>₹<%= String.format("%.2f", inv.getTax()) %></td>
                                <td><strong>₹<%= String.format("%.2f", inv.getTotalAmount()) %></strong></td>
                                <td>
                                    <span class="badge <%= isPaid ? "status-paid" : "status-pending" %>">
                                        <%= inv.getStatus() %>
                                    </span>
                                </td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/faculty/invoice-details?id=<%= inv.getInvoiceId() %>" class="btn btn-outline btn-sm">
                                        <i class="fas fa-eye"></i> View
                                    </a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-file-invoice" style="color:#7c3aed;"></i></div>
                    <h3>No Invoices Yet</h3>
                    <p>Book guest refreshments to generate your first invoice.</p>
                    <a href="${pageContext.request.contextPath}/faculty/dashboard#guest-refreshment-section" class="btn btn-primary">
                        <i class="fas fa-mug-hot"></i> Book Refreshments
                    </a>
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
