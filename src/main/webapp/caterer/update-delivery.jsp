<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.msu.smartmess.model.Delivery" %>
<%@ page import="com.msu.smartmess.util.Constants" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Update Delivery - MSU Smart Mess</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <style>
        #catererMap { height: 280px; border-radius: 12px; border: 1px solid #e2e8f0; }
        .delivery-card { border-left: 4px solid #16a34a; }
    </style>
</head>
<body>
<%
    String cUserName = (String) session.getAttribute(Constants.SESSION_USER_NAME);
    if (cUserName == null) cUserName = "Caterer";
    String hallId = (String) request.getAttribute("hallId");
    if (hallId == null) hallId = "hansa-mehta";
    List<Delivery> deliveries = (List<Delivery>) request.getAttribute("deliveries");
    String msgParam = request.getParameter("message");
%>

<!-- Navbar -->
<nav class="smart-navbar">
    <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
        <i class="fas fa-utensils"></i> MSU Smart Mess <span class="brand-dot"></span>
    </a>
    <ul style="list-style:none;margin:0 auto 0 28px;padding:0;display:flex;align-items:center;gap:4px;">
        <li><a href="${pageContext.request.contextPath}/caterer/dashboard" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/view-bookings" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#64748b;font-weight:500;font-size:0.875rem;border-radius:8px;text-decoration:none;" onmouseover="this.style.color='#1a56db';this.style.background='#e8f0fe'" onmouseout="this.style.color='#64748b';this.style.background='transparent'"><i class="fas fa-clipboard-list"></i> Bookings</a></li>
        <li><a href="${pageContext.request.contextPath}/caterer/update-delivery" style="display:flex;align-items:center;gap:6px;padding:8px 14px;color:#1a56db;background:#e8f0fe;font-weight:600;font-size:0.875rem;border-radius:8px;text-decoration:none;"><i class="fas fa-truck"></i> Update Delivery</a></li>
    </ul>
    <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
        <span class="badge" style="background:#dcfce7;color:#16a34a;font-size:0.75rem;padding:6px 12px;">CATERER</span>
        <a href="#" class="nav-user-btn">
            <div class="nav-avatar" style="background:#16a34a;"><%= cUserName.substring(0,1).toUpperCase() %></div>
            <span style="font-size:0.875rem; font-weight:600;"><%= cUserName %></span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</nav>

<div style="padding-top:64px; min-height:100vh;">
    <div class="main-content">
        <div class="page-header">
            <h1><i class="fas fa-truck" style="color:#16a34a;"></i> Update Delivery Status</h1>
            <p>Update location and delivery status for orders in <strong><%= hallId %></strong>. Faculty members can see this tracking in real time.</p>
        </div>

        <% if ("updated".equals(msgParam)) { %>
        <div style="background:#dcfce7;color:#16a34a;border:1px solid #86efac;border-radius:10px;padding:14px 18px;margin-bottom:20px;display:flex;align-items:center;gap:10px;">
            <i class="fas fa-check-circle"></i> Delivery status updated successfully!
        </div>
        <% } %>

        <div class="row g-3">
            <!-- Location Updater -->
            <div class="col-md-5">
                <div class="card" style="position:sticky;top:80px;">
                    <div class="card-header">
                        <span class="card-title"><i class="fas fa-map-marker-alt" style="color:#dc2626;"></i> Live Location Tracker</span>
                    </div>
                    <div class="card-body">
                        <div id="catererMap"></div>
                        <div style="margin-top:12px;">
                            <div style="display:flex;gap:8px;margin-bottom:8px;">
                                <div style="flex:1;">
                                    <label class="form-label" style="font-size:0.8rem;">Latitude</label>
                                    <input type="text" class="form-control" id="latInput" value="22.3072" placeholder="Latitude" style="font-size:0.85rem;">
                                </div>
                                <div style="flex:1;">
                                    <label class="form-label" style="font-size:0.8rem;">Longitude</label>
                                    <input type="text" class="form-control" id="lngInput" value="73.1812" placeholder="Longitude" style="font-size:0.85rem;">
                                </div>
                            </div>
                            <button type="button" onclick="useMyLocation()" class="btn btn-outline btn-full btn-sm" style="margin-bottom:8px;">
                                <i class="fas fa-crosshairs"></i> Use My Current Location
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Delivery List -->
            <div class="col-md-7">
                <% if (deliveries != null && !deliveries.isEmpty()) {
                    for (Delivery d : deliveries) { %>
                <div class="card delivery-card" style="margin-bottom:16px;">
                    <div class="card-header">
                        <span class="card-title">Delivery <span style="color:#64748b;font-weight:400;">#<%= d.getDeliveryId().length() > 10 ? d.getDeliveryId().substring(0,10) : d.getDeliveryId() %></span></span>
                        <span class="badge status-<%= d.getStatus().toLowerCase().replace("_","-") %>"><%= d.getStatus() %></span>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/caterer/update-delivery" method="post">
                            <input type="hidden" name="deliveryId" value="<%= d.getDeliveryId() %>">

                            <div class="row g-2 mb-2">
                                <div class="col-md-6">
                                    <label class="form-label" style="font-size:0.8rem;">Update Status</label>
                                    <select name="status" class="form-select" style="font-size:0.875rem;">
                                        <option value="PENDING" <%= "PENDING".equals(d.getStatus()) ? "selected" : "" %>>⏳ Pending</option>
                                        <option value="PREPARING" <%= "PREPARING".equals(d.getStatus()) ? "selected" : "" %>>👨‍🍳 Preparing</option>
                                        <option value="READY" <%= "READY".equals(d.getStatus()) ? "selected" : "" %>>🍽️ Ready</option>
                                        <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equals(d.getStatus()) ? "selected" : "" %>>🚚 Out for Delivery</option>
                                        <option value="DELIVERED" <%= "DELIVERED".equals(d.getStatus()) ? "selected" : "" %>>✔️ Delivered</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label" style="font-size:0.8rem;">Location Note</label>
                                    <input type="text" name="notes" class="form-control" style="font-size:0.875rem;"
                                           value="<%= d.getNotes() != null ? d.getNotes() : "" %>"
                                           placeholder="e.g. Near gate 2, 5 min away">
                                </div>
                            </div>

                            <div style="display:flex;gap:8px;">
                                <input type="hidden" name="lat" id="lat-<%= d.getDeliveryId().replaceAll("[^a-zA-Z0-9]","") %>"
                                       value="<%= d.getCurrentLocationLat() != null ? d.getCurrentLocationLat() : "22.3072" %>">
                                <input type="hidden" name="lng" id="lng-<%= d.getDeliveryId().replaceAll("[^a-zA-Z0-9]","") %>"
                                       value="<%= d.getCurrentLocationLng() != null ? d.getCurrentLocationLng() : "73.1812" %>">
                                <button type="button" class="btn btn-outline btn-sm"
                                        onclick="copyLocation('<%= d.getDeliveryId().replaceAll("[^a-zA-Z0-9]","") %>')">
                                    <i class="fas fa-map-marker-alt"></i> Use Tracked Location
                                </button>
                                <button type="submit" class="btn btn-primary btn-sm">
                                    <i class="fas fa-save"></i> Update
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
                <% } } else { %>
                <div class="empty-state">
                    <div class="empty-icon"><i class="fas fa-truck"></i></div>
                    <h3>No Deliveries Yet</h3>
                    <p>Deliveries appear here once students/faculty place orders for your hall.</p>
                    <a href="${pageContext.request.contextPath}/caterer/view-bookings" class="btn btn-outline"><i class="fas fa-clipboard-list"></i> View Bookings</a>
                </div>
                <% } %>
            </div>
        </div>
    </div>
</div>

<footer class="smart-footer"><p>&copy; 2026 MSU Smart Mess Portal</p></footer>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
    var map = L.map('catererMap').setView([22.3072, 73.1812], 16);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
    }).addTo(map);

    var marker = L.marker([22.3072, 73.1812], {draggable: true}).addTo(map);
    marker.bindPopup('Drag me to update location').openPopup();

    marker.on('dragend', function() {
        var pos = marker.getLatLng();
        document.getElementById('latInput').value = pos.lat.toFixed(6);
        document.getElementById('lngInput').value = pos.lng.toFixed(6);
    });

    document.getElementById('latInput').addEventListener('change', updateMarker);
    document.getElementById('lngInput').addEventListener('change', updateMarker);

    function updateMarker() {
        var lat = parseFloat(document.getElementById('latInput').value);
        var lng = parseFloat(document.getElementById('lngInput').value);
        if (!isNaN(lat) && !isNaN(lng)) {
            marker.setLatLng([lat, lng]);
            map.setView([lat, lng], 16);
        }
    }

    function useMyLocation() {
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(function(pos) {
                var lat = pos.coords.latitude;
                var lng = pos.coords.longitude;
                document.getElementById('latInput').value = lat.toFixed(6);
                document.getElementById('lngInput').value = lng.toFixed(6);
                marker.setLatLng([lat, lng]);
                map.setView([lat, lng], 16);
                marker.bindPopup('Your current location').openPopup();
            }, function(err) {
                alert('Location access denied: ' + err.message);
            });
        } else {
            alert('Geolocation not supported in this browser.');
        }
    }

    function copyLocation(delivId) {
        var lat = document.getElementById('latInput').value;
        var lng = document.getElementById('lngInput').value;
        document.getElementById('lat-' + delivId).value = lat;
        document.getElementById('lng-' + delivId).value = lng;
        alert('Location set: ' + lat + ', ' + lng);
    }

    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.4s ease';
    window.onload = function() { document.body.style.opacity = '1'; };
</script>
</body>
</html>
