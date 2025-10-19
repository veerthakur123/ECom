package com.ecom.crud.service;

import com.ecom.crud.model.UserActivity;
import com.ecom.crud.model.User;
import com.ecom.crud.repository.UserActivityRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;

@Service
public class UserActivityService {

    private final UserActivityRepository userActivityRepository;

    public UserActivityService(UserActivityRepository userActivityRepository) {
        this.userActivityRepository = userActivityRepository;
    }

    public UserActivity logActivity(User user, UserActivity.ActivityType type, String description) {
        return logActivity(user, type, description, null);
    }

    public UserActivity logActivity(User user, UserActivity.ActivityType type, String description, String ipAddress) {
        UserActivity activity = new UserActivity();
        activity.setUser(user);
        activity.setType(type);
        activity.setDescription(description);
        activity.setTimestamp(new Date());
        activity.setIpAddress(ipAddress);
        
        return userActivityRepository.save(activity);
    }
    
    public List<UserActivity> findUserActivities(Long userId) {
        return userActivityRepository.findByUserId(userId);
    }
    
    public Page<UserActivity> findUserActivities(Long userId, Pageable pageable) {
        return userActivityRepository.findByUserId(userId, pageable);
    }
    
    public Page<UserActivity> findUserActivitiesByDate(Long userId, Date startDate, Date endDate, Pageable pageable) {
        return userActivityRepository.findByUserIdAndTimestampBetween(userId, startDate, endDate, pageable);
    }
    
    public Page<UserActivity> findUserActivitiesByType(Long userId, UserActivity.ActivityType type, Pageable pageable) {
        return userActivityRepository.findByUserIdAndType(userId, type, pageable);
    }
    
    public Page<UserActivity> findActivitiesByDateRange(Date startDate, Date endDate, Pageable pageable) {
        return userActivityRepository.findByTimestampBetween(startDate, endDate, pageable);
    }
}
