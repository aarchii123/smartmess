<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>MSU Smart Mess Portal - Home</title>
            <meta name="description"
                content="MSU Smart Mess Portal - Streamlined mess management for Maharaja Sayajirao University Halls of Residence.">
            <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
                rel="stylesheet">
            <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
            <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
        </head>

        <body>

            <!-- Welcome Popup -->
            <% boolean showPopup=session.getAttribute(com.msu.smartmess.util.Constants.SESSION_USER_ROLE)==null; %>
                <% if (showPopup) { %>
                    <div class="modal-overlay" id="welcomeModal">
                        <div class="modal-box" style="max-width:520px;">
                            <div class="modal-header-blue">
                                <div class="modal-icon"><i class="fas fa-utensils"></i></div>
                                <h2>Welcome to MSU Smart Mess</h2>
                                <p>Halls of Residence Management Portal &mdash; Maharaja Sayajirao University</p>
                            </div>
                            <div class="modal-body">
                                <p style="text-align:center; color:#64748b; font-size:0.9rem; margin-bottom:20px;">
                                    Please select your role to continue</p>
                                <div class="modal-role-cards">
                                    <a href="${pageContext.request.contextPath}/student-login.jsp"
                                        class="modal-role-card">
                                        <div class="role-icon blue"><i class="fas fa-user-graduate"></i></div>
                                        <strong>Student</strong>
                                        <small>Login with PRN</small>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/login.jsp?role=FACULTY"
                                        class="modal-role-card">
                                        <div class="role-icon purple"><i class="fas fa-chalkboard-teacher"></i></div>
                                        <strong>Faculty</strong>
                                        <small>Staff login</small>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/login.jsp?role=CATERER"
                                        class="modal-role-card">
                                        <div class="role-icon green"><i class="fas fa-concierge-bell"></i></div>
                                        <strong>Caterer</strong>
                                        <small>Caterer login</small>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/admin/login" class="modal-role-card">
                                        <div class="role-icon red"><i class="fas fa-shield-alt"></i></div>
                                        <strong>Admin</strong>
                                        <small>Admin panel</small>
                                    </a>
                                </div>
                                <button class="modal-close-btn" onclick="closeWelcome()"><i class="fas fa-times"></i>
                                    &nbsp;Explore Portal</button>
                            </div>
                        </div>
                    </div>
                    <% } %>

                        <!-- Smart Navbar -->
                        <nav class="smart-navbar">
                            <a href="${pageContext.request.contextPath}/" class="navbar-brand-text">
                                <i class="fas fa-utensils" style="font-size:1.1rem;"></i>
                                MSU Smart Mess
                                <span class="brand-dot"></span>
                            </a>
                            <div style="margin-left:auto; display:flex; align-items:center; gap:12px;">
                                <% String userRole=(String) session.getAttribute(com.msu.smartmess.util.Constants.SESSION_USER_ROLE); String
                                    userName=(String) session.getAttribute(com.msu.smartmess.util.Constants.SESSION_USER_NAME); if (userRole
                                    !=null) { %>
                                    <a href="${pageContext.request.contextPath}/<%= " STUDENT".equals(userRole)
                                        ? "student/dashboard" : "CATERER" .equals(userRole) ? "caterer/dashboard"
                                        : "ADMIN" .equals(userRole) ? "admin/dashboard" : "faculty/dashboard" %>"
                                        class="btn btn-primary"><i class="fas fa-tachometer-alt"></i> Dashboard</a>
                                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline"><i
                                            class="fas fa-sign-out-alt"></i> Logout</a>
                                    <% } else { %>
                                        <a href="${pageContext.request.contextPath}/student-login.jsp"
                                            class="btn btn-outline" style="font-size:0.85rem;"><i
                                                class="fas fa-user-graduate"></i> Student</a>
                                        <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-primary"
                                            style="font-size:0.85rem;"><i class="fas fa-sign-in-alt"></i> Login</a>
                                        <% } %>
                            </div>
                        </nav>

                        <div class="landing-page">
                            <!-- Hero Section -->
                            <section class="hero-section">
                                <div class="hero-content">
                                    <div class="hero-badge">
                                        <i class="fas fa-star" style="color:#fbbf24;"></i>
                                        Smart Mess Management System
                                    </div>
                                    <h1 class="hero-title">
                                        Simplify Your <span>Mess</span><br>Experience at MSU
                                    </h1>
                                    <p class="hero-desc">
                                        A fully integrated portal for students, caterers, faculty and administration
                                        to manage daily meals, bookings, deliveries and invoices.
                                    </p>
                                    <div class="hero-actions">
                                        <a href="${pageContext.request.contextPath}/student-login.jsp"
                                            class="btn btn-primary btn-lg">
                                            <i class="fas fa-user-graduate"></i> Student Login
                                        </a>
                                        <a href="${pageContext.request.contextPath}/login.jsp"
                                            class="btn btn-outline btn-lg">
                                            <i class="fas fa-sign-in-alt"></i> Staff / Caterer Login
                                        </a>
                                    </div>

                                    <!-- Quick stats -->
                                    <div style="display:flex; gap:32px; margin-top:48px; flex-wrap:wrap;">
                                        <div>
                                            <div style="font-size:2rem; font-weight:800; color:#1a56db;">5</div>
                                            <div style="font-size:0.8rem; color:#64748b; font-weight:500;">Halls &
                                                Canteens</div>
                                        </div>
                                        <div style="width:1px; background:#dde3f0; height:44px; align-self:center;">
                                        </div>
                                        <div>
                                            <div style="font-size:2rem; font-weight:800; color:#1a56db;">4</div>
                                            <div style="font-size:0.8rem; color:#64748b; font-weight:500;">Daily Meal
                                                Slots</div>
                                        </div>
                                        <div style="width:1px; background:#dde3f0; height:44px; align-self:center;">
                                        </div>
                                        <div>
                                            <div style="font-size:2rem; font-weight:800; color:#1a56db;">3</div>
                                            <div style="font-size:0.8rem; color:#64748b; font-weight:500;">User Roles
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </section>

                            <!-- Features Section -->
                            <section class="features-section">
                                <div style="max-width:1200px; margin:0 auto;">
                                    <h2>Everything You Need in One Place</h2>
                                    <p class="subtitle">From meal booking to invoice generation, manage it all
                                        seamlessly.</p>
                                    <div class="feature-cards">
                                        <div class="feature-card">
                                            <div class="feature-icon"><i class="fas fa-book-open"></i></div>
                                            <h3>Daily Menu</h3>
                                            <p>View breakfast, lunch, snacks and dinner menus for all halls published by
                                                caterers in real time.</p>
                                        </div>
                                        <div class="feature-card" style="border-color:#bfdbfe; background:#f0f4ff;">
                                            <div class="feature-icon" style="background:#0ea5e9;"><i
                                                    class="fas fa-calendar-check"></i></div>
                                            <h3>Meal Booking</h3>
                                            <p>Students can book meals in advance and track delivery status with live
                                                updates.</p>
                                        </div>
                                        <div class="feature-card">
                                            <div class="feature-icon" style="background:#16a34a;"><i
                                                    class="fas fa-file-invoice"></i></div>
                                            <h3>Faculty Invoicing</h3>
                                            <p>Faculty members can order refreshments and get monthly expense invoices
                                                generated automatically.</p>
                                        </div>
                                        <div class="feature-card">
                                            <div class="feature-icon" style="background:#7c3aed;"><i
                                                    class="fas fa-concierge-bell"></i></div>
                                            <h3>Caterer Tools</h3>
                                            <p>Caterers can publish menus, manage bookings, and update delivery status
                                                all from one dashboard.</p>
                                        </div>
                                        <div class="feature-card">
                                            <div class="feature-icon" style="background:#dc2626;"><i
                                                    class="fas fa-shield-alt"></i></div>
                                            <h3>Admin Control</h3>
                                            <p>Full administrative control over users, halls, assignments and
                                                system-wide reporting.</p>
                                        </div>
                                        <div class="feature-card">
                                            <div class="feature-icon" style="background:#d97706;"><i
                                                    class="fas fa-truck"></i></div>
                                            <h3>Live Tracking</h3>
                                            <p>Real-time delivery tracking so students always know when their meal will
                                                arrive.</p>
                                        </div>
                                    </div>
                                </div>
                            </section>

                            <!-- CTA Section -->
                            <section
                                style="background:linear-gradient(135deg,#1a56db 0%,#0284c7 100%); padding:60px 24px; text-align:center; color:white;">
                                <h2 style="font-size:2rem; font-weight:800; margin-bottom:12px;">Ready to Get Started?
                                </h2>
                                <p style="opacity:0.85; margin-bottom:28px; font-size:1rem;">Join the Smart Mess Portal
                                    today and enjoy seamless mess management.</p>
                                <div style="display:flex; gap:14px; justify-content:center; flex-wrap:wrap;">
                                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn btn-lg"
                                        style="background:white; color:#1a56db;">
                                        <i class="fas fa-user-plus"></i> Create Account
                                    </a>
                                    <a href="${pageContext.request.contextPath}/student-login.jsp"
                                        class="btn btn-outline btn-lg"
                                        style="border-color:rgba(255,255,255,0.5); color:white;">
                                        <i class="fas fa-user-graduate"></i> Student Portal
                                    </a>
                                </div>
                            </section>
                        </div>

                        <footer class="smart-footer" style="margin-top:0;">
                            <p>&copy; 2026 MSU Smart Mess Portal &mdash; Maharaja Sayajirao University of Baroda</p>
                        </footer>

                        <script>
                            function closeWelcome() {
                                var modal = document.getElementById('welcomeModal');
                                if (modal) {
                                    modal.style.animation = 'none';
                                    modal.style.opacity = '0';
                                    modal.style.transition = 'opacity 0.3s ease';
                                    setTimeout(function () { modal.style.display = 'none'; }, 300);
                                    // Store in session storage so it doesn't show again
                                    sessionStorage.setItem('welcomeShown', '1');
                                }
                            }

                            // Animate on scroll
                            document.addEventListener('DOMContentLoaded', function () {
                                document.body.style.opacity = '0';
                                document.body.style.transition = 'opacity 0.4s ease';
                                requestAnimationFrame(function () { document.body.style.opacity = '1'; });

                                // Check if already shown this session
                                if (sessionStorage.getItem('welcomeShown')) {
                                    var modal = document.getElementById('welcomeModal');
                                    if (modal) modal.style.display = 'none';
                                }
                            });
                        </script>
        </body>

        </html>