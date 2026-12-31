package com.ecomer.productmanagement.service;

import com.ecomer.productmanagement.entity.RoomAuditLog;
import com.ecomer.productmanagement.repository.RoomAuditLogRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Append-only Immutable Room Audit History Service.
 * Strictly provides record() and read-only getLogs() — NO edit or delete methods exist.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class RoomAuditLogService {

    private final RoomAuditLogRepository auditLogRepository;

    @Transactional
    public void recordSystemJobEvent(Long propertyId, Long roomId, String roomNumber, Long bookingId,
                                     String eventType, String prevRoomStatus, String newRoomStatus,
                                     String prevBookingStatus, String newBookingStatus,
                                     String customerName, String summary) {
        if (propertyId == null) return;
        auditLogRepository.save(RoomAuditLog.builder()
                .propertyId(propertyId)
                .roomId(roomId)
                .roomNumber(roomNumber)
                .bookingId(bookingId)
                .eventType(eventType)
                .previousRoomStatus(prevRoomStatus)
                .newRoomStatus(newRoomStatus)
                .previousBookingStatus(prevBookingStatus)
                .newBookingStatus(newBookingStatus)
                .actorType("SYSTEM_JOB")
                .actorUsername("SYSTEM AUTO-JOB")
                .actorRole("JOB_SERVICE")
                .customerName(customerName)
                .summary(summary)
                .createdAt(LocalDateTime.now())
                .build());
    }

    @Transactional
    public void recordManualEvent(Long propertyId, Long roomId, String roomNumber, Long bookingId,
                                  String eventType, String prevRoomStatus, String newRoomStatus,
                                  String prevBookingStatus, String newBookingStatus,
                                  String customerName, String summary) {
        if (propertyId == null) return;
        ActorInfo actor = resolveCurrentActor();
        auditLogRepository.save(RoomAuditLog.builder()
                .propertyId(propertyId)
                .roomId(roomId)
                .roomNumber(roomNumber)
                .bookingId(bookingId)
                .eventType(eventType)
                .previousRoomStatus(prevRoomStatus)
                .newRoomStatus(newRoomStatus)
                .previousBookingStatus(prevBookingStatus)
                .newBookingStatus(newBookingStatus)
                .actorType(actor.actorType)
                .actorUsername(actor.username)
                .actorRole(actor.role)
                .customerName(customerName)
                .summary(summary)
                .createdAt(LocalDateTime.now())
                .build());
    }

    @Transactional(readOnly = true)
    public List<RoomAuditLog> getPropertyLogs(Long propertyId, String actorType, int limit) {
        int safeLimit = Math.max(1, Math.min(limit, 300));
        if (propertyId == null) {
            return auditLogRepository.findAllByOrderByCreatedAtDesc(PageRequest.of(0, safeLimit));
        }
        if (actorType != null && !actorType.isBlank() && !"ALL".equalsIgnoreCase(actorType)) {
            return auditLogRepository.findByPropertyIdAndActorTypeOrderByCreatedAtDesc(
                    propertyId, actorType.trim().toUpperCase(), PageRequest.of(0, safeLimit));
        }
        return auditLogRepository.findByPropertyIdOrderByCreatedAtDesc(propertyId, PageRequest.of(0, safeLimit));
    }

    private ActorInfo resolveCurrentActor() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated() || "anonymousUser".equals(auth.getName())) {
            return new ActorInfo("STAFF", "system", "SYSTEM");
        }
        String username = auth.getName();
        String role = auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .filter(a -> a.startsWith("ROLE_"))
                .map(a -> a.substring(5))
                .filter(r -> !r.equals("MODERATOR"))
                .findFirst()
                .orElse("STAFF");
        String actorType = "USER".equalsIgnoreCase(role) || "CUSTOMER".equalsIgnoreCase(role)
                ? "CUSTOMER"
                : "STAFF";
        return new ActorInfo(actorType, username, role);
    }

    private record ActorInfo(String actorType, String username, String role) {}
}
