<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Invoice" %>
<%@ page import="com.msu.smartmess.model.Faculty" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Faculty Dashboard - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String fUserName = (String) request.getAttribute("userName");
    if (fUserName == null) fUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (fUserName == null) fUserName = "Faculty Member";
    List<Invoice> invoices = (List<Invoice>) request.getAttribute("invoices");
    Double pendingAmount = (Double) request.getAttribute("pendingAmount");
    if (pendingAmount == null) pendingAmount = 0.0;
    String messageParam = request.getParameter("message");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/faculty/dashboard"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/view-menu"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-book-open"></i> View Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/book-meal"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-plus-circle"></i> Book Meal</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/invoices"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-file-invoice"></i> Invoices</a></li>
        <li><a href="${pageContext.request.contextPath}/faculty/generate-report"
               style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;transition:all 0.2s;"
               onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'"
               onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-chart-bar"></i> Reports</a></li>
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
            <h1>Welcome, <%= fUserName %>!</h1>
            <p>Manage your meal bookings, guest refreshments, and view your invoices.</p>
        </div>
        <% if ("self_booking_confirmed".equals(messageParam)) { %>
        <div style="background:#dcfce7;color:#166534;border:1px solid #bbf7d0;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle fa-lg"></i>
            <span><strong>Your personal meal booking is confirmed.</strong> Check your dashboard below for delivery tracking.</span>
        </div>
        <% } %>

        <% Faculty facultyProfile = (Faculty) request.getAttribute("facultyProfile"); %>
        <% if (facultyProfile != null) { %>
        <div class="card" style="margin-bottom:24px;">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-user-graduate" style="color:#0f766e;"></i> Your Profile</span>
            </div>
            <div class="card-body" style="display:flex;flex-wrap:wrap;gap:20px;">
                <div style="min-width:200px;">
                    <strong>Name</strong>
                    <div><%= facultyProfile.getName() %></div>
                </div>
                <div style="min-width:200px;">
                    <strong>Email</strong>
                    <div><%= facultyProfile.getEmail() %></div>
                </div>
                <div style="min-width:200px;">
                    <strong>Designation</strong>
                    <div><%= facultyProfile.getDesignation() != null ? facultyProfile.getDesignation() : "N/A" %></div>
                </div>
                <div style="min-width:200px;">
                    <strong>Department</strong>
                    <div><%= facultyProfile.getDepartmentId() != null ? facultyProfile.getDepartmentId() : "N/A" %></div>
                </div>
            </div>
        </div>
        <% } %>

        <!-- Stats -->
        <div class="row g-3" style="margin-bottom:24px;">
            <div class="col-md-6">
                <div class="stat-card">
                    <div class="stat-number"><%= invoices != null ? invoices.size() : 0 %></div>
                    <p class="stat-label">Total Invoices</p>
                    <i class="fas fa-file-invoice stat-icon"></i>
                </div>
            </div>
            <div class="col-md-6">
                <div class="stat-card">
                    <div class="stat-number">₹<%= String.format("%.2f", pendingAmount) %></div>
                    <p class="stat-label">Pending Payments</p>
                    <i class="fas fa-money-bill-wave stat-icon"></i>
                </div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="card" style="margin-bottom:24px;">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-bolt" style="color:#d97706;"></i> Quick Actions</span>
            </div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-4">
                        <a href="#self-booking-section" class="btn btn-primary btn-full" style="padding:16px;font-size:0.9rem;">
                            <i class="fas fa-user"></i> Book Meal for Myself
                        </a>
                    </div>
                    <div class="col-md-4">
                        <a href="#guest-refreshment-section" class="btn btn-primary btn-full" style="padding:16px;font-size:0.9rem;border:none;">
                            <i class="fas fa-mug-hot"></i> Book Guest Refreshments
                        </a>
                    </div>
                    <div class="col-md-4">
                        <a href="${pageContext.request.contextPath}/faculty/generate-report" class="btn btn-outline btn-full" style="padding:16px;font-size:0.9rem;">
                            <i class="fas fa-file-export"></i> Generate Monthly Report
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <!-- ===== SELF BOOKING SECTION ===== -->
        <div id="self-booking-section" style="margin-bottom:24px;">
            <div class="row g-3">
                <div class="col-md-7">
                    <div class="card">
                        <div class="card-header">
                            <span class="card-title">
                                <i class="fas fa-user-circle" style="color:#1a56db;"></i> Book Meal for Myself
                            </span>
                            <span class="badge" style="background:#e8f0fe;color:#1a56db;font-size:0.75rem;padding:4px 10px;border-radius:20px;">Personal</span>
                        </div>
                        <div class="card-body">
                            <p style="font-size:0.875rem;color:#64748b;margin-bottom:16px;">
                                Order a meal directly for yourself. The cost will be charged to your account.
                            </p>
                            <form action="${pageContext.request.contextPath}/faculty/book-refreshment" method="post">
                                <input type="hidden" name="bookingFor" value="SELF">

                                <div class="mb-3">
                                    <label class="form-label">Select Mess / Hall <span style="color:#dc2626;">*</span></label>
                                    <select class="form-select" name="hallId" required>
                                        <option value="">Choose a mess</option>
                                        <option value="hansa-mehta">Hansa Mehta Hall</option>
                                        <option value="kasturba-gandhi">Kasturba Gandhi Hall</option>
                                        <option value="pandita-gargi">Pandita Gargi Hall</option>
                                        <option value="sarojini-devi">Sarojini Devi Hall</option>
                                        <option value="central-canteen">Central Canteen</option>
                                    </select>
                                </div>

                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Date <span style="color:#dc2626;">*</span></label>
                                        <input type="date" class="form-control" name="date" id="selfBookingDate" required />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Meal Type <span style="color:#dc2626;">*</span></label>
                                        <select class="form-select" name="mealType" required>
                                            <option value="">Select meal</option>
                                            <option value="<%= Constants.MEAL_BREAKFAST %>">Breakfast</option>
                                            <option value="<%= Constants.MEAL_LUNCH %>">Lunch</option>
                                            <option value="<%= Constants.MEAL_SNACKS %>">Snacks / High Tea</option>
                                            <option value="<%= Constants.MEAL_DINNER %>">Dinner</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="mt-3">
                                    <label class="form-label">Special Instructions <span style="color:#94a3b8;">(optional)</span></label>
                                    <textarea class="form-control" name="instructions" rows="2"
                                              placeholder="Any dietary preferences or special notes..."></textarea>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mt-4">
                                    <small class="text-muted">No invoice is generated for personal bookings.</small>
                                    <div class="d-flex gap-2">
                                        <button type="button" class="btn btn-outline btn-sm"
                                                onclick="viewMenuFromFacultyBooking(this.form)">
                                            <i class="fas fa-book-open"></i> View Menu
                                        </button>
                                        <button type="submit" class="btn btn-primary btn-sm">
                                            <i class="fas fa-check-circle"></i> Book for Myself
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <div class="col-md-5">
                    <div class="card" style="height:100%;">
                        <div class="card-header">
                            <span class="card-title"><i class="fas fa-info-circle" style="color:#0ea5e9;"></i> Meal Charges</span>
                        </div>
                        <div class="card-body">
                            <ul style="list-style:none;padding:0;margin:0;font-size:0.875rem;">
                                <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                    <span>Breakfast</span><span style="font-weight:600;color:#1a56db;">Rs.50</span>
                                </li>
                                <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                    <span>Lunch</span><span style="font-weight:600;color:#1a56db;">Rs.80</span>
                                </li>
                                <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                    <span>Snacks / High Tea</span><span style="font-weight:600;color:#1a56db;">Rs.40</span>
                                </li>
                                <li style="display:flex;justify-content:space-between;padding:10px 0;">
                                    <span>Dinner</span><span style="font-weight:600;color:#1a56db;">Rs.90</span>
                                </li>
                            </ul>
                            <div style="margin-top:16px;padding:10px;background:#f0f9ff;border-radius:8px;font-size:0.8rem;color:#0369a1;">
                                <i class="fas fa-info-circle"></i> 5% service charge applies. Invoice generated at end of month.
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- ===== GUEST REFRESHMENT SECTION ===== -->
        <div id="guest-refreshment-section" style="margin-bottom:24px;">
            <div class="row g-3">
                <div class="col-md-7">
                    <div class="card">
                        <div class="card-header">
                            <span class="card-title">
                                <i class="fas fa-mug-hot" style="color:#22c55e;"></i> Guest Refreshment Booking
                            </span>
                            <span class="badge" style="background:#dcfce7;color:#15803d;font-size:0.75rem;padding:4px 10px;border-radius:20px;">For Guests</span>
                        </div>
                        <div class="card-body">
                            <p style="font-size:0.875rem;color:#64748b;margin-bottom:16px;">
                                Order refreshments for visitors, seminar guests, or departmental meetings.
                            </p>
                            <form action="${pageContext.request.contextPath}/faculty/book-refreshment" method="post">
                                <input type="hidden" name="bookingFor" value="GUEST">

                                <div class="mb-3">
                                    <label class="form-label">Booking Type</label>
                                    <select class="form-select" name="bookingMode">
                                        <option value="full">Full Guest Refreshment</option>
                                        <option value="single">Single Guest Item</option>
                                    </select>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Select Mess / Hall <span style="color:#dc2626;">*</span></label>
                                    <select class="form-select" name="hallId" required>
                                        <option value="">Choose a mess</option>
                                        <option value="hansa-mehta">Hansa Mehta Hall</option>
                                        <option value="kasturba-gandhi">Kasturba Gandhi Hall</option>
                                        <option value="pandita-gargi">Pandita Gargi Hall</option>
                                        <option value="sarojini-devi">Sarojini Devi Hall</option>
                                        <option value="central-canteen">Central Canteen</option>
                                    </select>
                                </div>

                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Date <span style="color:#dc2626;">*</span></label>
                                        <input type="date" class="form-control" name="date" required />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Meal Type <span style="color:#dc2626;">*</span></label>
                                        <select class="form-select" name="mealType" required>
                                            <option value="">Select meal</option>
                                            <option value="<%= Constants.MEAL_BREAKFAST %>">Breakfast</option>
                                            <option value="<%= Constants.MEAL_LUNCH %>">Lunch</option>
                                            <option value="<%= Constants.MEAL_SNACKS %>">Snacks / High Tea</option>
                                            <option value="<%= Constants.MEAL_DINNER %>">Dinner</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="row g-3" style="margin-top:12px;">
                                    <div class="col-md-4">
                                        <label class="form-label">Total Guests <span style="color:#dc2626;">*</span></label>
                                        <input type="number" min="1" class="form-control" name="guestCount" placeholder="e.g. 10" required />
                                    </div>
                                    <div class="col-md-8">
                                        <label class="form-label">Reference / Occasion</label>
                                        <input type="text" class="form-control" name="occasion"
                                               placeholder="e.g. Department seminar, viva, meeting" />
                                    </div>
                                </div>

                                <div class="mt-3">
                                    <label class="form-label">Guest Details</label>
                                    <textarea class="form-control" name="guestDetails" rows="2"
                                              placeholder="Names, designation, organization, dietary preferences..."></textarea>
                                </div>

                                <div class="row g-3 mt-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Single Item Name</label>
                                        <input type="text" class="form-control" name="selectedItemName"
                                               placeholder="e.g. Dal Fry, Paneer Tikka" />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Single Item Price (₹)</label>
                                        <input type="number" min="0" step="0.01" class="form-control" name="selectedItemPrice"
                                               placeholder="e.g. 80" />
                                    </div>
                                </div>

                                <div class="mt-3">
                                    <label class="form-label">Special Instructions</label>
                                    <textarea class="form-control" name="instructions" rows="2"
                                              placeholder="Timing, serving area, any special notes for caterer..."></textarea>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mt-4">
                                    <small class="text-muted">Invoice generated under your name, linked to department.</small>
                                    <div class="d-flex gap-2">
                                        <button type="button" class="btn btn-outline btn-sm"
                                                onclick="viewMenuFromFacultyBooking(this.form)">
                                            <i class="fas fa-book-open"></i> View Menu
                                        </button>
                                        <button type="submit" class="btn btn-primary btn-sm" style="background:#2563eb;border:none;">
                                            <i class="fas fa-check-circle"></i> Book Guest Refreshment
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Tracking panel -->
                <div class="col-md-5">
                    <div class="card">
                        <div class="card-header">
                            <span class="card-title"><i class="fas fa-route" style="color:#0ea5e9;"></i> Order Status Guide</span>
                        </div>
                        <div class="card-body">
                            <p class="text-muted" style="font-size:0.9rem;">Track the status of your orders under Invoices.</p>
                            <ul class="list-group list-group-flush mb-3">
                                <li class="list-group-item d-flex justify-content-between align-items-center border-0 px-0 py-2">
                                    <div>
                                        <span class="badge status-pending">PENDING</span>
                                        <span class="ms-2 text-muted" style="font-size:0.85rem;">Awaiting confirmation</span>
                                    </div>
                                </li>
                                <li class="list-group-item d-flex justify-content-between align-items-center border-0 px-0 py-2">
                                    <div>
                                        <span class="badge status-ready">PREPARING</span>
                                        <span class="ms-2 text-muted" style="font-size:0.85rem;">Being prepared in kitchen</span>
                                    </div>
                                </li>
                                <li class="list-group-item d-flex justify-content-between align-items-center border-0 px-0 py-2">
                                    <div>
                                        <span class="badge status-paid">DELIVERED</span>
                                        <span class="ms-2 text-muted" style="font-size:0.85rem;">Served, invoice ready</span>
                                    </div>
                                </li>
                            </ul>
                            <a href="${pageContext.request.contextPath}/faculty/invoices" class="btn btn-outline btn-full">
                                <i class="fas fa-receipt"></i> View Invoices &amp; Tracking
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recent Invoices -->
        <div class="card">
            <div class="card-header">
                <span class="card-title"><i class="fas fa-file-invoice-dollar" style="color:#1a56db;"></i> Recent Invoices</span>
                <a href="${pageContext.request.contextPath}/faculty/invoices" class="btn btn-outline btn-sm">View All</a>
            </div>
            <div class="card-body" style="padding:0;">
                <% if (invoices != null && !invoices.isEmpty()) { %>
                <div style="overflow-x:auto;">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Invoice ID</th>
                                <th>Date</th>
                                <th>Type</th>
                                <th>Amount</th>
                                <th>Status</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Invoice inv : invoices) { %>
                            <tr>
                                <td style="font-weight:600;color:#64748b;font-size:0.8rem;">
                                    #<%= inv.getInvoiceId().length() > 8 ? inv.getInvoiceId().substring(0,8) : inv.getInvoiceId() %>
                                </td>
                                <td><%= inv.getInvoiceDate() %></td>
                                <td>
                                    <span class="badge" style="background:#e8f0fe;color:#1a56db;font-size:0.7rem;padding:3px 8px;border-radius:20px;">
                                        <%= inv.getGeneratedFor() != null && inv.getGeneratedFor().contains("Guest") ? "Guest" : "Personal" %>
                                    </span>
                                </td>
                                <td><strong>₹<%= String.format("%.2f", inv.getTotalAmount()) %></strong></td>
                                <td>
                                    <span class="badge <%= "PAID".equalsIgnoreCase(inv.getStatus()) ? "status-paid" : "status-pending" %>">
                                        <%= inv.getStatus() %>
                                    </span>
                                </td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/faculty/invoice-details?id=<%= inv.getInvoiceId() %>"
                                       class="btn btn-outline btn-sm"><i class="fas fa-download"></i> PDF</a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
                <% } else { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-check-circle" style="color:#16a34a;"></i></div>
                    <h3>No Pending Invoices</h3>
                    <p>You're all caught up! No pending invoices found.</p>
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

<!-- Payment Modal (same as student page) -->
<div id="paymentModal" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:9998;align-items:center;justify-content:center;">
    <div style="background:#fff;border-radius:20px;max-width:440px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);overflow:hidden;animation:slideUp 0.3s ease;">
        <div style="background:linear-gradient(135deg,#1a56db,#0284c7);color:#fff;padding:20px 24px;">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div>
                    <h3 style="margin:0;font-size:1.1rem;font-weight:700;">Payment</h3>
                    <p style="margin:4px 0 0;font-size:0.8rem;opacity:0.85;">Secure payment via SmartMess</p>
                </div>
                <button onclick="closePaymentModal()" style="background:rgba(255,255,255,0.2);border:none;color:#fff;border-radius:50%;width:32px;height:32px;cursor:pointer;font-size:1rem;display:flex;align-items:center;justify-content:center;">
                    <i class="fas fa-times"></i>
                </button>
            </div>
        </div>
        <div style="padding:24px;">
            <div id="paymentAmount" style="text-align:center;margin-bottom:20px;">
                <span style="font-size:0.85rem;color:#64748b;">Amount to Pay</span>
                <div style="font-size:2rem;font-weight:800;color:#1a56db;" id="payAmtDisplay">₹0.00</div>
            </div>

            <div style="margin-bottom:16px;">
                <label style="font-size:0.85rem;font-weight:600;color:#374151;display:block;margin-bottom:8px;">Payment Method</label>
                <div style="display:flex;flex-direction:column;gap:8px;">
                    <label class="pay-method-label" style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="selectPayMethod(this)">
                        <input type="radio" name="payMethod" value="upi" checked style="accent-color:#1a56db;">
                        <i class="fas fa-mobile-alt" style="color:#7c3aed;width:20px;text-align:center;"></i>
                        <span style="font-weight:500;">UPI (GPay / PhonePe / Paytm)</span>
                    </label>
                    <label class="pay-method-label" style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="selectPayMethod(this)">
                        <input type="radio" name="payMethod" value="card" style="accent-color:#1a56db;">
                        <i class="fas fa-credit-card" style="color:#1a56db;width:20px;text-align:center;"></i>
                        <span style="font-weight:500;">Credit / Debit Card</span>
                    </label>
                    <label class="pay-method-label" style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="selectPayMethod(this)">
                        <input type="radio" name="payMethod" value="netbanking" style="accent-color:#1a56db;">
                        <i class="fas fa-university" style="color:#0ea5e9;width:20px;text-align:center;"></i>
                        <span style="font-weight:500;">Net Banking</span>
                    </label>
                </div>
            </div>

            <div id="upiField" style="margin-bottom:16px;">
                <label style="font-size:0.85rem;font-weight:600;color:#374151;display:block;margin-bottom:6px;">UPI ID</label>
                <input type="text" id="upiId" placeholder="yourname@upi" style="width:100%;padding:10px 14px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:0.9rem;">
            </div>

            <div style="display:flex;gap:10px;">
                <button onclick="closePaymentModal()" style="flex:1;padding:12px;border:2px solid #e2e8f0;border-radius:10px;background:#fff;cursor:pointer;font-weight:600;font-size:0.9rem;color:#64748b;">
                    Pay Later
                </button>
                <button onclick="processPayment()" id="payNowBtn" style="flex:2;padding:12px;border:none;border-radius:10px;background:linear-gradient(135deg,#1d4ed8,#2563eb);color:#fff;cursor:pointer;font-weight:700;font-size:0.95rem;box-shadow:0 4px 12px rgba(29,78,216,0.3);">
                    <i class="fas fa-lock"></i> Pay Now
                </button>
            </div>
            <p style="text-align:center;font-size:0.75rem;color:#94a3b8;margin-top:12px;">
                <i class="fas fa-shield-alt"></i> 100% Secure Payment. Powered by SmartMess.
            </p>
        </div>
    </div>
</div>

<script>
    // Set today's date as default for self-booking
    document.getElementById('selfBookingDate').value = new Date().toISOString().split('T')[0];
    document.getElementById('selfBookingDate').setAttribute('min', new Date().toISOString().split('T')[0]);

    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function () {
        document.body.style.opacity = '1';
        var cards = document.querySelectorAll('.stat-card');
        cards.forEach(function (c, i) {
            c.style.opacity = '0';
            c.style.transform = 'translateY(20px)';
            c.style.transition = 'all 0.4s ease';
            setTimeout(function () { c.style.opacity = '1'; c.style.transform = 'translateY(0)'; }, 100 + i * 100);
        });
        
        // Init payment method UI
        var firstPay = document.querySelector('.pay-method-label');
        if (firstPay) selectPayMethod(firstPay);
    };

    var MEAL_PRICES = {
        'BREAKFAST': 50,
        'LUNCH': 80,
        'SNACKS': 40,
        'DINNER': 90
    };

    var pendingForm = null;

    function openPaymentModal(form, amount) {
        pendingForm = form;
        document.getElementById('payAmtDisplay').textContent = '₹' + parseFloat(amount).toFixed(2);
        document.getElementById('paymentModal').style.display = 'flex';
    }

    function closePaymentModal() {
        document.getElementById('paymentModal').style.display = 'none';
        if (pendingForm) {
            pendingForm.submit();
            pendingForm = null;
        }
    }

    function selectPayMethod(el) {
        document.querySelectorAll('.pay-method-label').forEach(function(l) {
            l.style.borderColor = '#e2e8f0';
            l.style.background = '#fff';
        });
        el.style.borderColor = '#1a56db';
        el.style.background = '#eff6ff';
        var radio = el.querySelector('input[type="radio"]');
        if (radio) radio.checked = true;
        
        var val = radio ? radio.value : '';
        document.getElementById('upiField').style.display = (val === 'upi') ? 'block' : 'none';
    }

    function processPayment() {
        var btn = document.getElementById('payNowBtn');
        btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
        btn.disabled = true;
        
        setTimeout(function() {
            btn.innerHTML = '<i class="fas fa-check-circle"></i> Payment Successful!';
            btn.style.background = 'linear-gradient(135deg,#2563eb,#1d4ed8)';
            setTimeout(function() {
                document.getElementById('paymentModal').style.display = 'none';
                if (pendingForm) {
                    pendingForm.submit();
                    pendingForm = null;
                }
            }, 1000);
        }, 1500);
    }

    // Intercept Self Booking Form
    document.querySelector('#self-booking-section form').addEventListener('submit', function(e) {
        e.preventDefault();
        var mealType = (this.querySelector('[name="mealType"]') || {}).value;
        var amount = MEAL_PRICES[mealType] || 0;
        openPaymentModal(this, amount);
    });

    function viewMenuFromFacultyBooking(form) {
        if (!form) return;
        var hallId = (form.querySelector('[name="hallId"]') || {}).value || 'ALL';
        var date = (form.querySelector('[name="date"]') || {}).value || '';
        var url = '<%= request.getContextPath() %>/faculty/view-menu?hallId=' + encodeURIComponent(hallId);
        if (date) url += '&date=' + encodeURIComponent(date);
        window.location.href = url;
    }
</script>
</body>
</html>