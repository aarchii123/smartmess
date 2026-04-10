# MSU Smart Mess Setup Guide

This guide will walk you through setting up the MSU Smart Mess & Catering Management Portal from scratch.

## Prerequisites

- **Java Development Kit (JDK)**: Version 11 or higher
- **Apache Maven**: Version 3.6 or higher
- **Apache Tomcat**: Version 10.x (Jakarta EE 9+)
- **Firebase Account**: With Firestore and Authentication enabled
- **IDE** (Optional): IntelliJ IDEA, Eclipse, or VS Code

## Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project"
3. Enter project name: `msu-smart-mess` (or your preferred name)
4. Disable Google Analytics (optional)
5. Click "Create Project"

### 1.2 Enable Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create Database"
3. Select "Start in production mode"
4. Choose your preferred location (e.g., `asia-south1` for India)
5. Click "Enable"

### 1.3 Configure Security Rules

1. In Firestore, go to "Rules" tab
2. Copy the security rules from `docs/DatabaseSchema.md`
3. Click "Publish"

### 1.4 Enable Authentication

1. Go to "Authentication" in Firebase Console
2. Click "Get Started"
3. Enable "Email/Password" sign-in method
4. Click "Save"

### 1.5 Generate Service Account Key

1. Go to Project Settings (gear icon) → Service Accounts
2. Click "Generate New Private Key"
3. Click "Generate Key" - a JSON file will download
4. Save this file as `firebase-config.json`
5. Copy it to `src/main/resources/firebase-config.json`

### 1.6 Get Web App Configuration

1. In Project Settings → General
2. Scroll to "Your apps" section
3. Click the web icon (</>) to add a web app
4. Register app with nickname "MSU Smart Mess Web"
5. Copy the `firebaseConfig` object
6. Update `src/main/webapp/login.jsp` and `register.jsp` with these values

## Step 2: Initialize Firestore Collections

### 2.1 Create Halls Collection

In Firebase Console → Firestore, manually create these documents:

**Collection: `halls`**

Document ID: `hansa-mehta`
```json
{
  "hallId": "hansa-mehta",
  "name": "Hansa Mehta Hall",
  "description": "Women's hostel with modern dining facilities",
  "isActive": true
}
```

Repeat for:
- `kasturba-gandhi` → "Kasturba Gandhi Hall"
- `pandita-gargi` → "Pandita Gargi Hall"
- `sarojini-devi` → "Sarojini Devi Hall"
- `central-canteen` → "Central Canteen"

### 2.2 Create Sample Departments (Optional)

**Collection: `departments`**

```json
{
  "departmentId": "cs-dept",
  "name": "Computer Science",
  "hodName": "Dr. Sample Name",
  "hodEmail": "hod.cs@msu.edu",
  "isActive": true,
  "createdAt": "2024-01-01T00:00:00Z",
  "updatedAt": "2024-01-01T00:00:00Z"
}
```

### 2.3 Create Sample Faculties (Optional)

**Collection: `faculties`**

```json
{
  "facultyId": "faculty-001",
  "name": "Dr. Sample Faculty",
  "email": "faculty@msu.edu",
  "departmentId": "cs-dept",
  "designation": "Professor",
  "isActive": true,
  "createdAt": "2024-01-01T00:00:00Z",
  "updatedAt": "2024-01-01T00:00:00Z"
}
```

## Step 3: Build the Application

### 3.1 Clone/Download Project

```bash
cd /Users/nishilsoni/smartmess
```

### 3.2 Verify Firebase Configuration

Ensure `src/main/resources/firebase-config.json` contains your actual Firebase credentials.

### 3.3 Build with Maven

```bash
mvn clean package
```

This will:
- Download all dependencies
- Compile Java code
- Run tests (if any)
- Create `target/smartmess.war`

### 3.4 Verify Build

Check that `target/smartmess.war` exists and is around 20-30 MB.

## Step 4: Deploy to Tomcat

### 4.1 Install Tomcat 10.x

**macOS (using Homebrew):**
```bash
brew install tomcat@10
```

**Manual Installation:**
1. Download from [Apache Tomcat](https://tomcat.apache.org/download-10.cgi)
2. Extract to `/usr/local/tomcat10`
3. Set `CATALINA_HOME` environment variable

### 4.2 Deploy WAR File

```bash
cp target/smartmess.war $CATALINA_HOME/webapps/
```

Or manually copy to Tomcat's `webapps` directory.

### 4.3 Start Tomcat

```bash
$CATALINA_HOME/bin/startup.sh  # macOS/Linux
$CATALINA_HOME/bin/startup.bat  # Windows
```

### 4.4 Verify Deployment

1. Wait 10-15 seconds for deployment
2. Check logs: `tail -f $CATALINA_HOME/logs/catalina.out`
3. Look for "Deployment of web application archive ... has finished"

## Step 5: Access the Application

### 5.1 Open in Browser

Navigate to: `http://localhost:8080/smartmess/`

You should see the login page.

### 5.2 Create First User

1. Click "Register here"
2. Fill in details:
   - Name: Your name
   - Email: your.email@example.com
   - Password: minimum 6 characters
   - Role: Select STUDENT, CATERER, or FACULTY
   - Hall: (if Student or Caterer)
3. Click "Register"

### 5.3 Login

1. Use the email and password you just created
2. You'll be redirected to the appropriate dashboard based on your role

## Step 6: Testing the Application

### 6.1 Test Student Flow

1. Register as a Student (select a hall)
2. Login
3. View Dashboard
4. Click "View Today's Menu" (will be empty initially)
5. Track Delivery (will be empty)

### 6.2 Test Caterer Flow

1. Register as a Caterer (select the same hall as student)
2. Login
3. Go to "Manage Menu"
4. Add a menu for today:
   - Select meal type (Breakfast/Lunch/Snacks/Dinner)
   - Add items with descriptions
   - Set price
   - Submit
5. View Bookings (will be empty initially)

### 6.3 Test Complete Booking Flow

1. Login as Student
2. View Menu (should now see the menu added by caterer)
3. Click "Book Now" on a meal
4. Go to "Track Delivery"
5. Verify booking appears

6. Login as Caterer
7. Go to "View Bookings"
8. See the student's booking
9. Update delivery status

10. Login as Student again
11. Check "Track Delivery"
12. Verify status update appears

## Troubleshooting

### Issue: Firebase Initialization Failed

**Solution:**
- Verify `firebase-config.json` has correct credentials
- Check Firestore is enabled in Firebase Console
- Ensure service account has proper permissions

### Issue: 404 Error on Login

**Solution:**
- Verify WAR file deployed correctly
- Check Tomcat logs for errors
- Ensure context path is `/smartmess`

### Issue: Authentication Fails

**Solution:**
- Verify Firebase web config in `login.jsp`
- Check Email/Password auth is enabled
- Clear browser cache and try again

### Issue: Servlet Not Found

**Solution:**
- Verify Tomcat 10.x is being used (not 9.x)
- Check `web.xml` is in `WEB-INF` directory
- Rebuild and redeploy: `mvn clean package`

### Issue: Database Connection Error

**Solution:**
- Check internet connection
- Verify Firestore security rules allow access
- Check Firebase project is active

## Production Deployment

For production deployment:

1. **Use HTTPS**: Configure SSL/TLS certificates
2. **Environment Variables**: Store Firebase credentials securely
3. **Security Rules**: Review and tighten Firestore rules
4. **Backup**: Set up automated Firestore backups
5. **Monitoring**: Enable Firebase Analytics and Monitoring
6. **Scaling**: Consider using Firebase Hosting + Cloud Functions

## Next Steps

1. Customize hall names and descriptions
2. Add department and faculty data
3. Customize UI colors and branding
4. Add email notifications
5. Implement payment integration (if needed)
6. Add reporting and analytics

## Support

For issues or questions:
- Check Tomcat logs: `$CATALINA_HOME/logs/catalina.out`
- Check Firebase Console for errors
- Review application logs in browser console

---

**Congratulations!** Your MSU Smart Mess Management Portal is now set up and running.
