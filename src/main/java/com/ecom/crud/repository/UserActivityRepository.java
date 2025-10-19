package com.ecom.crud.repository;

import com.ecom.crud.model.UserActivity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Date;
import java.util.List;

@Repository
public interface UserActivityRepository extends JpaRepository<UserActivity, Long> {
    
    List<UserActivity> findByUserId(Long userId);
    
    Page<UserActivity> findByUserId(Long userId, Pageable pageable);
    
    Page<UserActivity> findByUserIdAndTimestampBetween(Long userId, Date startDate, Date endDate, Pageable pageable);
    
    Page<UserActivity> findByUserIdAndType(Long userId, UserActivity.ActivityType type, Pageable pageable);
    
    Page<UserActivity> findByTimestampBetween(Date startDate, Date endDate, Pageable pageable);
}
