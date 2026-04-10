<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Student Login - MSU Smart Mess</title>
        <meta name="description" content="Student login to MSU Smart Mess Portal using 10-digit PRN number.">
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
                            <p style="color:#64748b; margin-bottom:20px;">Your student account has been created successfully. Please log in using your PRN.</p>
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
                        <div class="auth-logo-icon"><i class="fas fa-user-graduate"></i></div>
                    </div>
                    <div class="auth-logo-text">MSU Smart Mess</div>
                    <h2>Student Login Portal</h2>
                </div>

                <div class="auth-card-body">
                    <!-- Tab -->
                    <div class="auth-tabs">
                        <a href="${pageContext.request.contextPath}/student-login.jsp" class="auth-tab active">
                            <i class="fas fa-user-graduate"></i> Student
                        </a>
                        <a href="${pageContext.request.contextPath}/login.jsp" class="auth-tab">
                            <i class="fas fa-users"></i> Others
                        </a>
                    </div>

                    <% if (request.getParameter("error") !=null) { %>
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-circle"></i>
                            <% String err=request.getParameter("error"); if ("invalid_credentials".equals(err)) { %>
                                Invalid PRN or password. Please try again.
                                <% } else if ("missing_credentials".equals(err)) { %>
                                    Please enter your PRN number and password.
                                    <% } else if ("invalid_prn".equals(err)) { %>
                                        PRN must be exactly 10 digits.
                                        <% } else { %>
                                            Login failed. Please try again.
                                            <% } %>
                        </div>
                        <% } %>

                            <% if ("registration_success".equals(request.getParameter("message"))) { %>
                                <div class="alert alert-success">
                                    <i class="fas fa-check-circle"></i>
                                    Registration successful! Please login with your PRN.
                                </div>
                                <% } %>

                                    <form id="studentLoginForm"
                                        action="${pageContext.request.contextPath}/student-login" method="post">
                                        <input type="hidden" name="role" value="STUDENT">

                                        <div class="form-group">
                                            <label class="form-label">PRN Number</label>
                                            <div class="input-group">
                                                <i class="fas fa-id-card input-icon"></i>
                                                <input type="text" id="prn" name="prn" class="form-control"
                                                    placeholder="Enter 10-digit PRN" maxlength="10" pattern="[0-9]{10}"
                                                    inputmode="numeric" required>
                                            </div>
                                            <p class="prn-hint"><i class="fas fa-info-circle"></i> Enter your 10-digit
                                                PRN number (e.g., 2021001234)</p>
                                        </div>

                                        <div class="form-group">
                                            <label class="form-label">Password</label>
                                            <div class="input-group">
                                                <i class="fas fa-lock input-icon"></i>
                                                <input type="password" id="studentPassword" name="password"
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
                                            <i class="fas fa-sign-in-alt"></i> Login as Student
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
                                            Faculty / Caterer? <a href="${pageContext.request.contextPath}/login.jsp"
                                                style="color:#1a56db; font-weight:500; text-decoration:none;">Login
                                                here</a>
                                        </p>
                                        <p style="font-size:0.8rem; color:#94a3b8;">
                                            Admin? <a href="${pageContext.request.contextPath}/admin/login"
                                                style="color:#dc2626; font-weight:500; text-decoration:none;">Admin
                                                Panel</a>
                                        </p>
                                    </div>
                </div>
            </div>
        </div>

        <script>
            function togglePass() {
                var input = document.getElementById('studentPassword');
                var icon = document.getElementById('passIcon');
                if (input.type === 'password') {
                    input.type = 'text';
                    icon.className = 'fas fa-eye-slash';
                } else {
                    input.type = 'password';
                    icon.className = 'fas fa-eye';
                }
            }

            // Validate PRN - numbers only, 10 digits
            document.getElementById('prn').addEventListener('input', function () {
                this.value = this.value.replace(/[^0-9]/g, '');
            });

            document.getElementById('studentLoginForm').addEventListener('submit', function (e) {
                var prn = document.getElementById('prn').value;
                if (prn.length !== 10) {
                    e.preventDefault();
                    alert('PRN must be exactly 10 digits!');
                    return;
                }
                var btn = document.getElementById('loginBtn');
                btn.innerHTML = '<span class="spinner-border"></span> Logging in...';
                btn.disabled = true;
            });

            // Entrance animation
            document.body.style.opacity = '0';
            document.body.style.transition = 'opacity 0.4s ease';
            window.onload = function () { document.body.style.opacity = '1'; };
        </script>
    </body>

    </html>