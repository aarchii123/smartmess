<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Login - MSU Smart Mess</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
            rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="auth-page" style="background:linear-gradient(135deg,#1e293b 0%,#0f172a 100%);">
            <div class="auth-card" style="max-width:420px;">
                <div class="auth-card-header" style="background:linear-gradient(135deg,#dc2626 0%,#991b1b 100%);">
                    <div class="auth-logo">
                        <div class="auth-logo-icon" style="background:rgba(255,255,255,0.2);"><i
                                class="fas fa-shield-alt"></i></div>
                    </div>
                    <div class="auth-logo-text">MSU Smart Mess</div>
                    <h2>Admin Panel</h2>
                </div>

                <div class="auth-card-body">
                    <div class="alert alert-info" style="margin-bottom:20px;">
                        <i class="fas fa-shield-alt"></i>
                        <strong>Admin Access:</strong> Management access only
                    </div>

                    <% if ("invalid_credentials".equals(request.getParameter("error"))) { %>
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-circle"></i> Invalid admin credentials.
                        </div>
                        <% } %>

                            <form id="adminLoginForm" action="${pageContext.request.contextPath}/admin/login"
                                method="post">
                                <input type="hidden" name="role" value="ADMIN">

                                <div class="form-group">
                                    <label class="form-label">Admin Email</label>
                                    <div class="input-group">
                                        <i class="fas fa-envelope input-icon"></i>
                                        <input type="email" name="email" class="form-control"
                                            placeholder="admin@msu.ac.in" required>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Admin Password</label>
                                    <div class="input-group">
                                        <i class="fas fa-lock input-icon"></i>
                                        <input type="password" id="adminPass" name="password" class="form-control"
                                            placeholder="Enter admin password" required>
                                        <button type="button" onclick="togglePass()"
                                            style="position:absolute;right:14px;background:none;border:none;color:#64748b;cursor:pointer;"><i
                                                id="passIcon" class="fas fa-eye"></i></button>
                                    </div>
                                </div>

                                <button type="submit" id="adminLoginBtn" class="btn btn-full btn-lg"
                                    style="background:linear-gradient(135deg,#dc2626,#b91c1c);color:white;box-shadow:0 4px 16px rgba(220,38,38,0.3); margin-top:8px;">
                                    <i class="fas fa-shield-alt"></i> Login as Admin
                                </button>
                            </form>

                            <div
                                style="text-align:center; margin-top:20px; padding-top:20px; border-top:1px solid #dde3f0;">
                                <p style="font-size:0.8rem; color:#94a3b8;">Log in with your administrator account.</p>
                                <a href="${pageContext.request.contextPath}/login.jsp"
                                    style="font-size:0.875rem; color:#1a56db; font-weight:500; text-decoration:none;">
                                    <i class="fas fa-arrow-left"></i> Back to Staff Login
                                </a>
                            </div>
                </div>
            </div>
        </div>

        <script>
            function togglePass() {
                var input = document.getElementById('adminPass');
                var icon = document.getElementById('passIcon');
                input.type = input.type === 'password' ? 'text' : 'password';
                icon.className = input.type === 'password' ? 'fas fa-eye' : 'fas fa-eye-slash';
            }

            document.getElementById('adminLoginForm').addEventListener('submit', function () {
                var btn = document.getElementById('adminLoginBtn');
                btn.innerHTML = '<span class="spinner-border"></span> Authenticating...';
                btn.disabled = true;
            });

            document.body.style.opacity = '0';
            document.body.style.transition = 'opacity 0.4s ease';
            window.onload = function () { document.body.style.opacity = '1'; };
        </script>
    </body>

    </html>