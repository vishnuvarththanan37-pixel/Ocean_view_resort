package model;

import javax.persistence.*;
import java.math.BigDecimal;
import javax.persistence.ManyToOne;
import javax.persistence.JoinColumn;
import javax.persistence.FetchType;
import javax.persistence.Transient;

@Entity
@Table(name = "rooms")
public class Room {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "room_id")
    private Integer roomId;

    @Column(name = "room_number")
    private String roomNumber;

    // Mapped via foreign key type_id to RoomTypeConfig table
    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "type_id", nullable = false)
    private RoomTypeConfig typeConfig;

    // Transient fields for backward compatibility with JSP/JSON
    @Transient
    private String roomType;

    @Transient
    private BigDecimal ratePerNight;

    @Transient
    private Integer maxOccupancy;

    @Column(name = "is_available")
    private Boolean isAvailable = true;

    private String description;

    @Column(name = "image_url", columnDefinition = "TEXT")
    private String imageUrl;

    // Constructors
    public Room() {
    }

    public Room(String roomType, BigDecimal ratePerNight, Boolean isAvailable, String description) {
        this.roomType = roomType;
        this.ratePerNight = ratePerNight;
        this.isAvailable = isAvailable;
        this.description = description;
    }

    // Getters and Setters
    public Integer getRoomId() {
        return roomId;
    }

    public void setRoomId(Integer roomId) {
        this.roomId = roomId;
    }

    public String getRoomNumber() {
        return roomNumber;
    }

    public void setRoomNumber(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getRoomType() {
        if (typeConfig != null) {
            return typeConfig.getTypeName();
        }
        return roomType;
    }

    public void setRoomType(String roomType) {
        this.roomType = roomType;
    }

    public BigDecimal getRatePerNight() {
        if (typeConfig != null) {
            return typeConfig.getRatePerNight();
        }
        return ratePerNight;
    }

    public void setRatePerNight(BigDecimal ratePerNight) {
        this.ratePerNight = ratePerNight;
    }

    public Integer getMaxOccupancy() {
        if (typeConfig != null) {
            return typeConfig.getMaxOccupancy();
        }
        return maxOccupancy;
    }

    public void setMaxOccupancy(Integer maxOccupancy) {
        this.maxOccupancy = maxOccupancy;
    }

    public RoomTypeConfig getTypeConfig() {
        return typeConfig;
    }

    public void setTypeConfig(RoomTypeConfig typeConfig) {
        this.typeConfig = typeConfig;
    }

    public Boolean getIsAvailable() {
        return isAvailable;
    }

    public void setIsAvailable(Boolean isAvailable) {
        this.isAvailable = isAvailable;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }
}
