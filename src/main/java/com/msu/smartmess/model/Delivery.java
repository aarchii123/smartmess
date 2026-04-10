package com.msu.smartmess.model;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class Delivery {
    private String deliveryId;
    private String bookingId;
    private String status; // PENDING, PREPARING, READY, OUT_FOR_DELIVERY, DELIVERED
    private List<StatusUpdate> statusHistory;
    private Date estimatedTime;
    private Date actualDeliveryTime;
    private Date createdAt;
    private Date updatedAt;

    // Location tracking fields (for faculty delivery feature)
    private String currentLocationLat;
    private String currentLocationLng;
    private String notes;
    private int estimatedMinutes;

    public Delivery() {
        this.status = "PENDING";
        this.statusHistory = new ArrayList<>();
        this.createdAt = new Date();
        this.updatedAt = new Date();
        addStatusUpdate("PENDING", null);
    }

    public String getCurrentLocationLat() { return currentLocationLat; }
    public void setCurrentLocationLat(String currentLocationLat) { this.currentLocationLat = currentLocationLat; }
    public String getCurrentLocationLng() { return currentLocationLng; }
    public void setCurrentLocationLng(String currentLocationLng) { this.currentLocationLng = currentLocationLng; }
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
    public int getEstimatedMinutes() { return estimatedMinutes; }
    public void setEstimatedMinutes(int estimatedMinutes) { this.estimatedMinutes = estimatedMinutes; }

    // Inner class for status history
    public static class StatusUpdate {
        private String status;
        private Date timestamp;
        private String updatedBy;

        public StatusUpdate() {}

        public StatusUpdate(String status, Date timestamp, String updatedBy) {
            this.status = status;
            this.timestamp = timestamp;
            this.updatedBy = updatedBy;
        }

        public String getStatus() {
            return status;
        }

        public void setStatus(String status) {
            this.status = status;
        }

        public Date getTimestamp() {
            return timestamp;
        }

        public void setTimestamp(Date timestamp) {
            this.timestamp = timestamp;
        }

        public String getUpdatedBy() {
            return updatedBy;
        }

        public void setUpdatedBy(String updatedBy) {
            this.updatedBy = updatedBy;
        }
    }

    public void addStatusUpdate(String status, String updatedBy) {
        if (this.statusHistory == null) {
            this.statusHistory = new ArrayList<>();
        }
        this.statusHistory.add(new StatusUpdate(status, new Date(), updatedBy));
        this.status = status;
        this.updatedAt = new Date();
    }

    // Getters and Setters
    public String getDeliveryId() {
        return deliveryId;
    }

    public void setDeliveryId(String deliveryId) {
        this.deliveryId = deliveryId;
    }

    public String getBookingId() {
        return bookingId;
    }

    public void setBookingId(String bookingId) {
        this.bookingId = bookingId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public List<StatusUpdate> getStatusHistory() {
        return statusHistory;
    }

    public void setStatusHistory(List<StatusUpdate> statusHistory) {
        this.statusHistory = statusHistory;
    }

    public Date getEstimatedTime() {
        return estimatedTime;
    }

    public void setEstimatedTime(Date estimatedTime) {
        this.estimatedTime = estimatedTime;
    }

    public Date getActualDeliveryTime() {
        return actualDeliveryTime;
    }

    public void setActualDeliveryTime(Date actualDeliveryTime) {
        this.actualDeliveryTime = actualDeliveryTime;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }
}
