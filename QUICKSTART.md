# MSU Smart Mess - Quick Reference

## 🚀 Quick Start Commands

### Build Project
```bash
cd /Users/nishilsoni/smartmess
mvn clean package
```

### Deploy to Tomcat
```bash
cp target/smartmess.war $CATALINA_HOME/webapps/
$CATALINA_HOME/bin/startup.sh
```

### Access Application
```
http://localhost:8080/smartmess/
```

---

## 📁 Project Structure

```
smartmess/
├── src/main/java/com/msu/smartmess/
│   ├── config/          Firebase configuration
│   ├── dao/             7 DAO classes
│   ├── filter/          AuthFilter
│   ├── model/           8 data models
│   ├── service/         FirebaseAuthService
│   ├── servlet/         11+ servlets
│   └── util/            Constants, DateUtils
├── src/main/webapp/
│   ├── student/         Student JSP pages
│   ├── caterer/         Caterer JSP pages
│   ├── css/             styles.css
│   ├── login.jsp
│   └── register.jsp
└── docs/
    ├── DatabaseSchema.md
    └── SETUP.md
```

---

## 🔑 User Roles & Routes

| Role | Access Pattern | Features |
|------|---------------|----------|
| **Student** | `/student/*` | View menus, book meals, track delivery |
| **Caterer** | `/caterer/*` | Manage menus, view bookings, update delivery |
| **Faculty** | `/faculty/*` | Book refreshments, generate invoices |

---

## 🗄️ Firestore Collections

1. **users** - User profiles (role-based)
2. **halls** - 5 dining halls
3. **menus** - Daily menus per hall
4. **bookings** - Meal bookings
5. **deliveries** - Delivery tracking
6. **faculties** - Faculty information
7. **departments** - University departments
8. **invoices** - Faculty billing

---

## 🔐 Firebase Configuration

### Service Account (Backend)
File: `src/main/resources/firebase-config.json`
```json
{
  "type": "service_account",
  "project_id": "YOUR_PROJECT_ID",
  "private_key_id": "...",
  "private_key": "...",
  "client_email": "..."
}
```

### Web Config (Frontend)
Files: `login.jsp`, `register.jsp`
```javascript
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "YOUR_AUTH_DOMAIN",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_STORAGE_BUCKET",
  messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
  appId: "YOUR_APP_ID"
};
```

---

## 📊 Key Servlets

### Authentication
- `LoginServlet` - `/login`
- `LogoutServlet` - `/logout`
- `RegisterServlet` - `/register`

### Student
- `StudentDashboardServlet` - `/student/dashboard`
- `ViewMenuServlet` - `/student/view-menu`
- `BookMealServlet` - `/student/book-meal`
- `TrackDeliveryServlet` - `/student/track-delivery`

### Caterer
- `CatererDashboardServlet` - `/caterer/dashboard`
- `ManageMenuServlet` - `/caterer/manage-menu`
- `ViewBookingsServlet` - `/caterer/view-bookings`
- `UpdateDeliveryServlet` - `/caterer/update-delivery`

---

## 🏢 Supported Halls

1. Hansa Mehta Hall (`hansa-mehta`)
2. Kasturba Gandhi Hall (`kasturba-gandhi`)
3. Pandita Gargi Hall (`pandita-gargi`)
4. Sarojini Devi Hall (`sarojini-devi`)
5. Central Canteen (`central-canteen`)

---

## 🍽️ Meal Types

- **BREAKFAST** - Morning meal
- **LUNCH** - Afternoon meal
- **SNACKS** - Evening snacks
- **DINNER** - Night meal

---

## 📦 Delivery Status Flow

```
PENDING → PREPARING → READY → DELIVERED
                   ↓
               CANCELLED
```

---

## 🛠️ Common Tasks

### Add a New Hall
1. Go to Firebase Console → Firestore
2. Add document to `halls` collection
3. Set: `hallId`, `name`, `description`, `isActive: true`

### Create Test User
1. Navigate to `/register`
2. Fill form with role selection
3. Login with credentials

### Add Menu (Caterer)
1. Login as caterer
2. Go to "Manage Menu"
3. Select date, meal type, add items
4. Submit

### Book Meal (Student)
1. Login as student
2. Go to "View Menu"
3. Click "Book Now" on desired meal
4. Track in "Track Delivery"

---

## 🐛 Troubleshooting

### Firebase Error
```bash
# Check credentials
cat src/main/resources/firebase-config.json
# Verify Firestore is enabled in console
```

### Build Error
```bash
# Clean and rebuild
mvn clean
mvn package
```

### Deployment Error
```bash
# Check Tomcat logs
tail -f $CATALINA_HOME/logs/catalina.out
```

### 404 Error
- Verify WAR deployed: `ls $CATALINA_HOME/webapps/`
- Check URL: `http://localhost:8080/smartmess/`

---

## 📝 Maven Dependencies

- Jakarta Servlet API 5.0.0
- Firebase Admin SDK 9.2.0
- JSTL 2.0.0
- Gson 2.10.1
- SLF4J 2.0.7

---

## 🔍 Logs Location

- **Tomcat**: `$CATALINA_HOME/logs/catalina.out`
- **Application**: Check browser console (F12)
- **Firebase**: Firebase Console → Firestore → Usage

---

## 📚 Documentation Files

- `README.md` - Project overview
- `docs/SETUP.md` - Detailed setup guide
- `docs/DatabaseSchema.md` - Firestore schema
- `walkthrough.md` - Complete project walkthrough

---

## ⚡ Next Steps

1. Configure Firebase credentials
2. Build with Maven
3. Deploy to Tomcat
4. Initialize hall data
5. Register test users
6. Test complete flow

---

**For detailed instructions, see [SETUP.md](docs/SETUP.md)**
