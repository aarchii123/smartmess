<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Register - MSU Smart Mess</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap"
            rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    </head>

    <body>
        <div class="auth-page">
            <div class="auth-card" style="max-width:500px;">
                <div class="auth-card-header">
                    <div class="auth-logo">
                        <div class="auth-logo-icon"><i class="fas fa-user-plus"></i></div>
                    </div>
                    <div class="auth-logo-text">MSU Smart Mess</div>
                    <h2>Create Your Account</h2>
                </div>

                <div class="auth-card-body">
                    <% if (request.getParameter("error") !=null) { %>
                        <div class="alert alert-danger">
                            <i class="fas fa-exclamation-circle"></i>
                            <% String err=request.getParameter("error");
                               String reason=request.getParameter("reason");
                               if ("email_exists".equals(err)) { %>
                                Email already registered. Please <a href="login.jsp"
                                    style="color:inherit;font-weight:700;">login</a>.
                            <% } else if ("missing_fields".equals(err)) { %>
                                Please fill in all required fields.
                            <% } else if ("invalid_prn".equals(err)) { %>
                                PRN must be exactly 10 digits.
                            <% } else if ("database_error".equals(err)) { %>
                                Database error occurred. <% if (reason != null) { %>Reason: <%= java.net.URLDecoder.decode(reason, "UTF-8") %><% } %>
                            <% } else { %>
                                Registration failed. Please try again.<% if (reason != null) { %> Reason: <%= java.net.URLDecoder.decode(reason, "UTF-8") %><% } %>
                            <% } %>
                        </div>
                    <% } %>

                    <form id="registerForm" action="${pageContext.request.contextPath}/register" method="post">

                                <!-- ROLE FIRST - so conditional fields appear immediately -->
                                <div class="form-group">
                                    <label class="form-label">I am a <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-user-tag input-icon"></i>
                                        <select name="role" id="roleSelect" class="form-select"
                                            style="padding-left:44px;" required>
                                            <option value="">-- Select Your Role --</option>
                                            <option value="STUDENT">Student</option>
                                            <option value="FACULTY">Faculty</option>
                                            <option value="CATERER">Caterer</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Full Name <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-user input-icon"></i>
                                        <input type="text" name="name" class="form-control" placeholder="Your full name"
                                            required>
                                    </div>
                                </div>

                                <div class="form-group" id="prnGroup" style="display:none;">
                                    <label class="form-label">PRN Number <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-id-card input-icon"></i>
                                        <input type="text" name="prn" id="prnInput" class="form-control"
                                            placeholder="10-digit PRN number" maxlength="10" pattern="[0-9]{10}"
                                            inputmode="numeric">
                                    </div>
                                    <p class="prn-hint"><i class="fas fa-info-circle"></i> Students login using their 10-digit PRN number</p>
                                </div>

                                <div class="form-group" id="emailGroup">
                                    <label class="form-label">Email Address <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-envelope input-icon"></i>
                                        <input type="email" name="email" id="emailInput" class="form-control"
                                            placeholder="your@email.com">
                                    </div>
                                </div>

                                <div class="form-group">
                                    <label class="form-label">Password <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-lock input-icon"></i>
                                        <input type="password" id="regPassword" name="password" class="form-control"
                                            placeholder="Min. 6 characters" minlength="6" required>
                                        <button type="button" onclick="togglePass()"
                                            style="position:absolute;right:14px;background:none;border:none;color:#64748b;cursor:pointer;font-size:0.9rem;"><i
                                                id="passIcon" class="fas fa-eye"></i></button>
                                    </div>
                                </div>

                                <div class="form-group" id="hallGroup" style="display:none;">
                                    <label class="form-label">Hall / Canteen <span style="color:#dc2626;">*</span></label>
                                    <div class="input-group">
                                        <i class="fas fa-building input-icon"></i>
                                        <select name="hallId" id="hallSelect" class="form-select"
                                            style="padding-left:44px;">
                                            <option value="">-- Select Hall --</option>
                                            <option value="hansa-mehta">Hansa Mehta Hall (HM)</option>
                                            <option value="kasturba-gandhi">Kasturba Gandhi Hall (KG)</option>
                                            <option value="pandita-gargi">Pandita Gargi Hall (PG)</option>
                                            <option value="sarojini-devi">Sarojini Devi Hall (SD)</option>
                                            <option value="central-canteen">Central Canteen</option>
                                        </select>
                                    </div>
                                </div>

                                <button type="submit" id="registerBtn" class="btn btn-primary btn-full btn-lg"
                                    style="margin-top:8px;">
                                    <i class="fas fa-user-plus"></i> Create Account
                                </button>
                            </form>

                            <div
                                style="text-align:center; margin-top:20px; padding-top:20px; border-top:1px solid #dde3f0;">
                                <p style="font-size:0.875rem; color:#64748b;">Already have an account?
                                    <a href="${pageContext.request.contextPath}/login.jsp"
                                        style="color:#1a56db; font-weight:600; text-decoration:none;">Login here</a>
                                </p>
                            </div>
                </div>
            </div>
        </div>

        <script>
            var roleSelect = document.getElementById('roleSelect');
            var hallGroup = document.getElementById('hallGroup');
            var hallSelect = document.getElementById('hallSelect');
            var prnGroup = document.getElementById('prnGroup');
            var prnInput = document.getElementById('prnInput');
            var emailGroup = document.getElementById('emailGroup');
            var emailInput = document.getElementById('emailInput');

            roleSelect.addEventListener('change', function () {
                var role = this.value;
                if (role === 'STUDENT') {
                    prnGroup.style.display = 'block';
                    emailGroup.style.display = 'none';
                    prnInput.required = true;
                    emailInput.required = false;
                    hallGroup.style.display = 'block';
                    hallSelect.required = true;
                } else if (role === 'CATERER') {
                    prnGroup.style.display = 'none';
                    emailGroup.style.display = 'block';
                    prnInput.required = false;
                    emailInput.required = true;
                    hallGroup.style.display = 'block';
                    hallSelect.required = true;
                } else {
                    prnGroup.style.display = 'none';
                    emailGroup.style.display = 'block';
                    prnInput.required = false;
                    emailInput.required = true;
                    hallGroup.style.display = 'none';
                    hallSelect.required = false;
                    hallSelect.value = '';
                }
            });

            prnInput.addEventListener('input', function () {
                this.value = this.value.replace(/[^0-9]/g, '');
            });

            function togglePass() {
                var input = document.getElementById('regPassword');
                var icon = document.getElementById('passIcon');
                input.type = input.type === 'password' ? 'text' : 'password';
                icon.className = input.type === 'password' ? 'fas fa-eye' : 'fas fa-eye-slash';
            }

            document.getElementById('registerForm').addEventListener('submit', function (e) {
                var role = roleSelect.value;
                if (role === 'STUDENT' && prnInput.value.length !== 10) {
                    e.preventDefault(); alert('PRN must be exactly 10 digits!'); return;
                }
                var btn = document.getElementById('registerBtn');
                btn.innerHTML = '<span class="spinner-border"></span> Creating account...';
                btn.disabled = true;
            });

            document.body.style.opacity = '0';
            document.body.style.transition = 'opacity 0.4s ease';
            window.onload = function () { document.body.style.opacity = '1'; };
        </script>
    </body>

    </html>