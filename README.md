# MSU Smart Mess & Catering Management Portal

A comprehensive full-stack Java web application for managing mess operations across MSU Halls of Residence, supporting role-based access for Students, Caterers, and Faculty members.

## 🎯 Features

### For Students
- View daily menus from all halls (Hansa Mehta, Kasturba Gandhi, Pandita Gargi, Sarojini Devi, Central Canteen)
- Book meals (Breakfast, Lunch, Snacks, Dinner)
- Track delivery status in real-time
- View booking history

### For Caterers
- Add and manage daily menus
- View booking counts by meal type
- Update delivery status (Pending → Preparing → Ready → Delivered)
- Dashboard with today's statistics

### For Faculty
- Select faculty member and department
- Book refreshments for guests
- Generate invoices in teacher/HoD name
- Manage invoice history

## 🛠️ Technology Stack

- **Frontend**: JSP, HTML5, CSS3, Bootstrap 5
- **Backend**: Java Servlets (Jakarta EE)
- **Database**: Firebase Firestore
- **Authentication**: Firebase Authentication
- **Build Tool**: Maven
- **Server**: Apache Tomcat 10.x

## 📋 Prerequisites

- Java 11 or higher
- Apache Maven 3.6+
- Apache Tomcat 10.x
- Firebase account with Firestore enabled

## 🚀 Setup Instructions

### 1. Firebase Configuration

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Firestore Database
3. Enable Firebase Authentication (Email/Password)
4. Generate a service account key:
   - Go to Project Settings → Service Accounts
   - Click "Generate New Private Key"
   - Save the JSON file

5. Update Firebase configuration:
   - Replace `src/main/resources/firebase-config.json` with your service account key
   - Update `src/main/webapp/login.jsp` with your Firebase web config

### 2. Initialize Firestore Collections

Run the following in Firebase Console to create initial hall data:

```javascript
// Collection: halls
db.collection("halls").doc("hansa-mehta").set({
  hallId: "hansa-mehta",
  name: "Hansa Mehta Hall",
  description: "Women's hostel with modern dining facilities",
  isActive: true
});

db.collection("halls").doc("kasturba-gandhi").set({
  hallId: "kasturba-gandhi",
  name: "Kasturba Gandhi Hall",
  description: "Women's hostel with traditional dining",
  isActive: true
});

db.collection("halls").doc("pandita-gargi").set({
  hallId: "pandita-gargi",
  name: "Pandita Gargi Hall",
  description: "Women's hostel with multi-cuisine options",
  isActive: true
});

db.collection("halls").doc("sarojini-devi").set({
  hallId: "sarojini-devi",
  name: "Sarojini Devi Hall",
  description: "Women's hostel with healthy meal options",
  isActive: true
});

db.collection("halls").doc("central-canteen").set({
  hallId: "central-canteen",
  name: "Central Canteen",
  description: "Central dining facility for all students",
  isActive: true
});
```

### 3. Build the Project

```bash
cd smartmess
mvn clean package
```

This will create `smartmess.war` in the `target` directory.

### 4. Deploy to Tomcat

1. Copy the WAR file to Tomcat's webapps directory:
   ```bash
   cp target/smartmess.war $TOMCAT_HOME/webapps/
   ```

2. Start Tomcat:
   ```bash
   $TOMCAT_HOME/bin/startup.sh  # Linux/Mac
   $TOMCAT_HOME/bin/startup.bat  # Windows
   ```

3. Access the application at: `http://localhost:8080/smartmess/`

## 📁 Project Structure

```
smartmess/
├── src/
│   ├── main/
│   │   ├── java/com/msu/smartmess/
│   │   │   ├── config/          # Firebase configuration
│   │   │   ├── dao/             # Data Access Objects
│   │   │   ├── filter/          # Authentication filter
│   │   │   ├── model/           # Data models
│   │   │   ├── service/         # Business logic
│   │   │   ├── servlet/         # Servlets
│   │   │   │   ├── student/     # Student servlets
│   │   │   │   ├── caterer/     # Caterer servlets
│   │   │   │   └── faculty/     # Faculty servlets
│   │   │   └── util/            # Utility classes
│   │   ├── resources/
│   │   │   └── firebase-config.json
│   │   └── webapp/
│   │       ├── WEB-INF/
│   │       │   ├── web.xml
│   │       │   └── includes/    # JSP includes
│   │       ├── student/         # Student JSP pages
│   │       ├── caterer/         # Caterer JSP pages
│   │       ├── faculty/         # Faculty JSP pages
│   │       ├── css/
│   │       ├── js/
│   │       └── login.jsp
│   └── test/
├── docs/
│   ├── DatabaseSchema.md
│   └── SETUP.md
└── pom.xml
```

## 🔐 User Roles

### Student
- **Access**: `/student/*`
- **Permissions**: View menus, book meals, track deliveries

### Caterer
- **Access**: `/caterer/*`
- **Permissions**: Manage menus, view bookings, update delivery status
- **Note**: Each caterer is assigned to one hall

### Faculty
- **Access**: `/faculty/*`
- **Permissions**: Book refreshments, generate invoices

## 📊 Database Schema

See [docs/DatabaseSchema.md](docs/DatabaseSchema.md) for complete Firestore schema documentation.

### Main Collections
- `users` - User profiles with role information
- `halls` - Hall information
- `menus` - Daily menus per hall
- `bookings` - Meal bookings
- `deliveries` - Delivery tracking
- `faculties` - Faculty member information
- `departments` - Department information
- `invoices` - Faculty booking invoices

## 🔧 Configuration

### Tomcat Version
This application uses Jakarta EE 9+ (Tomcat 10.x). If using Tomcat 9.x or earlier:
1. Change `jakarta.*` imports to `javax.*`
2. Update servlet API version in `pom.xml`

### Firebase Security Rules
Deploy the security rules from `docs/DatabaseSchema.md` to your Firestore database for proper access control.

## 🧪 Testing

### Manual Testing Workflow

1. **Register Users**:
   - Create a student account
   - Create a caterer account (assign to a hall)
   - Create a faculty account

2. **Caterer Flow**:
   - Login as caterer
   - Add daily menu for your hall
   - View booking counts

3. **Student Flow**:
   - Login as student
   - View menus from all halls
   - Book a meal
   - Track delivery status

4. **Faculty Flow**:
   - Login as faculty
   - Book refreshments for guests
   - Generate invoice

## 🐛 Troubleshooting

### Firebase Initialization Error
- Ensure `firebase-config.json` has valid credentials
- Check that Firestore is enabled in Firebase Console

### Authentication Issues
- Verify Firebase web config in `login.jsp`
- Check that Email/Password authentication is enabled

### Deployment Issues
- Ensure Tomcat 10.x is being used
- Check Tomcat logs: `$TOMCAT_HOME/logs/catalina.out`

## 📝 License

This project is developed for MSU Halls of Residence.

## 👥 Support

For issues or questions, please contact the development team.

---

**Built with ❤️ for MSU University**
