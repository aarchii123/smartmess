<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Invoice" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monthly Report - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <style>
        @media print {
            nav, footer, .no-print { display: none !important; }
            body { padding: 0 !important; }
        }
        .report-bar { display:flex; align-items:center; gap:8px; margin-bottom:8px; }
        .report-bar-fill { height:14px; border-radius:20px; background:linear-gradient(90deg,#7c3aed,#4f46e5); transition:width 0.5s ease; }
        .report-bar-label { font-size:0.8rem; color:#64748b; min-width:60px; }
    </style>
</head>
<body>
<%
    String fUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (fUserName == null) fUserName = "Faculty Member";
    List<Invoice> invoices = (List<Invoice>) request.getAttribute("invoices");
    Double totalSpend = (Double) request.getAttribute("totalSpend");
    if (totalSpend == null) totalSpend = 0.0;

    // Calculate month-wise data for report
    java.util.Map<String, Double> monthlySpend = new java.util.LinkedHashMap<>();
    if (invoices != null) {
        java.text.SimpleDateFormat monthFmt = new java.text.SimpleDateFormat("MMM yyyy");
        for (Invoice inv : invoices) {
            if (inv.getInvoiceDate() != null) {
                String month = monthFmt.format(inv.getInvoiceDate());
                monthlySpend.merge(month, inv.getTotalAmount(), Double::sum);
            }
        }
    }
    double maxMonthSpend = monthlySpend.values().stream().mapToDouble(Double::doubleValue).max().orElse(1.0);
%>

<!-- Navbar -->
<nav class="smart-navbar no-print">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/faculty/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/invoices" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-file-invoice"></i> Invoices</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/generate-report" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-chart-bar"></i> Reports</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <button onclick="window.print()" class="btn btn-primary btn-sm no-print"><i class="fas fa-print"></i> Print</button>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-chart-bar" style="color:#7c3aed;"></i> Expenditure Report</h1>
            <p>Summary of your guest refreshment expenses and booking history.</p>
        </div>

        <!-- Summary Stats -->
        <div class="row g-3" style="margin-bottom:24px;">
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number"><%= invoices != null ? invoices.size() : 0 %></div>
                    <p class="stat-label">Total Bookings</p>
                    <i class="fas fa-calendar-check stat-icon"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number">₹<%= String.format("%.0f", totalSpend) %></div>
                    <p class="stat-label">Total Spent</p>
                    <i class="fas fa-rupee-sign stat-icon"></i>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div class="stat-number">₹<%= String.format("%.0f", invoices != null && !invoices.isEmpty() ? totalSpend / invoices.size() : 0) %></div>
                    <p class="stat-label">Avg per Booking</p>
                    <i class="fas fa-calculator stat-icon"></i>
                </div>
            </div>
        </div>

        <div class="row g-3">
            <!-- Monthly Breakdown Chart -->
            <div class="col-md-5">
                <div class="card">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-chart-bar" style="color:#7c3aed;"></i> Monthly Breakdown</span>
                    </div>
                    <div class="card-body">
                        <% if (!monthlySpend.isEmpty()) {
                            for (java.util.Map.Entry<String, Double> entry : monthlySpend.entrySet()) {
                                double pct = (entry.getValue() / maxMonthSpend) * 100;
                        %>
                        <div class="report-bar">
                            <span class="report-bar-label"><%= entry.getKey() %></span>
                            <div style="flex:1;background:#f1f5f9;border-radius:20px;overflow:hidden;height:14px;">
                                <div class="report-bar-fill" style="width:<%= String.format("%.0f", pct) %>%;"></div>
                            </div>
                            <span style="font-size:0.8rem;color:#7c3aed;font-weight:600;min-width:80px;text-align:right;">₹<%= String.format("%.2f", entry.getValue()) %></span>
                        </div>
                        <% } } else { %>
                        <div style="text-align:center;color:#94a3b8;padding:30px;">No spending data available</div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Invoice Summary Table -->
            <div class="col-md-7">
                <div class="card">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-list" style="color:#1a56db;"></i> Invoice Summary</span>
                    </div>
                    <div class="card-body" style="padding:0;">
                        <% if (invoices != null && !invoices.isEmpty()) { %>
                        <div style="overflow-x:auto;">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Description</th>
                                        <th>Amount</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Invoice inv : invoices) {
                                        String firstDesc = (inv.getItems() != null && !inv.getItems().isEmpty()) ? inv.getItems().get(0).getDescription() : "Guest Refreshment";
                                    %>
                                    <tr>
                                        <td style="white-space:nowrap;"><%= inv.getInvoiceDate() != null ? new java.text.SimpleDateFormat("dd MMM yyyy").format(inv.getInvoiceDate()) : "–" %></td>
                                        <td style="max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="<%= firstDesc %>"><%= firstDesc %></td>
                                        <td><strong>₹<%= String.format("%.2f", inv.getTotalAmount()) %></strong></td>
                                        <td><span class="badge <%= "PAID".equalsIgnoreCase(inv.getStatus()) ? "status-paid" : "status-pending" %>"><%= inv.getStatus() %></span></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                                <tfoot>
                                    <tr style="background:#f8fafc;">
                                        <td colspan="2" style="text-align:right;font-weight:700;color:#1a56db;">TOTAL</td>
                                        <td style="font-weight:700;color:#1a56db;">₹<%= String.format("%.2f", totalSpend) %></td>
                                        <td></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                        <% } else { %>
                        <div class="empty-state">
                            <div class="empty-icon"><i class="fas fa-chart-bar" style="color:#94a3b8;"></i></div>
                            <h3>No Data Yet</h3>
                            <p>Start booking guest refreshments to generate reports.</p>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <!-- Report Note -->
        <div style="background:#f0f9ff;border:1px solid #bae6fd;border-radius:10px;padding:16px;margin-top:20px;font-size:0.875rem;color:#0369a1;">
            <i class="fas fa-info-circle"></i> This report is auto-generated from your booking history.
            For official reimbursement, please attach printed copies of individual invoices to your department's finance application.
        </div>
    </div>
</div>

<footer class="smart-footer no-print"><p>&copy; 2026 MSU Smart Mess Portal</p></footer>
<script>
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>
