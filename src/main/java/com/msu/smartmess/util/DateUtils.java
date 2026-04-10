package com.msu.smartmess.util;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;

public class DateUtils {
    
    private static final String DATE_FORMAT = "yyyy-MM-dd";
    private static final String DATETIME_FORMAT = "yyyy-MM-dd HH:mm:ss";
    private static final SimpleDateFormat dateFormatter = new SimpleDateFormat(DATE_FORMAT);
    private static final SimpleDateFormat dateTimeFormatter = new SimpleDateFormat(DATETIME_FORMAT);
    
    /**
     * Get current date in YYYY-MM-DD format
     */
    public static String getCurrentDate() {
        return dateFormatter.format(new Date());
    }
    
    /**
     * Format date to YYYY-MM-DD string
     */
    public static String formatDate(Date date) {
        if (date == null) {
            return null;
        }
        return dateFormatter.format(date);
    }
    
    /**
     * Format date to YYYY-MM-DD HH:mm:ss string
     */
    public static String formatDateTime(Date date) {
        if (date == null) {
            return null;
        }
        return dateTimeFormatter.format(date);
    }
    
    /**
     * Parse YYYY-MM-DD string to Date
     */
    public static Date parseDate(String dateStr) throws ParseException {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return null;
        }
        return dateFormatter.parse(dateStr);
    }
    
    /**
     * Parse YYYY-MM-DD HH:mm:ss string to Date
     */
    public static Date parseDateTime(String dateTimeStr) throws ParseException {
        if (dateTimeStr == null || dateTimeStr.trim().isEmpty()) {
            return null;
        }
        return dateTimeFormatter.parse(dateTimeStr);
    }
    
    /**
     * Check if a date string is today
     */
    public static boolean isToday(String dateStr) {
        return getCurrentDate().equals(dateStr);
    }
    
    /**
     * Check if a date is in the future
     */
    public static boolean isFutureDate(String dateStr) {
        try {
            Date date = parseDate(dateStr);
            Date today = parseDate(getCurrentDate());
            return date.after(today);
        } catch (ParseException e) {
            return false;
        }
    }
    
    /**
     * Check if a date is in the past
     */
    public static boolean isPastDate(String dateStr) {
        try {
            Date date = parseDate(dateStr);
            Date today = parseDate(getCurrentDate());
            return date.before(today);
        } catch (ParseException e) {
            return false;
        }
    }
    
    /**
     * Check if booking is allowed for a meal type on a given date
     * Snacks are always bookable, meals have time cutoffs
     */
    public static boolean isBookingAllowed(String mealType, String dateStr) {
        if (mealType == null || dateStr == null) return false;

        // Snacks always available
        if ("SNACKS".equalsIgnoreCase(mealType)) return true;

        // Check date
        if (isPastDate(dateStr)) return false;
        if (isFutureDate(dateStr)) return true;

        // Today: check time
        Calendar now = Calendar.getInstance();
        int currentHour = now.get(Calendar.HOUR_OF_DAY);
        int currentMinute = now.get(Calendar.MINUTE);
        int currentTime = currentHour * 60 + currentMinute;

        switch (mealType.toUpperCase()) {
            case "BREAKFAST":
                return currentTime >= 5 * 60; // visible from 5:00 AM onward
            case "LUNCH":
                return currentTime >= 10 * 60; // visible from 10:00 AM onward
            case "DINNER":
                return currentTime >= 17 * 60 + 30; // visible from 5:30 PM onward
            default:
                return false;
        }
    }
}
