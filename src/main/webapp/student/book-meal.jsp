<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.msu.smartmess.model.Menu" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book a Meal - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
</head>
<body>
<%
    String sUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (sUserName == null) sUserName = "Student";
    Menu selectedMenu = (Menu) request.getAttribute("selectedMenu");
    String preMenuId = request.getParameter("menuId");
    String errorMsg = request.getParameter("error");
    List<Menu> availableMenus = (List<Menu>) request.getAttribute("availableMenus");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/student/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/student/view-menu" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-book-open"></i> Menu</a></li>
        <li><a href="${pageContext.request.contextPath}/student/book-meal" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-plus-circle"></i> Book Meal</a></li>
        <li><a href="${pageContext.request.contextPath}/student/track-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-truck"></i> Track Orders</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar"><%= sUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem; font-weight:600;"><%= sUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-plus-circle" style="color:#22c55e;"></i> Book a Meal</h1>
            <p>Book a full meal or select a single dish from the menu.</p>
        </div>

        <% if (errorMsg != null) { %>
        <div class="alert alert-danger" style="background:#fee2e2;color:#dc2626;border:1px solid #fca5a5;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-exclamation-circle"></i>
            <% if ("booking_failed".equals(errorMsg)) { %>Booking failed. Please try again.<% } else { %><%= errorMsg %><% } %>
        </div>
        <% } %>

        <!-- Booking Mode Toggle -->
        <div style="display:flex;gap:12px;margin-bottom:24px;">
            <button type="button" id="btnFullMeal" onclick="switchMode('full')"
                class="btn btn-primary" style="flex:1;padding:14px;font-size:0.95rem;">
                <i class="fas fa-utensils"></i> Full Meal Booking
            </button>
            <button type="button" id="btnSingleItem" onclick="switchMode('single')"
                class="btn btn-outline" style="flex:1;padding:14px;font-size:0.95rem;">
                <i class="fas fa-drumstick-bite"></i> Single Dish Booking
            </button>
        </div>

        <div class="row g-3">
            <!-- Full Meal Booking Form -->
            <div class="col-md-7" id="fullMealSection">
                <div class="card">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-calendar-plus" style="color:#22c55e;"></i> Full Meal Booking</span>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/student/book-meal" method="post" id="bookMealForm">
                            <input type="hidden" name="bookingMode" value="full">
                            <% if (preMenuId != null && !preMenuId.isEmpty()) { %>
                            <input type="hidden" name="menuId" value="<%= preMenuId %>">
                            <% } %>

                            <div class="mb-3">
                                <label class="form-label">Select Mess / Hall <span style="color:#dc2626;">*</span></label>
                                <select class="form-select" name="hallId" id="hallIdSelect" required>
                                    <option value="">Choose a hall</option>
                                    <option value="hansa-mehta" <%= (selectedMenu != null && "hansa-mehta".equals(selectedMenu.getHallId())) ? "selected" : "" %>>Hansa Mehta Hall</option>
                                    <option value="kasturba-gandhi" <%= (selectedMenu != null && "kasturba-gandhi".equals(selectedMenu.getHallId())) ? "selected" : "" %>>Kasturba Gandhi Hall</option>
                                    <option value="pandita-gargi" <%= (selectedMenu != null && "pandita-gargi".equals(selectedMenu.getHallId())) ? "selected" : "" %>>Pandita Gargi Hall</option>
                                    <option value="sarojini-devi" <%= (selectedMenu != null && "sarojini-devi".equals(selectedMenu.getHallId())) ? "selected" : "" %>>Sarojini Devi Hall</option>
                                    <option value="central-canteen" <%= (selectedMenu != null && "central-canteen".equals(selectedMenu.getHallId())) ? "selected" : "" %>>Central Canteen</option>
                                </select>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label class="form-label">Date <span style="color:#dc2626;">*</span></label>
                                    <input type="date" class="form-control" name="date" id="mealDate"
                                           value="<%= selectedMenu != null && selectedMenu.getDate() != null ? selectedMenu.getDate() : "" %>" required>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Meal Type <span style="color:#dc2626;">*</span></label>
                                    <select class="form-select" name="mealType" required>
                                        <option value="">Select meal</option>
                                        <option value="BREAKFAST" <%= (selectedMenu != null && "BREAKFAST".equals(selectedMenu.getMealType())) ? "selected" : "" %>>Breakfast</option>
                                        <option value="LUNCH" <%= (selectedMenu != null && "LUNCH".equals(selectedMenu.getMealType())) ? "selected" : "" %>>Lunch</option>
                                        <option value="SNACKS" <%= (selectedMenu != null && "SNACKS".equals(selectedMenu.getMealType())) ? "selected" : "" %>>Snacks</option>
                                        <option value="DINNER" <%= (selectedMenu != null && "DINNER".equals(selectedMenu.getMealType())) ? "selected" : "" %>>Dinner</option>
                                    </select>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label">Special Instructions <span style="color:#94a3b8;">(optional)</span></label>
                                <textarea class="form-control" name="specialInstructions" rows="3"
                                          placeholder="Any dietary preferences or special notes..."></textarea>
                            </div>

                            <% if (selectedMenu != null) { %>
                            <div style="padding:14px;background:#f0f9ff;border:1px solid #bae6fd;border-radius:10px;margin-bottom:20px;">
                                <div style="font-weight:600;color:#0369a1;margin-bottom:8px;"><i class="fas fa-info-circle"></i> Selected Menu Details</div>
                                <div style="display:flex;justify-content:space-between;font-size:0.9rem;">
                                    <span><strong>Meal:</strong> <%= selectedMenu.getMealType() %></span>
                                    <span><strong>Hall:</strong> <%= selectedMenu.getHallId() %></span>
                                </div>
                            </div>
                            <% } %>

                            <div style="display:flex;gap:12px;margin-top:8px;">
                                <a href="${pageContext.request.contextPath}/student/view-menu" class="btn btn-outline" style="flex:1;">
                                    <i class="fas fa-arrow-left"></i> Back to Menu
                                </a>
                                <button type="submit" class="btn btn-primary" style="flex:2;" id="bookBtn">
                                    <i class="fas fa-check-circle"></i> Confirm Full Meal Booking
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Single Item Booking Form -->
            <div class="col-md-7" id="singleItemSection" style="display:none;">
                <div class="card">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-drumstick-bite" style="color:#f59e0b;"></i> Single Dish Booking</span>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/student/book-meal" method="post" id="bookSingleForm">
                            <input type="hidden" name="bookingMode" value="single">

                            <div class="mb-3">
                                <label class="form-label">Select Mess / Hall <span style="color:#dc2626;">*</span></label>
                                <select class="form-select" name="hallId" id="singleHallSelect" required onchange="loadMenuItems()">
                                    <option value="">Choose a hall</option>
                                    <option value="hansa-mehta">Hansa Mehta Hall</option>
                                    <option value="kasturba-gandhi">Kasturba Gandhi Hall</option>
                                    <option value="pandita-gargi">Pandita Gargi Hall</option>
                                    <option value="sarojini-devi">Sarojini Devi Hall</option>
                                    <option value="central-canteen">Central Canteen</option>
                                </select>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label class="form-label">Date <span style="color:#dc2626;">*</span></label>
                                    <input type="date" class="form-control" name="date" id="singleMealDate" required onchange="loadMenuItems()">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Meal Type <span style="color:#dc2626;">*</span></label>
                                    <select class="form-select" name="mealType" id="singleMealType" required onchange="loadMenuItems()">
                                        <option value="">Select meal</option>
                                        <option value="BREAKFAST">Breakfast</option>
                                        <option value="LUNCH">Lunch</option>
                                        <option value="SNACKS">Snacks</option>
                                        <option value="DINNER">Dinner</option>
                                    </select>
                                </div>
                            </div>

                            <!-- Dynamic Item Selection -->
                            <div id="itemSelectionArea" style="display:none; margin-bottom:20px;">
                                <label class="form-label">Select a Dish <span style="color:#dc2626;">*</span></label>
                                <div id="menuItemsList" style="display:grid;gap:10px;"></div>
                                <input type="hidden" name="selectedItemName" id="selectedItemName">
                                <input type="hidden" name="selectedItemPrice" id="selectedItemPrice">
                            </div>

                            <div id="noItemsMsg" style="display:none;padding:14px;background:#fef9c3;border:1px solid #fde047;border-radius:10px;margin-bottom:16px;color:#92400e;font-size:0.9rem;">
                                <i class="fas fa-info-circle"></i> No menu items found for the selected combination. Please try a different date or meal type.
                            </div>

                            <div id="loadingItems" style="display:none;text-align:center;padding:20px;color:#64748b;">
                                <i class="fas fa-spinner fa-spin"></i> Loading available dishes...
                            </div>

                            <div class="mb-3">
                                <label class="form-label">Special Instructions <span style="color:#94a3b8;">(optional)</span></label>
                                <textarea class="form-control" name="specialInstructions" rows="2"
                                          placeholder="Any dietary preferences or special notes..."></textarea>
                            </div>

                            <div style="display:flex;gap:12px;margin-top:8px;">
                                <a href="${pageContext.request.contextPath}/student/view-menu" class="btn btn-outline" style="flex:1;">
                                    <i class="fas fa-arrow-left"></i> Back
                                </a>
                                <button type="submit" class="btn btn-warning" style="flex:2;background:#f59e0b;color:#fff;border:none;" id="bookSingleBtn">
                                    <i class="fas fa-check-circle"></i> Confirm Single Dish Booking
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <!-- Info Panel (always visible) -->
            <div class="col-md-5">
                <div class="card" style="margin-bottom:16px;">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-clock" style="color:#d97706;"></i> Meal Timings</span>
                    </div>
                    <div class="card-body">
                        <ul style="list-style:none;padding:0;margin:0;">
                                    <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                <span><strong>Breakfast</strong></span><span style="color:#64748b;">7:00 - 9:00 AM (menu visible from 5:00 AM)</span>
                            </li>
                            <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                <span><strong>Lunch</strong></span><span style="color:#64748b;">12:00 - 2:00 PM (menu visible from 10:00 AM)</span>
                            </li>
                            <li style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid #f1f5f9;">
                                <span><strong>Snacks</strong></span><span style="color:#64748b;">4:30 - 6:00 PM (available all day)</span>
                            </li>
                            <li style="display:flex;justify-content:space-between;padding:10px 0;">
                                <span><strong>Dinner</strong></span><span style="color:#64748b;">7:30 - 9:30 PM (menu visible from 5:30 PM)</span>
                            </li>
                        </ul>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-lightbulb" style="color:#eab308;"></i> Quick Tips</span>
                    </div>
                    <div class="card-body">
                        <ul style="list-style:none;padding:0;margin:0;font-size:0.875rem;color:#64748b;">
                            <li style="padding:6px 0;"><i class="fas fa-check" style="color:#22c55e;margin-right:8px;"></i> Book at least 30 min before meal time</li>
                            <li style="padding:6px 0;"><i class="fas fa-check" style="color:#22c55e;margin-right:8px;"></i> Choose Single Dish to pick one item</li>
                            <li style="padding:6px 0;"><i class="fas fa-check" style="color:#22c55e;margin-right:8px;"></i> Cancellation allowed up to 1 hr before</li>
                            <li style="padding:6px 0;"><i class="fas fa-check" style="color:#22c55e;margin-right:8px;"></i> Track your order after booking</li>
                        </ul>
                        <a href="${pageContext.request.contextPath}/all-menus" class="btn btn-outline btn-full btn-sm" style="margin-top:16px;">
                            <i class="fas fa-eye"></i> View All Mess Menus
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<footer class="smart-footer">
    <p>&copy; 2026 MSU Smart Mess Portal</p>
</footer>

<!-- Payment Modal -->
<div id="paymentModal" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:9998;display:none;align-items:center;justify-content:center;">
    <div style="background:#fff;border-radius:20px;max-width:440px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);overflow:hidden;animation:slideUp 0.3s ease;">
        <div style="background:linear-gradient(135deg,#1a56db,#0284c7);color:#fff;padding:20px 24px;">
            <div style="display:flex;justify-content:space-between;align-items:center;">
                <div>
                    <h3 style="margin:0;font-size:1.1rem;font-weight:700;">Payment</h3>
                    <p style="margin:4px 0 0;font-size:0.8rem;opacity:0.85;">Secure payment via SmartMess</p>
                </div>
                <button onclick="closePaymentModal()" style="background:rgba(255,255,255,0.2);border:none;color:#fff;border-radius:50%;width:32px;height:32px;cursor:pointer;font-size:1rem;">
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
                    <label style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="this.querySelector('input').checked=true;selectPayMethod(this)">
                        <input type="radio" name="payMethod" value="upi" checked style="accent-color:#1a56db;">
                        <i class="fas fa-mobile-alt" style="color:#7c3aed;width:20px;text-align:center;"></i>
                        <span style="font-weight:500;">UPI (GPay / PhonePe / Paytm)</span>
                    </label>
                    <label style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="this.querySelector('input').checked=true;selectPayMethod(this)">
                        <input type="radio" name="payMethod" value="card" style="accent-color:#1a56db;">
                        <i class="fas fa-credit-card" style="color:#1a56db;width:20px;text-align:center;"></i>
                        <span style="font-weight:500;">Credit / Debit Card</span>
                    </label>
                    <label style="display:flex;align-items:center;gap:10px;padding:12px 14px;border:2px solid #e2e8f0;border-radius:10px;cursor:pointer;transition:all 0.2s;" onclick="this.querySelector('input').checked=true;selectPayMethod(this)">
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

<%@ include file="../includes/chatbot.jsp" %>

<script>
    var contextPath = '${pageContext.request.contextPath}';

    // Set today as default date and block past dates
    var today = new Date().toISOString().split('T')[0];
    var mealDateEl = document.getElementById('mealDate');
    var singleDateEl = document.getElementById('singleMealDate');
    mealDateEl.value = mealDateEl.value || today;
    mealDateEl.setAttribute('min', today);
    singleDateEl.value = today;
    singleDateEl.setAttribute('min', today);

    // Booking cutoff times (hour in 24h format)
    var CUTOFFS = { 'BREAKFAST': 5.0, 'LUNCH': 10.0, 'SNACKS': 0.0, 'DINNER': 17.5 };

    function isMealBookingAllowed(mealType, dateStr) {
        if (!mealType || !dateStr) return true;
        var selDate = new Date(dateStr + 'T00:00:00');
        var now = new Date();
        var todayStr = now.toISOString().split('T')[0];
        if (dateStr < todayStr) return false;
        if (dateStr > todayStr) return true;
        var cutoff = CUTOFFS[mealType.toUpperCase()];
        if (cutoff === undefined) return true;
        if (cutoff === 0.0) return true;
        var currentHour = now.getHours() + now.getMinutes() / 60;
        return currentHour >= cutoff;
    }

    function switchMode(mode) {
        var fullSection = document.getElementById('fullMealSection');
        var singleSection = document.getElementById('singleItemSection');
        var btnFull = document.getElementById('btnFullMeal');
        var btnSingle = document.getElementById('btnSingleItem');

        if (mode === 'full') {
            fullSection.style.display = 'block';
            singleSection.style.display = 'none';
            btnFull.className = 'btn btn-primary';
            btnFull.style.flex = '1'; btnFull.style.padding = '14px'; btnFull.style.fontSize = '0.95rem';
            btnSingle.className = 'btn btn-outline';
            btnSingle.style.flex = '1'; btnSingle.style.padding = '14px'; btnSingle.style.fontSize = '0.95rem';
        } else {
            fullSection.style.display = 'none';
            singleSection.style.display = 'block';
            btnFull.className = 'btn btn-outline';
            btnFull.style.flex = '1'; btnFull.style.padding = '14px'; btnFull.style.fontSize = '0.95rem';
            btnSingle.className = 'btn btn-primary';
            btnSingle.style.flex = '1'; btnSingle.style.padding = '14px'; btnSingle.style.fontSize = '0.95rem';
            btnSingle.style.background = '#f59e0b'; btnSingle.style.color = '#fff'; btnSingle.style.border = 'none';
        }
    }

    function loadMenuItems() {
        var hallId = document.getElementById('singleHallSelect').value;
        var date = document.getElementById('singleMealDate').value;
        var mealType = document.getElementById('singleMealType').value;

        var itemArea = document.getElementById('itemSelectionArea');
        var noMsg = document.getElementById('noItemsMsg');
        var loading = document.getElementById('loadingItems');
        var list = document.getElementById('menuItemsList');

        if (!hallId || !date || !mealType) {
            itemArea.style.display = 'none';
            noMsg.style.display = 'none';
            return;
        }

        loading.style.display = 'block';
        itemArea.style.display = 'none';
        noMsg.style.display = 'none';
        list.innerHTML = '';

        fetch(contextPath + '/student/menu-items?hallId=' + encodeURIComponent(hallId) +
              '&date=' + encodeURIComponent(date) +
              '&mealType=' + encodeURIComponent(mealType))
            .then(function(res) { return res.json(); })
            .then(function(items) {
                loading.style.display = 'none';
                if (!items || items.length === 0) {
                    showDummyItems(mealType);
                    return;
                }
                renderItems(items);
            })
            .catch(function() {
                loading.style.display = 'none';
                showDummyItems(mealType);
            });
    }

    var dummyItemsByMeal = {
        'BREAKFAST': [
            {name:'Idli Sambar', description:'Soft steamed idlis with sambar & coconut chutney', isVeg:true, price:40},
            {name:'Poha', description:'Flattened rice with veggies and peanuts', isVeg:true, price:30},
            {name:'Upma', description:'Semolina cooked with vegetables', isVeg:true, price:35},
            {name:'Bread & Butter', description:'Toast with butter & jam', isVeg:true, price:25},
            {name:'Boiled Eggs (2)', description:'Protein-rich boiled eggs', isVeg:false, price:20}
        ],
        'LUNCH': [
            {name:'Dal Rice', description:'Yellow dal with steamed rice', isVeg:true, price:60},
            {name:'Roti Sabzi', description:'2 rotis with seasonal vegetable curry', isVeg:true, price:50},
            {name:'Rajma Rice', description:'Red kidney beans curry with rice', isVeg:true, price:65},
            {name:'Paneer Butter Masala + Roti', description:'Cottage cheese in rich tomato gravy', isVeg:true, price:80},
            {name:'Chicken Curry + Rice', description:'Spiced chicken curry with steamed rice', isVeg:false, price:90}
        ],
        'SNACKS': [
            {name:'Samosa (2 pcs)', description:'Crispy potato-filled pastry', isVeg:true, price:20},
            {name:'Dhokla', description:'Steamed fermented chickpea cake', isVeg:true, price:25},
            {name:'Bread Pakora', description:'Bread slice dipped in besan batter & fried', isVeg:true, price:30},
            {name:'Masala Chai + Biscuits', description:'Spiced tea with biscuits', isVeg:true, price:15},
            {name:'Corn Chat', description:'Spicy sweet corn chat', isVeg:true, price:30}
        ],
        'DINNER': [
            {name:'Dal Tadka + Roti', description:'Tempered lentils with 2 wheat rotis', isVeg:true, price:55},
            {name:'Pav Bhaji', description:'Spiced mixed vegetable curry with pav', isVeg:true, price:60},
            {name:'Chole Bhature', description:'Chickpea curry with fried puffed bread', isVeg:true, price:70},
            {name:'Egg Curry + Rice', description:'Spiced egg curry with steamed rice', isVeg:false, price:70},
            {name:'Biryani (Veg)', description:'Aromatic basmati rice with mixed vegetables', isVeg:true, price:80}
        ]
    };

    function showDummyItems(mealType) {
        var items = dummyItemsByMeal[mealType] || [];
        if (items.length === 0) {
            document.getElementById('noItemsMsg').style.display = 'block';
            return;
        }
        renderItems(items);
    }

    function renderItems(items) {
        var list = document.getElementById('menuItemsList');
        list.innerHTML = '';
        document.getElementById('itemSelectionArea').style.display = 'block';
        document.getElementById('noItemsMsg').style.display = 'none';

        items.forEach(function(item, idx) {
            var card = document.createElement('div');
            card.className = 'item-card';
            card.id = 'itemCard_' + idx;
            card.style.cssText = 'border:2px solid #e2e8f0;border-radius:12px;padding:14px 16px;cursor:pointer;display:flex;justify-content:space-between;align-items:center;transition:all 0.2s;background:#fff;';
            card.innerHTML =
                '<div style="display:flex;align-items:center;gap:12px;">' +
                    '<div style="width:36px;height:36px;border-radius:8px;display:flex;align-items:center;justify-content:center;background:' + (item.isVeg ? '#dcfce7' : '#fee2e2') + ';">' +
                        '<i class="fas ' + (item.isVeg ? 'fa-leaf' : 'fa-drumstick-bite') + '" style="color:' + (item.isVeg ? '#16a34a' : '#dc2626') + ';font-size:0.85rem;"></i>' +
                    '</div>' +
                    '<div>' +
                        '<div style="font-weight:600;font-size:0.9rem;color:#1e293b;">' + escHtml(item.name) + '</div>' +
                        '<div style="font-size:0.78rem;color:#64748b;">' + escHtml(item.description || '') + '</div>' +
                    '</div>' +
                '</div>' +
                '<div style="text-align:right;">' +
                    '<div style="font-weight:700;color:#16a34a;font-size:1rem;">₹' + (item.price || '–') + '</div>' +
                    '<div style="font-size:0.75rem;color:#64748b;">' + (item.isVeg ? 'Veg' : 'Non-Veg') + '</div>' +
                '</div>';

            card.addEventListener('click', function() {
                document.querySelectorAll('.item-card').forEach(function(c) {
                    c.style.border = '2px solid #e2e8f0';
                    c.style.background = '#fff';
                });
                card.style.border = '2px solid #1a56db';
                card.style.background = '#eff6ff';
                document.getElementById('selectedItemName').value = item.name;
                document.getElementById('selectedItemPrice').value = item.price || 0;
            });

            list.appendChild(card);
        });
    }

    function escHtml(str) {
        return str.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
    }

    // Payment Modal
    var pendingForm = null;
    function openPaymentModal(form, amount) {
        pendingForm = form;
        document.getElementById('payAmtDisplay').textContent = '₹' + (amount || '0.00');
        var modal = document.getElementById('paymentModal');
        modal.style.display = 'flex';
    }

    function closePaymentModal() {
        document.getElementById('paymentModal').style.display = 'none';
        // Submit form anyway (Pay Later)
        if (pendingForm) {
            pendingForm.submit();
            pendingForm = null;
        }
    }

    function selectPayMethod(el) {
        document.querySelectorAll('[name="payMethod"]').forEach(function(r) {
            r.closest('label').style.borderColor = '#e2e8f0';
            r.closest('label').style.background = '#fff';
        });
        el.style.borderColor = '#1a56db';
        el.style.background = '#eff6ff';
        var val = el.querySelector('input').value;
        document.getElementById('upiField').style.display = (val === 'upi') ? 'block' : 'none';
    }

    function processPayment() {
        var btn = document.getElementById('payNowBtn');
        btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
        btn.disabled = true;
        // Simulate payment processing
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
        }, 2000);
    }

    // Intercept form submissions to show payment modal
    document.getElementById('bookMealForm').addEventListener('submit', function(e) {
        var mealSel = this.querySelector('[name="mealType"]');
        var dateSel = this.querySelector('[name="date"]');
        if (mealSel && dateSel && !isMealBookingAllowed(mealSel.value, dateSel.value)) {
            e.preventDefault();
            alert('Booking for ' + mealSel.value + ' is closed for today. Please select a future date or a different meal.');
            return;
        }
        e.preventDefault();
        openPaymentModal(this, '50.00');
    });

    document.getElementById('bookSingleForm').addEventListener('submit', function(e) {
        var selected = document.getElementById('selectedItemName').value;
        if (!selected) {
            e.preventDefault();
            alert('Please select a dish first!');
            return;
        }
        var mealSel = this.querySelector('[name="mealType"]');
        var dateSel = this.querySelector('[name="date"]');
        if (mealSel && dateSel && !isMealBookingAllowed(mealSel.value, dateSel.value)) {
            e.preventDefault();
            alert('Booking for ' + mealSel.value + ' is closed for today. Please select a future date or a different meal.');
            return;
        }
        e.preventDefault();
        var price = document.getElementById('selectedItemPrice').value || '0';
        openPaymentModal(this, parseFloat(price).toFixed(2));
    });

    // Select first payment method on load
    var firstPayLabel = document.querySelector('[name="payMethod"]').closest('label');
    if (firstPayLabel) selectPayMethod(firstPayLabel);

    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>

