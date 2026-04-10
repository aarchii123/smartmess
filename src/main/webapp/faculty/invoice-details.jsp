<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Invoice" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice Details - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <style>
        @media print {
            nav, footer, .no-print, .smart-navbar { display: none !important; }
            body { padding: 0 !important; }
            .invoice-print-area { box-shadow: none !important; }
        }
        .invoice-print-area {
            max-width: 800px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 4px 24px rgba(0,0,0,0.1);
            padding: 40px;
        }
        .inv-header { display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:32px; }
        .inv-logo { font-size:1.5rem; font-weight:800; color:#1a56db; }
        .inv-logo span { color:#64748b; font-size:0.9rem; font-weight:400; display:block; }
        .inv-badge { background:#7c3aed; color:#fff; border-radius:8px; padding:8px 18px; font-weight:700; font-size:1.1rem; }
        .inv-divider { border:none; border-top:2px solid #e2e8f0; margin:20px 0; }
        .inv-row { display:flex; justify-content:space-between; margin-bottom:8px; font-size:0.9rem; }
        .inv-table th, .inv-table td { padding:12px 16px; border-bottom:1px solid #f1f5f9; font-size:0.9rem; }
        .inv-table th { background:#f8fafc; font-weight:600; color:#374151; }
        .inv-total-row { background: #eff6ff; font-weight:700; font-size:1rem; }
    </style>
</head>
<body>
<%
    String fUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (fUserName == null) fUserName = "Faculty Member";
    Invoice invoice = (Invoice) request.getAttribute("invoice");
%>

<!-- Navbar (hidden on print) -->
<nav class="smart-navbar no-print">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <a href="${pageContext.request.contextPath}/faculty/invoices" class="btn btn-outline btn-sm"><i class="fas fa-arrow-left"></i> Back to Invoices</a>
        <button onclick="window.print()" class="btn btn-primary btn-sm"><i class="fas fa-print"></i> Print / PDF</button>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:80px; min-height:100vh; background:#f1f5f9; padding-bottom:40px;">
    <div class="invoice-print-area">
        <!-- Invoice Header -->
        <div class="inv-header">
            <div>
                <div class="inv-logo">
                    <i class="fas fa-utensils" style="color:#1a56db;"></i> MSU Smart Mess Portal
                    <span>Maharaja Sayajirao University, Baroda</span>
                    <span style="margin-top:4px;color:#94a3b8;font-size:0.8rem;">smart-mess.msu.ac.in</span>
                </div>
            </div>
            <div style="text-align:right;">
                <div class="inv-badge">INVOICE</div>
                <% if (invoice != null) { %>
                <div style="margin-top:8px;font-size:0.85rem;color:#64748b;">
                    <strong>#<%= invoice.getInvoiceId() %></strong><br>
                    Date: <%= invoice.getInvoiceDate() != null ? new java.text.SimpleDateFormat("dd MMM yyyy").format(invoice.getInvoiceDate()) : "–" %>
                </div>
                <% } %>
            </div>
        </div>

        <hr class="inv-divider">

        <% if (invoice != null) { %>
        <!-- Billed To -->
        <div class="row g-3" style="margin-bottom:24px;">
            <div class="col-md-6">
                <div style="background:#f8fafc;border-radius:8px;padding:16px;">
                    <div style="font-size:0.8rem;color:#94a3b8;font-weight:600;margin-bottom:8px;text-transform:uppercase;letter-spacing:1px;">Bill To</div>
                    <div style="font-weight:700;font-size:1rem;color:#1e293b;"><%= invoice.getGeneratedFor() != null ? invoice.getGeneratedFor() : "–" %></div>
                    <div style="color:#64748b;font-size:0.875rem;">Faculty Member, MSU</div>
                </div>
            </div>
            <div class="col-md-6">
                <div style="background:#f8fafc;border-radius:8px;padding:16px;">
                    <div style="font-size:0.8rem;color:#94a3b8;font-weight:600;margin-bottom:8px;text-transform:uppercase;letter-spacing:1px;">Invoice Info</div>
                    <div class="inv-row"><span style="color:#64748b;">Status</span> <span class="badge <%= "PAID".equalsIgnoreCase(invoice.getStatus()) ? "status-paid" : "status-pending" %>"><%= invoice.getStatus() %></span></div>
                    <div class="inv-row"><span style="color:#64748b;">Generated By</span> <span><%= invoice.getGeneratedBy() != null ? invoice.getGeneratedBy() : "System" %></span></div>
                </div>
            </div>
        </div>

        <!-- Invoice Items Table -->
        <table class="inv-table" style="width:100%;border-collapse:collapse;margin-bottom:24px;">
            <thead>
                <tr>
                    <th>Description</th>
                    <th style="text-align:center;">Quantity</th>
                    <th style="text-align:right;">Unit Price</th>
                    <th style="text-align:right;">Total</th>
                </tr>
            </thead>
            <tbody>
                <% if (invoice.getItems() != null && !invoice.getItems().isEmpty()) {
                    for (Invoice.InvoiceItem item : invoice.getItems()) { %>
                <tr>
                    <td><%= item.getDescription() %></td>
                    <td style="text-align:center;"><%= item.getQuantity() %></td>
                    <td style="text-align:right;">₹<%= String.format("%.2f", item.getUnitPrice()) %></td>
                    <td style="text-align:right;">₹<%= String.format("%.2f", item.getTotalPrice()) %></td>
                </tr>
                <% } } else { %>
                <tr><td colspan="4" style="text-align:center;color:#94a3b8;padding:20px;">No items</td></tr>
                <% } %>
                <tr style="background:#f8fafc;">
                    <td colspan="3" style="text-align:right;color:#64748b;padding:12px 16px;">Subtotal</td>
                    <td style="text-align:right;padding:12px 16px;">₹<%= String.format("%.2f", invoice.getSubtotal()) %></td>
                </tr>
                <tr style="background:#f8fafc;">
                    <td colspan="3" style="text-align:right;color:#64748b;padding:12px 16px;">GST / Tax (5%)</td>
                    <td style="text-align:right;padding:12px 16px;">₹<%= String.format("%.2f", invoice.getTax()) %></td>
                </tr>
                <tr class="inv-total-row">
                    <td colspan="3" style="text-align:right;padding:16px;color:#1a56db;font-size:1.05rem;">TOTAL DUE</td>
                    <td style="text-align:right;padding:16px;color:#1a56db;font-size:1.3rem;">₹<%= String.format("%.2f", invoice.getTotalAmount()) %></td>
                </tr>
            </tbody>
        </table>

        <!-- Footer Note -->
        <div style="background:#fef9c3;border:1px solid #fde68a;border-radius:8px;padding:14px;font-size:0.85rem;color:#854d0e;margin-bottom:20px;">
            <i class="fas fa-info-circle"></i> Payment to be made to the MSU Smart Mess office. Please reference Invoice ID <strong>#<%= invoice.getInvoiceId() %></strong>.
        </div>

        <!-- Signature Area -->
        <div style="display:flex;justify-content:space-between;margin-top:40px;padding-top:20px;border-top:1px solid #e2e8f0;">
            <div style="text-align:center;">
                <div style="width:150px;border-bottom:1px solid #94a3b8;margin-bottom:8px;height:40px;"></div>
                <div style="font-size:0.8rem;color:#94a3b8;">Faculty Signature</div>
            </div>
            <div style="text-align:center;">
                <div style="width:150px;border-bottom:1px solid #94a3b8;margin-bottom:8px;height:40px;"></div>
                <div style="font-size:0.8rem;color:#94a3b8;">Caterer / Hall Manager</div>
            </div>
            <div style="text-align:center;">
                <div style="width:150px;border-bottom:1px solid #94a3b8;margin-bottom:8px;height:40px;"></div>
                <div style="font-size:0.8rem;color:#94a3b8;">Authorized Signatory</div>
            </div>
        </div>

        <% } else { %>
        <div style="text-align:center;padding:60px;color:#94a3b8;">
            <i class="fas fa-exclamation-circle fa-3x"></i>
            <h3>Invoice Not Found</h3>
            <a href="${pageContext.request.contextPath}/faculty/invoices" class="btn btn-outline">Back to Invoices</a>
        </div>
        <% } %>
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
