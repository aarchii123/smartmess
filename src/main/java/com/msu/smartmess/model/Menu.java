package com.msu.smartmess.model;

import java.util.Date;
import java.util.List;

public class Menu {
    private String menuId;
    private String hallId;
    private String date; // YYYY-MM-DD format
    private String mealType; // BREAKFAST, LUNCH, SNACKS, DINNER
    private List<MenuItem> items;
    private double price;
    private boolean isAvailable;
    private String createdBy; // Caterer user ID
    private Date createdAt;
    private Date updatedAt;

    public Menu() {
        this.isAvailable = true;
        this.createdAt = new Date();
        this.updatedAt = new Date();
    }

    // Inner class for menu items
    public static class MenuItem {
        private String name;
        private String description;
        private boolean isVeg;
        private double price;

        public MenuItem() {}

        public MenuItem(String name, String description, boolean isVeg) {
            this.name = name;
            this.description = description;
            this.isVeg = isVeg;
        }

        public String getName() {
            return name;
        }

        public void setName(String name) {
            this.name = name;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }

        public boolean isVeg() {
            return isVeg;
        }

        public void setVeg(boolean veg) {
            isVeg = veg;
        }

        public double getPrice() {
            return price;
        }

        public void setPrice(double price) {
            this.price = price;
        }
    }

    // Getters and Setters
    public String getMenuId() {
        return menuId;
    }

    public void setMenuId(String menuId) {
        this.menuId = menuId;
    }

    public String getHallId() {
        return hallId;
    }

    public void setHallId(String hallId) {
        this.hallId = hallId;
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public String getMealType() {
        return mealType;
    }

    public void setMealType(String mealType) {
        this.mealType = mealType;
    }

    public List<MenuItem> getItems() {
        return items;
    }

    public void setItems(List<MenuItem> items) {
        this.items = items;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public boolean isAvailable() {
        return isAvailable;
    }

    public void setAvailable(boolean available) {
        isAvailable = available;
    }

    public String getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(String createdBy) {
        this.createdBy = createdBy;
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
