package com.ecom.crud.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import jakarta.persistence.*;
import java.util.Date;

@Entity
@Table(name = "user_activity")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UserActivity {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
    
    @Column(nullable = false)
    @Enumerated(EnumType.STRING)
    private ActivityType type;
    
    @Column(nullable = false)
    private String description;
    
    @Column(nullable = false)
    @Temporal(TemporalType.TIMESTAMP)
    private Date timestamp;
    
    @Column(name = "ip_address")
    private String ipAddress;
    
    public enum ActivityType {
        LOGIN, LOGOUT, REGISTRATION, PROFILE_UPDATE, PASSWORD_CHANGE, 
        ORDER, PAYMENT, ADDRESS_CHANGE, CART_UPDATE
    }
}
