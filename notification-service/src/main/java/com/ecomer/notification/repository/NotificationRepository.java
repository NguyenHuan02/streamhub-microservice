package com.ecomer.notification.repository;

import com.ecomer.notification.entity.Notification;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NotificationRepository extends JpaRepository<Notification, Long> {

    @Query("SELECT n FROM Notification n WHERE LOWER(n.recipientUsername) = LOWER(:username) OR n.recipientUsername = 'ALL' OR (LOWER(:username) IN ('agent', 'nguyen_agent', 'admin') AND LOWER(n.recipientUsername) IN ('agent', 'nguyen_agent', 'admin')) ORDER BY n.createdAt DESC")
    List<Notification> findByRecipientUsernameIgnoreCase(@Param("username") String username);

    @Query("SELECT COUNT(n) FROM Notification n WHERE (LOWER(n.recipientUsername) = LOWER(:username) OR n.recipientUsername = 'ALL' OR (LOWER(:username) IN ('agent', 'nguyen_agent', 'admin') AND LOWER(n.recipientUsername) IN ('agent', 'nguyen_agent', 'admin'))) AND n.isRead = false")
    long countUnreadByRecipientUsername(@Param("username") String username);
}
