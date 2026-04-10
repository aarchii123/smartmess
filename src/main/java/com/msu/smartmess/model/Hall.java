package com.msu.smartmess.model;

public class Hall {
    private String hallId;
    private String name;
    private String description;
    private boolean isActive;

    public Hall() {
        this.isActive = true;
    }

    public Hall(String hallId, String name, String description) {
        this.hallId = hallId;
        this.name = name;
        this.description = description;
        this.isActive = true;
    }

    // Getters and Setters
    public String getHallId() {
        return hallId;
    }

    public void setHallId(String hallId) {
        this.hallId = hallId;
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

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }
}
