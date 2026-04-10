<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Login - MSU Smart Mess</title>
        <meta name="description" content="Staff and Caterer login to MSU Smart Mess Portal.">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
            rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="auth-page">
            <!-- Success Modal -->
            <% String successMsg = request.getParameter("message");
               if ("registration_success".equals(successMsg)) { %>
                <div class="modal-overlay" id="successModal">
                    <div class="modal-box" style="max-width:420px;">
                        <div class="modal-header-blue" style="background: linear-gradient(135deg, #4ade80 0%, #22c55e 100%);">
                            <div class="modal-icon" style="font-size:3rem;"><i class="fas fa-check-circle"></i></div>
                            <h2>Registration Successful!</h2>
                        </div>
                        <div class="modal-body" style="text-align:center;">
                            <p style="color:#64748b; margin-bottom:20px;">Your account has been created successfully. Please log in to continue.</p>
                            <button onclick="document.getElementById('successModal').style.display='none'" class="btn btn-primary" style="width:100%;">
                                <i class="fas fa-arrow-right"></i> Continue to Login
                            </button>
                        </div>
                    </div>
                </div>
                <script>
                    setTimeout(() => {
                        const modal = document.getElementById('successModal');
                        if (modal) modal.style.display = 'none';
                    }, 5000);
                </script>
            <% } %>

            <div class="auth-card">
                <div class="auth-card-header">
                    <div class="auth-logo">
                        <div class="auth-logo-icon"><i class="fas fa-utensils"></i></div>
                    </div>
                    <div class="auth-logo-text">MSU Smart Mess</div>
                    <h2>Staff & Caterer Login</h2>
                </div>

                <div class="auth-card-body">
                    <!-- Tabs -->
                    <div class="auth-tabs">
                        <a href="${pageContext.request.contextPath}/student-login.jsp" class="auth-tab">
                            <i class="fas fa-user-graduate"></i> Student
                        </a>
                        <a href="${pageContext.request.contextPath}/login.jsp" class="auth-tab active">
                            <i class="fas fa-users"></i> Staff / Caterer
                        </a>
                    </div>

                    <% if (request.getParameter("error") !=null) { %>
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-circle"></i>
                            <% String err=request.getParameter("error"); if ("invalid_credentials".equals(err)) { %>
                                Invalid email or password. Please try again.
                                <% } else if ("missing_credentials".equals(err)) { %>
                                    Please enter both email and password.
                                    <% } else if ("unauthorized".equals(err)) { %>
                                        Please login to access this resource.
                                        <% } else if ("forbidden".equals(err)) { %>
                                            You don't have permission to access this page.
                                            <% } else { %>
                                                Login failed. Please try again.
                                                <% } %>
                        </div>
                        <% } %>

                            <% if ("logout_success".equals(request.getParameter("message"))) { %>
                                <div class="alert alert-success">
                                    <i class="fas fa-check-circle"></i> You have been logged out successfully.
                                </div>
                                <% } %>

                                    <!-- Role Selector -->
                                    <% String preRole=request.getParameter("role") !=null ? request.getParameter("role")
                                        : "FACULTY" ; %>
                                        <div style="display:flex; gap:8px; margin-bottom:20px;">
                                            <button type="button" onclick="setRole('FACULTY',this)" id="roleBtn_FACULTY"
                                                class="btn btn-sm <%= " FACULTY".equals(preRole) ? "btn-primary"
                                                : "btn-outline" %>"
                                                style="flex:1; justify-content:center;">
                                                <i class="fas fa-chalkboard-teacher"></i> Faculty
                                            </button>
                                            <button type="button" onclick="setRole('CATERER',this)" id="roleBtn_CATERER"
                                                class="btn btn-sm <%= " CATERER".equals(preRole) ? "btn-primary"
                                                : "btn-outline" %>"
                                                style="flex:1; justify-content:center;">
                                                <i class="fas fa-concierge-bell"></i> Caterer
                                            </button>
                                        </div>

                                        <form id="loginForm" action="${pageContext.request.contextPath}/login"
                                            method="post">
                                            <input type="hidden" name="role" id="roleInput" value="<%= preRole %>">

                                            <div class="form-group">
                                                <label class="form-label">Email Address</label>
                                                <div class="input-group">
                                                    <i class="fas fa-envelope input-icon"></i>
                                                    <input type="email" id="email" name="email" class="form-control"
                                                        placeholder="your.email@msu.ac.in"
                                                        value="<%= request.getParameter("email") != null ?
                                                        request.getParameter("email") : "" %>"
                                                    required>
                                                </div>
                                            </div>

                                            <div class="form-group">
                                                <label class="form-label">Password</label>
                                                <div class="input-group">
                                                    <i class="fas fa-lock input-icon"></i>
                                                    <input type="password" id="password" name="password"
                                                        class="form-control" placeholder="Enter your password" required>
                                                    <button type="button" onclick="togglePass()"
                                                        style="position:absolute; right:14px; background:none; border:none; color:#64748b; cursor:pointer; font-size:0.9rem;">
                                                        <i id="passIcon" class="fas fa-eye"></i>
                                                    </button>
                                                </div>
                                            </div>

                                            <div
                                                style="display:flex; align-items:center; justify-content:space-between; margin-bottom:20px;">
                                                <label
                                                    style="display:flex; align-items:center; gap:8px; font-size:0.875rem; cursor:pointer;">
                                                    <input type="checkbox" style="accent-color:#1a56db;"> Remember me
                                                </label>
                                                <a href="#"
                                                    style="font-size:0.875rem; color:#1a56db; font-weight:500; text-decoration:none;">Forgot
                                                    password?</a>
                                            </div>

                                            <button type="submit" id="loginBtn" class="btn btn-primary btn-full btn-lg">
                                                <i class="fas fa-sign-in-alt"></i> <span id="loginBtnText">Login</span>
                                            </button>
                                        </form>

                                        <div
                                            style="text-align:center; margin-top:20px; padding-top:20px; border-top:1px solid #dde3f0;">
                                            <p style="font-size:0.875rem; color:#64748b;">Don't have an account?
                                                <a href="${pageContext.request.contextPath}/register.jsp"
                                                    style="color:#1a56db; font-weight:600; text-decoration:none;">Register
                                                    here</a>
                                            </p>
                                            <p style="font-size:0.8rem; color:#94a3b8; margin-top:8px;">
                                                Student? <a href="${pageContext.request.contextPath}/student-login.jsp"
                                                    style="color:#1a56db; font-weight:500; text-decoration:none;">Student
                                                    Login</a>
                                                &nbsp;&bull;&nbsp;
                                                Admin? <a href="${pageContext.request.contextPath}/admin/login"
                                                    style="color:#dc2626; font-weight:500; text-decoration:none;">Admin
                                                    Panel</a>
                                            </p>
                                        </div>
                </div>
            </div>
        </div>

        <script>
            var currentRole = '<%= preRole %>';

            function setRole(role, btn) {
                currentRole = role;
                document.getElementById('roleInput').value = role;
                document.getElementById('loginBtnText').textContent = 'Login as ' + role.charAt(0) + role.slice(1).toLowerCase();
                ['FACULTY', 'CATERER'].forEach(function (r) {
                    var b = document.getElementById('roleBtn_' + r);
                    b.className = 'btn btn-sm ' + (r === role ? 'btn-primary' : 'btn-outline');
                    b.style.flex = '1';
                    b.style.justifyContent = 'center';
                });
            }

            function togglePass() {
                var input = document.getElementById('password');
                var icon = document.getElementById('passIcon');
                if (input.type === 'password') {
                    input.type = 'text';
                    icon.className = 'fas fa-eye-slash';
                } else {
                    input.type = 'password';
                    icon.className = 'fas fa-eye';
                }
            }

            document.getElementById('loginForm').addEventListener('submit', function () {
                var btn = document.getElementById('loginBtn');
                btn.innerHTML = '<span class="spinner-border"></span> Logging in...';
                btn.disabled = true;
            });

            // Set initial button text
            setRole(currentRole, document.getElementById('roleBtn_' + currentRole));

            document.body.style.opacity = '0';
            document.body.style.transition = 'opacity 0.4s ease';
            window.onload = function () { document.body.style.opacity = '1'; };
        </script>
    </body>

    </html>