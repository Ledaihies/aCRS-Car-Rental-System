package com.swp391.acrs.model;

public class InspectionImage {
    private int imageId;
    private int inspectionId;
    private String photoAngle;
    private String imageUrl;
    private String description;

    public InspectionImage() {}

    public int getImageId() { return imageId; }
    public void setImageId(int imageId) { this.imageId = imageId; }

    public int getInspectionId() { return inspectionId; }
    public void setInspectionId(int inspectionId) { this.inspectionId = inspectionId; }

    public String getPhotoAngle() { return photoAngle; }
    public void setPhotoAngle(String photoAngle) { this.photoAngle = photoAngle; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}
