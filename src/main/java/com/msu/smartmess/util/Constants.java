package com.msu.smartmess.util;

public class Constants {
    
    // User Roles
    public static final String ROLE_STUDENT = "STUDENT";
    public static final String ROLE_CATERER = "CATERER";
    public static final String ROLE_FACULTY = "FACULTY";
    
    // Meal Types
    public static final String MEAL_BREAKFAST = "BREAKFAST";
    public static final String MEAL_LUNCH = "LUNCH";
    public static final String MEAL_SNACKS = "SNACKS";
    public static final String MEAL_DINNER = "DINNER";
    
    // Booking Status
    public static final String BOOKING_PENDING = "PENDING";
    public static final String BOOKING_CONFIRMED = "CONFIRMED";
    public static final String BOOKING_PREPARING = "PREPARING";
    public static final String BOOKING_READY = "READY";
    public static final String BOOKING_DELIVERED = "DELIVERED";
    public static final String BOOKING_CANCELLED = "CANCELLED";
    
    // Delivery Status
    public static final String DELIVERY_PENDING = "PENDING";
    public static final String DELIVERY_PREPARING = "PREPARING";
    public static final String DELIVERY_READY = "READY";
    public static final String DELIVERY_OUT_FOR_DELIVERY = "OUT_FOR_DELIVERY";
    public static final String DELIVERY_DELIVERED = "DELIVERED";
    
    // Booking Types
    public static final String BOOKING_TYPE_STUDENT = "STUDENT_MEAL";
    public static final String BOOKING_TYPE_FACULTY = "FACULTY_REFRESHMENT";
    
    // Invoice Status
    public static final String INVOICE_DRAFT = "DRAFT";
    public static final String INVOICE_GENERATED = "GENERATED";
    public static final String INVOICE_PAID = "PAID";
    
    // Hall IDs
    public static final String HALL_HANSA_MEHTA = "hansa-mehta";
    public static final String HALL_KASTURBA_GANDHI = "kasturba-gandhi";
    public static final String HALL_PANDITA_GARGI = "pandita-gargi";
    public static final String HALL_SAROJINI_DEVI = "sarojini-devi";
    public static final String HALL_CENTRAL_CANTEEN = "central-canteen";
    
    // Session Attributes
    public static final String SESSION_USER = "user";
    public static final String SESSION_USER_ID = "userId";
    public static final String SESSION_USER_ROLE = "userRole";
    public static final String SESSION_USER_NAME = "userName";
    public static final String SESSION_USER_EMAIL = "userEmail";
    
    // Firestore Collections
    public static final String COLLECTION_USERS = "users";
    public static final String COLLECTION_HALLS = "halls";
    public static final String COLLECTION_MENUS = "menus";
    public static final String COLLECTION_BOOKINGS = "bookings";
    public static final String COLLECTION_DELIVERIES = "deliveries";
    public static final String COLLECTION_FACULTIES = "faculties";
    public static final String COLLECTION_DEPARTMENTS = "departments";
    public static final String COLLECTION_INVOICES = "invoices";
    
    // Error Messages
    public static final String ERROR_UNAUTHORIZED = "You are not authorized to access this resource";
    public static final String ERROR_INVALID_CREDENTIALS = "Invalid email or password";
    public static final String ERROR_USER_NOT_FOUND = "User not found";
    public static final String ERROR_MENU_NOT_FOUND = "Menu not found";
    public static final String ERROR_BOOKING_FAILED = "Failed to create booking";
    public static final String ERROR_FIREBASE_INIT = "Failed to initialize Firebase";
    
    // Success Messages
    public static final String SUCCESS_LOGIN = "Login successful";
    public static final String SUCCESS_LOGOUT = "Logout successful";
    public static final String SUCCESS_REGISTRATION = "Registration successful";
    public static final String SUCCESS_BOOKING = "Booking created successfully";
    public static final String SUCCESS_MENU_CREATED = "Menu created successfully";
    public static final String SUCCESS_DELIVERY_UPDATED = "Delivery status updated successfully";
    
    private Constants() {
        // Private constructor to prevent instantiation
    }
}
