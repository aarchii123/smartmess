<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>404 Not Found - MSU Smart Mess</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;800&display=swap" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/css/styles.css" rel="stylesheet">
    </head>

    <body
        style="background:#f0f4ff; min-height:100vh; display:flex; align-items:center; justify-content:center; font-family:'Inter',sans-serif;">
        <div style="text-align:center; padding:48px 24px; max-width:500px; margin:0 auto;">
            <div style="font-size:8rem; font-weight:800; color:#1a56db; line-height:1; margin-bottom:16px;">404</div>
            <h1 style="font-size:1.5rem; font-weight:700; color:#1e293b; margin-bottom:8px;">Page Not Found</h1>
            <p style="color:#64748b; margin-bottom:32px;">The page you're looking for doesn't exist or has been moved.
            </p>
            <div style="display:flex; gap:12px; justify-content:center;">
                <a href="${pageContext.request.contextPath}/"
                    style="display:inline-flex;align-items:center;gap:8px;padding:12px 24px;background:#1a56db;color:white;border-radius:8px;text-decoration:none;font-weight:600;">
                    <i class="fas fa-home"></i> Go Home
                </a>
                <a href="javascript:history.back()"
                    style="display:inline-flex;align-items:center;gap:8px;padding:12px 24px;background:white;color:#1a56db;border:1.5px solid #1a56db;border-radius:8px;text-decoration:none;font-weight:600;">
                    <i class="fas fa-arrow-left"></i> Go Back
                </a>
            </div>
        </div>
    </body>

    </html>