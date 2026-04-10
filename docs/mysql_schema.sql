-- ============================================================================
-- MSU Smart Mess Management Portal - Complete MySQL Database Schema
-- ============================================================================
-- 
-- HOW TO USE:
-- 1. Open MySQL Workbench
-- 2. Connect to your local MySQL server (root / aarchi@123)
-- 3. Open a new SQL query tab
-- 4. Paste this ENTIRE file and click Execute (lightning bolt icon)
-- 5. All tables, indexes, and seed data will be created
--
-- NOTES:
-- - Halls are seeded as they are hardcoded in registration UI
-- - Departments seed removed as not used in current app version
-- - All other data is created dynamically through the application
-- - Indexes added for query performance
--
-- ============================================================================

CREATE DATABASE IF NOT EXISTS smartmess;
USE smartmess;

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. Halls Table (created first — referenced by other tables)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS halls (
    hall_id     VARCHAR(50)  PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    is_active   BOOLEAN DEFAULT TRUE
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. Departments Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS departments (
    department_id VARCHAR(50)  PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    hod_name      VARCHAR(100),
    hod_email     VARCHAR(100),
    is_active     BOOLEAN   DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. Faculties Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS faculties (
    faculty_id    VARCHAR(50)  PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    department_id VARCHAR(50),
    designation   VARCHAR(50),
    is_active     BOOLEAN   DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

-- Make department_id nullable for faculties (since departments may not be assigned at registration)
ALTER TABLE faculties MODIFY COLUMN department_id VARCHAR(50) NULL;

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Users Table
--    - prn: 10-digit PRN for STUDENT login (NULL for others)
--    - Students login with PRN + password
--    - Faculty/Caterer/Admin login with email + password
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    user_id       VARCHAR(50)  PRIMARY KEY,
    email         VARCHAR(100) NOT NULL UNIQUE,
    prn           VARCHAR(10)  UNIQUE,
    password_hash VARCHAR(255),
    name          VARCHAR(100) NOT NULL,
    role          ENUM('STUDENT','CATERER','FACULTY','ADMIN') NOT NULL,
    hall_id       VARCHAR(50),
    faculty_id    VARCHAR(50),
    department_id VARCHAR(50),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hall_id) REFERENCES halls(hall_id)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. Menus Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS menus (
    menu_id      VARCHAR(50)   PRIMARY KEY,
    hall_id      VARCHAR(50)   NOT NULL,
    date         DATE          NOT NULL,
    meal_type    ENUM('BREAKFAST','LUNCH','SNACKS','DINNER') NOT NULL,
    price        DECIMAL(10,2) NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    created_by   VARCHAR(50),
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (hall_id) REFERENCES halls(hall_id),
    UNIQUE KEY unique_menu (hall_id, date, meal_type)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. Menu Items Table (individual dishes within a menu)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS menu_items (
    item_id     INT AUTO_INCREMENT PRIMARY KEY,
    menu_id     VARCHAR(50)   NOT NULL,
    name        VARCHAR(100)  NOT NULL,
    description TEXT,
    is_veg      BOOLEAN DEFAULT TRUE,
    price       DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (menu_id) REFERENCES menus(menu_id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 7. Bookings Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookings (
    booking_id            VARCHAR(50) PRIMARY KEY,
    user_id               VARCHAR(50) NOT NULL,
    menu_id               VARCHAR(50),
    hall_id               VARCHAR(50) NOT NULL,
    meal_type             ENUM('BREAKFAST','LUNCH','SNACKS','DINNER') NOT NULL,
    booking_date          DATE        NOT NULL,
    quantity              INT         DEFAULT 1,
    status                ENUM('PENDING','CONFIRMED','PREPARING','READY','DELIVERED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    booking_type          ENUM('STUDENT_MEAL','FACULTY_REFRESHMENT') NOT NULL,
    selected_item_name    VARCHAR(100),
    selected_item_price   DECIMAL(10,2),
    guest_count           INT         DEFAULT 0,
    special_instructions  TEXT,
    created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (hall_id) REFERENCES halls(hall_id)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 8. Deliveries Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS deliveries (
    delivery_id          VARCHAR(50) PRIMARY KEY,
    booking_id           VARCHAR(50) NOT NULL,
    status               ENUM('PENDING','PREPARING','READY','OUT_FOR_DELIVERY','DELIVERED') NOT NULL DEFAULT 'PENDING',
    estimated_time       TIMESTAMP NULL,
    actual_delivery_time TIMESTAMP NULL,
    current_location_lat VARCHAR(20),
    current_location_lng VARCHAR(20),
    created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 9. Delivery Status History
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS delivery_status_history (
    history_id  INT AUTO_INCREMENT PRIMARY KEY,
    delivery_id VARCHAR(50) NOT NULL,
    status      VARCHAR(50) NOT NULL,
    updated_by  VARCHAR(50),
    timestamp   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (delivery_id) REFERENCES deliveries(delivery_id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 10. Invoices Table (ONLY for guest refreshment bookings)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS invoices (
    invoice_id           VARCHAR(50)   PRIMARY KEY,
    faculty_id           VARCHAR(50)   NOT NULL,
    department_id        VARCHAR(50),
    subtotal             DECIMAL(10,2) DEFAULT 0.00,
    tax                  DECIMAL(10,2) DEFAULT 0.00,
    total_amount         DECIMAL(10,2) DEFAULT 0.00,
    generated_by         VARCHAR(50),
    generated_for        VARCHAR(100),
    invoice_date         DATE          NOT NULL,
    status               ENUM('DRAFT','GENERATED','PENDING','PAID') DEFAULT 'DRAFT',
    created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 11. Invoice Items
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS invoice_items (
    item_id      INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id   VARCHAR(50)   NOT NULL,
    description  VARCHAR(255)  NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL,
    total_price  DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────────────────────────────────────────
-- 12. Invoice-Bookings (Many-to-Many)
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS invoice_bookings (
    invoice_id VARCHAR(50) NOT NULL,
    booking_id VARCHAR(50) NOT NULL,
    PRIMARY KEY (invoice_id, booking_id),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);
-- ─────────────────────────────────────────────────────────────────────────────
-- 13. Payments Table
-- ─────────────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS payments (
    payment_id      VARCHAR(50)   PRIMARY KEY,
    booking_id      VARCHAR(50),
    invoice_id      VARCHAR(50),
    user_id         VARCHAR(50)   NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_method  ENUM('UPI','CARD','NETBANKING','CASH') DEFAULT 'UPI',
    transaction_id  VARCHAR(100)  UNIQUE,
    status          ENUM('PENDING','SUCCESS','FAILED','REFUNDED') DEFAULT 'PENDING',
    payment_date    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);

-- ============================================================================
-- SEED DATA
-- ============================================================================

-- Halls are predefined and should remain
INSERT IGNORE INTO halls (hall_id, name, description, is_active) VALUES
('hansa-mehta',    'Hansa Mehta Hall',    'Womens hostel with modern dining facilities', TRUE),
('kasturba-gandhi','Kasturba Gandhi Hall','Womens hostel with traditional dining',       TRUE),
('pandita-gargi',  'Pandita Gargi Hall',  'Womens hostel with multi-cuisine options',    TRUE),
('sarojini-devi',  'Sarojini Devi Hall',  'Womens hostel with healthy meal options',     TRUE),
('central-canteen','Central Canteen',     'Central dining facility for all students',    TRUE);

-- Departments seed removed as dummy data

-- No dummy users - all users must register through the application
-- No dummy menus - caterers must add menus through the application
-- No dummy bookings - bookings are created through the application

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Users table indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_prn ON users(prn);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_hall_id ON users(hall_id);

-- Menus table indexes
CREATE INDEX idx_menus_hall_date ON menus(hall_id, date);
CREATE INDEX idx_menus_meal_type ON menus(meal_type);

-- Bookings table indexes
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
CREATE INDEX idx_bookings_hall_date ON bookings(hall_id, booking_date);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_type ON bookings(booking_type);

-- Deliveries table indexes
CREATE INDEX idx_deliveries_booking_id ON deliveries(booking_id);
CREATE INDEX idx_deliveries_status ON deliveries(status);

-- Payments table indexes
CREATE INDEX idx_payments_booking_id ON payments(booking_id);
CREATE INDEX idx_payments_invoice_id ON payments(invoice_id);
CREATE INDEX idx_payments_user_id ON payments(user_id);
CREATE INDEX idx_payments_status ON payments(status);

-- Invoices table indexes
CREATE INDEX idx_invoices_faculty_id ON invoices(faculty_id);
CREATE INDEX idx_invoices_status ON invoices(status);

-- ============================================================================
-- VERIFICATION: Run these queries to verify everything was created correctly
-- ============================================================================
-- SELECT * FROM halls;
-- SELECT * FROM departments;
-- SELECT COUNT(*) AS total_tables FROM information_schema.tables WHERE table_schema = 'smartmess';
-- SELECT * FROM users;
select * from users;
select * from menus;
select * from menu_items;
select * from invoices;