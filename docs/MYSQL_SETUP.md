# MySQL Setup Guide for Smart Mess

This guide explains how to set up the MySQL database for the MSU Smart Mess Management Portal using MySQL Workbench.

## Prerequisites

- **MySQL Server**: Version 8.0 or higher installed and running.
- **MySQL Workbench**: Installed.
- **Java 11 / Maven**: As per the project requirements.

## Step 1: Install MySQL and Workbench

If you haven't already:
1. Download MySQL Installer from [mysql.com](https://dev.mysql.com/downloads/installer/).
2. Install **MySQL Server** and **MySQL Workbench**.
3. Remember the `root` password you set during installation.

## Step 2: Create the Database

1. Open **MySQL Workbench**.
2. Connect to your local instance (usually `Local instance MySQL80`).
3. Click on **File** -> **Open SQL Script...**.
4. Navigate to `docs/mysql_schema.sql` in this project.
5. Click the **Execute** (lightning bolt) icon to run the script.

This will:
- Create a database called `smartmess`.
- Create all necessary tables (`users`, `halls`, `menus`, `bookings`, etc.).
- Insert initial data for halls.

## Step 3: Configure Application

By default, the application expects:
- **URL**: `jdbc:mysql://localhost:3306/smartmess`
- **User**: `root`
- **Password**: `password`

### Update Database Credentials
If your MySQL password is different (which it likely is), you need to set environment variables or modify the code directly.

**Option A: Update Code (Easiest for valid local dev)**
1. Open `src/main/java/com/msu/smartmess/config/DatabaseConfig.java`.
2. Change the password in the constructor:
   ```java
   this.password = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "YOUR_ACTUAL_PASSWORD";
   ```

**Option B: Environment Variables**
Set the following environment variables in your IDE or OS:
- `DB_USER`: your_mysql_username
- `DB_PASSWORD`: your_mysql_password
- `DB_URL`: jdbc:mysql://localhost:3306/smartmess

## Step 4: Run the Application

1. Open the project in your IDE.
2. Build with Maven: `mvn clean package`.
3. Run on Tomcat server.

## Troubleshooting

- **"Communications link failure"**: Make sure MySQL Server is running.
- **"Access denied for user"**: Check your username and password in `DatabaseConfig.java`.
- **"Unknown database 'smartmess'"**: Run the `docs/mysql_schema.sql` script again.
