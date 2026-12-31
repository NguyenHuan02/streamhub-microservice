package com.ecomer.support.service;

import com.ecomer.support.entity.SupportCannedResponse;
import com.ecomer.support.entity.SupportMessage;
import com.ecomer.support.entity.SupportTicket;
import com.ecomer.support.repository.SupportCannedResponseRepository;
import com.ecomer.support.repository.SupportMessageRepository;
import com.ecomer.support.repository.SupportTicketRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.NumberFormat;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.Year;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class SupportDeskService {

    private final SupportTicketRepository ticketRepository;
    private final SupportMessageRepository messageRepository;
    private final SupportCannedResponseRepository macroRepository;
    private final SmartSupportIntelligenceService intelligenceService;
    private final SupportRealtimeService realtimeService;

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> createTicket(
            String username,
            Long userId,
            String userRole,
            Map<String, Object> payload) {

        String subject = str(payload.get("subject"));
        String content = str(payload.get("content"));
        if (subject.isBlank()) {
            throw new IllegalArgumentException("Vui lòng nhập tiêu đề yêu cầu hỗ trợ.");
        }
        if (content.isBlank()) {
            throw new IllegalArgumentException("Vui lòng mô tả chi tiết vấn đề bạn cần hỗ trợ.");
        }

        String requestedCategory = str(payload.get("category"));
        String requestedPriority = str(payload.get("priority"));
        String requestedTicketType = str(payload.get("ticketType"));
        String requestedDisputeReason = str(payload.get("disputeReason"));
        boolean refundRequested = Boolean.TRUE.equals(payload.get("refundRequested"))
                || "true".equalsIgnoreCase(str(payload.get("refundRequested")))
                || "REFUND_CLAIM".equalsIgnoreCase(requestedTicketType);

        var triage = intelligenceService.triage(
                subject, content, requestedCategory, requestedPriority,
                requestedTicketType, requestedDisputeReason, refundRequested);

        if ("REFUND_CLAIM".equalsIgnoreCase(triage.ticketType())) {
            refundRequested = true;
        }

        long seq = ticketRepository.countAllRaw() + 1;
        String ticketCode = String.format("CSKH-%d-%04d", Year.now().getValue(), seq);

        String fullName = str(payload.get("userFullName"));
        if (fullName.isBlank()) fullName = username;

        BigDecimal paidAmount = parseDecimal(payload.get("paidAmount"));
        BigDecimal refundAmountReq = parseDecimal(payload.get("refundAmountRequested"));
        if (refundRequested && refundAmountReq == null && paidAmount != null) {
            refundAmountReq = paidAmount;
        }

        String paymentMethod = str(payload.get("paymentMethod")).toUpperCase(Locale.ROOT);
        if (paymentMethod.isBlank() && refundRequested) {
            paymentMethod = "VNPAY";
        }
        String refundDestination = str(payload.get("refundDestination"));
        if (refundDestination.isBlank() && refundRequested) {
            refundDestination = "Hoàn trực tuyến về tài khoản / ví thanh toán gốc (" + paymentMethod + ")";
        }

        Long bookingId = parseLong(payload.get("bookingId"));
        String bookingRef = str(payload.get("bookingRef"));
        if (bookingRef.isBlank() && bookingId != null) {
            bookingRef = "#BK-" + bookingId;
        }

        LocalDateTime now = LocalDateTime.now();
        SupportTicket ticket = SupportTicket.builder()
                .ticketCode(ticketCode)
                .userId(userId)
                .username(username)
                .userFullName(fullName)
                .userEmail(str(payload.get("userEmail")))
                .userPhone(str(payload.get("userPhone")))
                .userRole(userRole != null && !userRole.isBlank() ? userRole : "USER")
                .subject(subject)
                .category(triage.category())
                .priority(triage.priority())
                .status("OPEN")
                .bookingRef(bookingRef)
                .ticketType(triage.ticketType())
                .disputeReason(triage.disputeReason())
                .bookingId(bookingId)
                .propertyName(str(payload.get("propertyName")))
                .roomInfo(str(payload.get("roomInfo")))
                .paidAmount(paidAmount)
                .paymentMethod(paymentMethod)
                .refundRequested(refundRequested)
                .refundAmountRequested(refundAmountReq)
                .refundStatus(refundRequested ? "PENDING_REVIEW" : "NONE")
                .refundDestination(refundDestination)
                .sentiment(triage.sentiment())
                .smartSummary(triage.smartSummary())
                .slaDueAt(triage.slaDueAt())
                .unreadByAdmin(1)
                .unreadByUser(1)
                .lastMessagePreview(truncate(content, 180))
                .lastMessageAt(now)
                .validFlag(1)
                .build();

        SupportTicket saved = ticketRepository.save(ticket);

        // 1. Customer opening message
        SupportMessage userMsg = messageRepository.save(SupportMessage.builder()
                .ticketId(saved.getId())
                .senderUsername(username)
                .senderName(fullName)
                .senderRole("CUSTOMER")
                .content(content)
                .isInternalNote(false)
                .attachmentUrl(str(payload.get("attachmentUrl")))
                .createdAt(now)
                .build());

        // 2. Smart instant system acknowledgement
        SupportMessage autoReply = messageRepository.save(SupportMessage.builder()
                .ticketId(saved.getId())
                .senderUsername("smartstay-cskh")
                .senderName("Trợ lý CSKH Thông Minh SmartStay")
                .senderRole("SYSTEM")
                .content(intelligenceService.buildAutoAcknowledgement(saved))
                .isInternalNote(false)
                .createdAt(now.plusSeconds(1))
                .build());

        realtimeService.broadcastEvent("ticket_created", toTicketView(saved));
        realtimeService.notifyAdmins(
                username,
                "SUPPORT_TICKET",
                "Phiếu CSKH mới [" + saved.getTicketCode() + "] · " + intelligenceService.getPriorityLabel(saved.getPriority()),
                fullName + ": " + saved.getSubject()
        );

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("ticket", toTicketView(saved));
        result.put("messages", List.of(userMsg, autoReply));
        return result;
    }

    @Transactional(readOnly = true)
    public List<Map<String, Object>> listMyTickets(String username) {
        return ticketRepository.findByUsernameOrderByLastMessageAtDesc(username).stream()
                .map(this::toTicketView)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<Map<String, Object>> listAdminTickets(
            String status, String priority, String category, String ticketType, String refundStatus, String keyword) {
        String st = status != null ? status.trim().toUpperCase(Locale.ROOT) : "ALL";
        String pr = priority != null ? priority.trim().toUpperCase(Locale.ROOT) : "ALL";
        String cat = category != null ? category.trim().toUpperCase(Locale.ROOT) : "ALL";
        String tt = ticketType != null ? ticketType.trim().toUpperCase(Locale.ROOT) : "ALL";
        String rs = refundStatus != null ? refundStatus.trim().toUpperCase(Locale.ROOT) : "ALL";
        String kw = keyword != null ? keyword.trim().toLowerCase(Locale.ROOT) : "";

        return ticketRepository.findAllByOrderByLastMessageAtDesc().stream()
                .filter(t -> "ALL".equals(st) || st.isBlank() || st.equalsIgnoreCase(t.getStatus()))
                .filter(t -> "ALL".equals(pr) || pr.isBlank() || pr.equalsIgnoreCase(t.getPriority()))
                .filter(t -> "ALL".equals(cat) || cat.isBlank() || cat.equalsIgnoreCase(t.getCategory()))
                .filter(t -> {
                    if ("ALL".equals(tt) || tt.isBlank()) return true;
                    if ("DISPUTES".equals(tt)) {
                        return "COMPLAINT".equalsIgnoreCase(t.getTicketType())
                                || "REFUND_CLAIM".equalsIgnoreCase(t.getTicketType())
                                || Boolean.TRUE.equals(t.getRefundRequested());
                    }
                    return tt.equalsIgnoreCase(t.getTicketType());
                })
                .filter(t -> {
                    if ("ALL".equals(rs) || rs.isBlank()) return true;
                    if ("ACTION_REQUIRED".equals(rs)) {
                        return "PENDING_REVIEW".equalsIgnoreCase(t.getRefundStatus())
                                || "INVESTIGATING".equalsIgnoreCase(t.getRefundStatus());
                    }
                    return rs.equalsIgnoreCase(t.getRefundStatus());
                })
                .filter(t -> {
                    if (kw.isEmpty()) return true;
                    String hay = (str(t.getTicketCode()) + " " + str(t.getSubject()) + " " + str(t.getUsername())
                            + " " + str(t.getUserFullName()) + " " + str(t.getUserEmail()) + " " + str(t.getBookingRef())
                            + " " + str(t.getPropertyName()) + " " + str(t.getRefundTransactionRef()))
                            .toLowerCase(Locale.ROOT);
                    return hay.contains(kw);
                })
                .map(this::toTicketView)
                .collect(Collectors.toList());
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> getTicketDetail(Long ticketId, String requesterUsername, boolean isAdmin) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        if (!isAdmin && !ticket.getUsername().equalsIgnoreCase(requesterUsername)) {
            throw new SecurityException("Bạn không có quyền xem phiếu hỗ trợ này.");
        }

        // Clear unread badge for the viewer
        if (isAdmin && ticket.getUnreadByAdmin() != null && ticket.getUnreadByAdmin() > 0) {
            ticket.setUnreadByAdmin(0);
            ticketRepository.save(ticket);
        } else if (!isAdmin && ticket.getUnreadByUser() != null && ticket.getUnreadByUser() > 0) {
            ticket.setUnreadByUser(0);
            ticketRepository.save(ticket);
        }

        List<SupportMessage> messages = isAdmin
                ? messageRepository.findByTicketIdOrderByCreatedAtAsc(ticketId)
                : messageRepository.findByTicketIdAndIsInternalNoteFalseOrderByCreatedAtAsc(ticketId);

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("ticket", toTicketView(ticket));
        resp.put("messages", messages);
        return resp;
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> postMessage(
            Long ticketId,
            String senderUsername,
            String senderName,
            boolean isAdmin,
            Map<String, Object> payload) {

        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        if (!isAdmin && !ticket.getUsername().equalsIgnoreCase(senderUsername)) {
            throw new SecurityException("Bạn không có quyền gửi tin nhắn trong phiếu hỗ trợ này.");
        }

        String content = str(payload.get("content"));
        if (content.isBlank()) {
            throw new IllegalArgumentException("Nội dung tin nhắn không được để trống.");
        }

        boolean isInternalNote = isAdmin && Boolean.TRUE.equals(payload.get("isInternalNote"));
        LocalDateTime now = LocalDateTime.now();

        SupportMessage savedMsg = messageRepository.save(SupportMessage.builder()
                .ticketId(ticketId)
                .senderUsername(senderUsername)
                .senderName(senderName != null && !senderName.isBlank() ? senderName : (isAdmin ? "CSKH SmartStay" : senderUsername))
                .senderRole(isAdmin ? "ADMIN" : "CUSTOMER")
                .content(content)
                .isInternalNote(isInternalNote)
                .attachmentUrl(str(payload.get("attachmentUrl")))
                .createdAt(now)
                .build());

        if (!isInternalNote) {
            ticket.setLastMessagePreview(truncate(content, 180));
            ticket.setLastMessageAt(now);

            if (isAdmin) {
                if (ticket.getFirstResponseAt() == null) {
                    ticket.setFirstResponseAt(now);
                }
                if (ticket.getAssignedAdmin() == null || ticket.getAssignedAdmin().isBlank()) {
                    ticket.setAssignedAdmin(senderUsername);
                }
                if ("OPEN".equalsIgnoreCase(ticket.getStatus())) {
                    ticket.setStatus("IN_PROGRESS");
                }
                ticket.setUnreadByUser((ticket.getUnreadByUser() != null ? ticket.getUnreadByUser() : 0) + 1);
                ticket.setUnreadByAdmin(0);
            } else {
                // Customer replied -> re-open if waiting/resolved
                if ("WAITING_CUSTOMER".equalsIgnoreCase(ticket.getStatus()) || "RESOLVED".equalsIgnoreCase(ticket.getStatus())) {
                    ticket.setStatus("IN_PROGRESS");
                }
                ticket.setUnreadByAdmin((ticket.getUnreadByAdmin() != null ? ticket.getUnreadByAdmin() : 0) + 1);
                ticket.setUnreadByUser(0);
            }
            ticketRepository.save(ticket);

            Map<String, Object> eventPayload = Map.of(
                    "ticketId", ticketId,
                    "ticket", toTicketView(ticket),
                    "message", savedMsg
            );
            realtimeService.broadcastEvent("message_created", eventPayload);

            if (isAdmin) {
                realtimeService.notifyUser(
                        ticket.getUsername(),
                        senderUsername,
                        "SUPPORT_REPLY",
                        "CSKH SmartStay đã phản hồi [" + ticket.getTicketCode() + "]",
                        truncate(content, 140),
                        "/support?ticketId=" + ticket.getId()
                );
            } else {
                realtimeService.notifyAdmins(
                        senderUsername,
                        "SUPPORT_TICKET",
                        "Khách hàng phản hồi [" + ticket.getTicketCode() + "]",
                        (ticket.getUserFullName() != null ? ticket.getUserFullName() : senderUsername) + ": " + truncate(content, 120)
                );
            }
        }

        // Increment macro usage if macroId passed
        if (payload.get("macroId") instanceof Number n) {
            macroRepository.findById(n.longValue()).ifPresent(m -> {
                m.setUsageCount((m.getUsageCount() != null ? m.getUsageCount() : 0) + 1);
                macroRepository.save(m);
            });
        }

        return Map.of(
                "ticket", toTicketView(ticket),
                "message", savedMsg
        );
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> assignTicket(Long ticketId, String adminUsername) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        ticket.setAssignedAdmin(adminUsername);
        if ("OPEN".equalsIgnoreCase(ticket.getStatus())) {
            ticket.setStatus("IN_PROGRESS");
        }
        SupportTicket saved = ticketRepository.save(ticket);
        realtimeService.broadcastEvent("ticket_updated", toTicketView(saved));
        return toTicketView(saved);
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> updateTicketMeta(Long ticketId, String adminUsername, Map<String, Object> payload) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        String prevStatus = ticket.getStatus();

        String nextStatus = str(payload.get("status")).toUpperCase(Locale.ROOT);
        if (!nextStatus.isBlank()) {
            ticket.setStatus(nextStatus);
            if (("RESOLVED".equals(nextStatus) || "CLOSED".equals(nextStatus)) && ticket.getResolvedAt() == null) {
                ticket.setResolvedAt(LocalDateTime.now());
            }
            if ("OPEN".equals(nextStatus) || "IN_PROGRESS".equals(nextStatus)) {
                ticket.setResolvedAt(null);
            }
        }

        String nextPriority = str(payload.get("priority")).toUpperCase(Locale.ROOT);
        if (!nextPriority.isBlank()) {
            ticket.setPriority(nextPriority);
        }

        String nextCategory = str(payload.get("category")).toUpperCase(Locale.ROOT);
        if (!nextCategory.isBlank()) {
            ticket.setCategory(nextCategory);
        }

        if (payload.containsKey("assignedAdmin")) {
            ticket.setAssignedAdmin(str(payload.get("assignedAdmin")));
        }

        SupportTicket saved = ticketRepository.save(ticket);

        if (!nextStatus.isBlank() && !nextStatus.equalsIgnoreCase(prevStatus)) {
            if ("RESOLVED".equals(nextStatus)) {
                messageRepository.save(SupportMessage.builder()
                        .ticketId(ticketId)
                        .senderUsername("smartstay-cskh")
                        .senderName("Hệ thống CSKH SmartStay")
                        .senderRole("SYSTEM")
                        .content("Phiếu hỗ trợ [" + saved.getTicketCode() + "] đã được chuyên viên đánh dấu Hoàn tất. Quý khách có thể đánh giá mức độ hài lòng (1–5 sao) ngay phía trên hoặc nhắn tiếp nếu cần hỗ trợ thêm.")
                        .isInternalNote(false)
                        .build());
                realtimeService.notifyUser(
                        saved.getUsername(),
                        adminUsername,
                        "SUPPORT_RESOLVED",
                        "Yêu cầu [" + saved.getTicketCode() + "] đã được giải quyết",
                        "Cảm ơn bạn đã sử dụng SmartStay. Hãy đánh giá trải nghiệm CSKH (1–5 sao) nhé!",
                        "/support?ticketId=" + saved.getId()
                );
            }
        }

        realtimeService.broadcastEvent("ticket_updated", toTicketView(saved));
        return toTicketView(saved);
    }

    /**
     * Dedicated Admin Portal Complaint Investigation & Online Refund Decision workflow.
     * Supports: INVESTIGATING | APPROVED | REFUNDED | REJECTED
     */
    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> processRefundDecision(Long ticketId, String adminUsername, Map<String, Object> payload) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu khiếu nại #" + ticketId));

        String decision = str(payload.get("decision")).toUpperCase(Locale.ROOT);
        if (!List.of("INVESTIGATING", "APPROVED", "REFUNDED", "REJECTED").contains(decision)) {
            throw new IllegalArgumentException("Trạng thái xử lý hoàn tiền không hợp lệ (INVESTIGATING, APPROVED, REFUNDED, REJECTED).");
        }

        String resolutionSummary = str(payload.get("resolutionSummary"));
        if (resolutionSummary.isBlank() && ("REJECTED".equals(decision) || "APPROVED".equals(decision) || "REFUNDED".equals(decision))) {
            throw new IllegalArgumentException("Vui lòng nhập lý do xác minh / kết luận xử lý khiếu nại minh bạch gửi khách hàng.");
        }

        String refundMethod = str(payload.get("refundMethod")).toUpperCase(Locale.ROOT);
        if (refundMethod.contains("CASH") || refundMethod.contains("OFFLINE") || refundMethod.contains("TIỀN MẶT")) {
            throw new IllegalArgumentException("SmartStay chỉ hỗ trợ hoàn tiền 100% trực tuyến (VNPAY, MoMo, VietQR, Thẻ thanh toán gốc).");
        }

        BigDecimal approvedAmount = parseDecimal(payload.get("approvedAmount"));
        if (("APPROVED".equals(decision) || "REFUNDED".equals(decision))) {
            if (approvedAmount == null) {
                approvedAmount = ticket.getRefundAmountRequested() != null
                        ? ticket.getRefundAmountRequested()
                        : ticket.getPaidAmount();
            }
            if (approvedAmount == null || approvedAmount.compareTo(BigDecimal.ZERO) <= 0) {
                throw new IllegalArgumentException("Vui lòng nhập số tiền hoàn trực tuyến hợp lệ (> 0đ).");
            }
            ticket.setRefundAmountApproved(approvedAmount);
        }

        String refundDest = str(payload.get("refundDestination"));
        if (!refundDest.isBlank()) {
            ticket.setRefundDestination(refundDest);
        } else if (!refundMethod.isBlank()) {
            ticket.setRefundDestination("Hoàn trực tuyến qua " + refundMethod);
        }

        String txRef = str(payload.get("refundTransactionRef"));
        if (("APPROVED".equals(decision) || "REFUNDED".equals(decision)) && txRef.isBlank()) {
            if (ticket.getRefundTransactionRef() == null || ticket.getRefundTransactionRef().isBlank()) {
                txRef = String.format("RF-%d-%06d", Year.now().getValue(), (System.currentTimeMillis() % 900000L) + 100000L);
            } else {
                txRef = ticket.getRefundTransactionRef();
            }
        }
        if (!txRef.isBlank()) {
            ticket.setRefundTransactionRef(txRef);
        }

        LocalDateTime now = LocalDateTime.now();
        ticket.setRefundRequested(true);
        if ("GENERAL".equalsIgnoreCase(ticket.getTicketType())) {
            ticket.setTicketType("REFUND_CLAIM");
        }
        ticket.setRefundStatus(decision);
        if (!resolutionSummary.isBlank()) {
            ticket.setResolutionSummary(resolutionSummary);
        }
        ticket.setResolvedByAdmin(adminUsername);
        if (ticket.getAssignedAdmin() == null || ticket.getAssignedAdmin().isBlank()) {
            ticket.setAssignedAdmin(adminUsername);
        }
        if (ticket.getFirstResponseAt() == null) {
            ticket.setFirstResponseAt(now);
        }

        if ("INVESTIGATING".equals(decision)) {
            ticket.setStatus("IN_PROGRESS");
        } else if ("APPROVED".equals(decision)) {
            ticket.setStatus("IN_PROGRESS");
            ticket.setRefundProcessedAt(now);
        } else if ("REFUNDED".equals(decision)) {
            ticket.setStatus("RESOLVED");
            ticket.setResolvedAt(now);
            ticket.setRefundProcessedAt(now);
        } else if ("REJECTED".equals(decision)) {
            ticket.setStatus("WAITING_CUSTOMER");
            ticket.setRefundProcessedAt(now);
        }

        String systemText = buildRefundDecisionChatMessage(ticket, decision, resolutionSummary, approvedAmount, txRef);
        ticket.setLastMessagePreview(truncate(systemText, 180));
        ticket.setLastMessageAt(now);
        ticket.setUnreadByUser((ticket.getUnreadByUser() != null ? ticket.getUnreadByUser() : 0) + 1);
        ticket.setUnreadByAdmin(0);

        SupportTicket saved = ticketRepository.save(ticket);

        SupportMessage sysMsg = messageRepository.save(SupportMessage.builder()
                .ticketId(ticketId)
                .senderUsername(adminUsername)
                .senderName("Bộ phận Xử lý Khiếu nại & Tài chính Sàn SmartStay")
                .senderRole("SYSTEM")
                .content(systemText)
                .isInternalNote(false)
                .createdAt(now)
                .build());

        Map<String, Object> ticketView = toTicketView(saved);
        realtimeService.broadcastEvent("ticket_updated", ticketView);
        realtimeService.broadcastEvent("message_created", Map.of(
                "ticketId", ticketId,
                "ticket", ticketView,
                "message", sysMsg
        ));

        String notifTitle = switch (decision) {
            case "INVESTIGATING" -> "Đang xác minh khiếu nại [" + saved.getTicketCode() + "]";
            case "APPROVED" -> "Đã duyệt hoàn tiền Online [" + saved.getTicketCode() + "]";
            case "REFUNDED" -> "Hoàn tiền Online thành công [" + saved.getTicketCode() + "]";
            default -> "Cập nhật kết quả khiếu nại [" + saved.getTicketCode() + "]";
        };
        realtimeService.notifyUser(
                saved.getUsername(),
                adminUsername,
                "SUPPORT_REFUND_DECISION",
                notifTitle,
                truncate(resolutionSummary.isBlank() ? systemText : resolutionSummary, 150),
                "/support?ticketId=" + saved.getId()
        );

        return Map.of(
                "ticket", ticketView,
                "message", sysMsg
        );
    }

    private String buildRefundDecisionChatMessage(
            SupportTicket ticket, String decision, String resolutionSummary, BigDecimal approvedAmount, String txRef) {
        String amountFormatted = approvedAmount != null
                ? NumberFormat.getInstance(Locale.forLanguageTag("vi-VN")).format(approvedAmount) + "đ"
                : "";
        String bookingLabel = ticket.getBookingRef() != null && !ticket.getBookingRef().isBlank()
                ? " (" + ticket.getBookingRef() + ")"
                : "";
        return switch (decision) {
            case "INVESTIGATING" ->
                    "[CẬP NHẬT XÁC MINH KHIẾU NẠI" + bookingLabel + "]\n" +
                    "• Trạng thái: Chuyên viên CSKH sàn đang điều tra nguyên nhân với hệ thống & cơ sở lưu trú.\n" +
                    (!resolutionSummary.isBlank() ? "• Ghi nhận ban đầu: " + resolutionSummary + "\n" : "") +
                    "• Quý khách có thể tiếp tục nhắn tin hoặc gửi thêm ảnh minh chứng ngay tại khung chat này.";
            case "APPROVED" ->
                    "[QUYẾT ĐỊNH PHÊ DUYỆT HOÀN TIỀN TRỰC TUYẾN" + bookingLabel + "]\n" +
                    "• Trạng thái: ĐÃ DUYỆT HOÀN TIỀN ONLINE\n" +
                    "• Số tiền được duyệt hoàn: " + amountFormatted + "\n" +
                    "• Kênh hoàn tiền: " + str(ticket.getRefundDestination()) + "\n" +
                    "• Mã tham chiếu lệnh hoàn: " + txRef + "\n" +
                    "• Kết luận & Lý do giải trình: " + resolutionSummary;
            case "REFUNDED" ->
                    "[BIÊN NHẬN HOÀN TIỀN TRỰC TUYẾN THÀNH CÔNG" + bookingLabel + "]\n" +
                    "• Trạng thái: ĐÃ CHUYỂN HOÀN TIỀN ONLINE\n" +
                    "• Số tiền đã hoàn: " + amountFormatted + "\n" +
                    "• Kênh nhận tiền: " + str(ticket.getRefundDestination()) + "\n" +
                    "• Mã giao dịch hoàn tiền: " + txRef + "\n" +
                    "• Lý do xác minh & Kết luận của sàn: " + resolutionSummary + "\n" +
                    "Tiền sẽ hiển thị trên tài khoản / ví thanh toán gốc của quý khách trong vòng 1–24 giờ làm việc.";
            default ->
                    "[KẾT QUẢ XÁC MINH KHIẾU NẠI & HOÀN TIỀN" + bookingLabel + "]\n" +
                    "• Trạng thái: CHƯA ĐỦ ĐIỀU KIỆN HOÀN TIỀN\n" +
                    "• Lý do chi tiết từ Ban Quản trị Sàn: " + resolutionSummary + "\n" +
                    "• Nếu quý khách có thêm chứng từ / hình ảnh bổ sung, vui lòng phản hồi trực tiếp tại khung chat này để chuyên viên xem xét lại.";
        };
    }

    @Transactional(rollbackFor = Throwable.class)
    public Map<String, Object> submitCsatRating(Long ticketId, String username, Map<String, Object> payload) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        if (!ticket.getUsername().equalsIgnoreCase(username)) {
            throw new SecurityException("Bạn chỉ có thể đánh giá phiếu hỗ trợ của chính mình.");
        }
        int rating = payload.get("rating") instanceof Number n ? n.intValue() : 5;
        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Điểm hài lòng phải từ 1 đến 5 sao.");
        }
        ticket.setCsatRating(rating);
        ticket.setCsatComment(str(payload.get("comment")));
        if ("RESOLVED".equalsIgnoreCase(ticket.getStatus())) {
            ticket.setStatus("CLOSED");
        }
        SupportTicket saved = ticketRepository.save(ticket);
        realtimeService.broadcastEvent("ticket_updated", toTicketView(saved));
        return toTicketView(saved);
    }

    @Transactional(readOnly = true)
    public Map<String, Object> suggestSmartReplies(Long ticketId) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        List<SupportMessage> messages = messageRepository.findByTicketIdOrderByCreatedAtAsc(ticketId);
        List<Map<String, String>> drafts = intelligenceService.generateSmartDraftReplies(ticket, messages);
        return Map.of(
                "ticketId", ticketId,
                "ticketCode", ticket.getTicketCode(),
                "sentiment", ticket.getSentiment(),
                "drafts", drafts
        );
    }

    @Transactional(rollbackFor = Throwable.class)
    public void softDeleteTicket(Long ticketId) {
        SupportTicket ticket = ticketRepository.findById(ticketId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phiếu hỗ trợ #" + ticketId));
        ticket.setValidFlag(2);
        ticketRepository.save(ticket);
    }

    @Transactional(readOnly = true)
    public Map<String, Object> getAnalytics() {
        List<SupportTicket> all = ticketRepository.findAll();
        LocalDateTime now = LocalDateTime.now();

        long total = all.size();
        long openCount = all.stream().filter(t -> "OPEN".equalsIgnoreCase(t.getStatus())).count();
        long inProgressCount = all.stream().filter(t -> "IN_PROGRESS".equalsIgnoreCase(t.getStatus()) || "WAITING_CUSTOMER".equalsIgnoreCase(t.getStatus())).count();
        long resolvedCount = all.stream().filter(t -> "RESOLVED".equalsIgnoreCase(t.getStatus()) || "CLOSED".equalsIgnoreCase(t.getStatus())).count();
        long urgentCount = all.stream().filter(t -> "URGENT".equalsIgnoreCase(t.getPriority()) && !"RESOLVED".equalsIgnoreCase(t.getStatus()) && !"CLOSED".equalsIgnoreCase(t.getStatus())).count();
        long slaBreached = all.stream().filter(t -> isSlaBreached(t, now)).count();
        long unreadAdminTotal = all.stream().mapToLong(t -> t.getUnreadByAdmin() != null ? t.getUnreadByAdmin() : 0).sum();

        List<SupportTicket> rated = all.stream().filter(t -> t.getCsatRating() != null).collect(Collectors.toList());
        double avgCsat = rated.isEmpty() ? 4.9 : Math.round(rated.stream().mapToInt(SupportTicket::getCsatRating).average().orElse(4.9) * 10.0) / 10.0;

        List<Long> firstRespMins = all.stream()
                .filter(t -> t.getCreatedAt() != null && t.getFirstResponseAt() != null)
                .map(t -> Math.max(1L, Duration.between(t.getCreatedAt(), t.getFirstResponseAt()).toMinutes()))
                .collect(Collectors.toList());
        long avgFirstResponseMin = firstRespMins.isEmpty() ? 8L : Math.round(firstRespMins.stream().mapToLong(Long::longValue).average().orElse(8.0));

        Map<String, Long> byCategory = all.stream()
                .collect(Collectors.groupingBy(t -> t.getCategory() != null ? t.getCategory() : "OTHER", Collectors.counting()));

        long complaintCount = all.stream()
                .filter(t -> "COMPLAINT".equalsIgnoreCase(t.getTicketType()) || "REFUND_CLAIM".equalsIgnoreCase(t.getTicketType()) || Boolean.TRUE.equals(t.getRefundRequested()))
                .count();
        long pendingRefunds = all.stream()
                .filter(t -> "PENDING_REVIEW".equalsIgnoreCase(t.getRefundStatus()) || "INVESTIGATING".equalsIgnoreCase(t.getRefundStatus()))
                .count();
        long approvedRefunds = all.stream()
                .filter(t -> "APPROVED".equalsIgnoreCase(t.getRefundStatus()) || "REFUNDED".equalsIgnoreCase(t.getRefundStatus()))
                .count();
        BigDecimal totalRefundedAmount = all.stream()
                .filter(t -> ("APPROVED".equalsIgnoreCase(t.getRefundStatus()) || "REFUNDED".equalsIgnoreCase(t.getRefundStatus())) && t.getRefundAmountApproved() != null)
                .map(SupportTicket::getRefundAmountApproved)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("total", total);
        stats.put("open", openCount);
        stats.put("inProgress", inProgressCount);
        stats.put("resolved", resolvedCount);
        stats.put("urgentActive", urgentCount);
        stats.put("slaBreached", slaBreached);
        stats.put("unreadAdminTotal", unreadAdminTotal);
        stats.put("avgCsat", avgCsat);
        stats.put("ratedCount", rated.size());
        stats.put("avgFirstResponseMinutes", avgFirstResponseMin);
        stats.put("byCategory", byCategory);
        stats.put("complaintCount", complaintCount);
        stats.put("pendingRefunds", pendingRefunds);
        stats.put("approvedRefunds", approvedRefunds);
        stats.put("totalRefundedAmount", totalRefundedAmount);
        return stats;
    }

    // ===== MACROS (CANNED RESPONSES) =====
    @Transactional(readOnly = true)
    public List<SupportCannedResponse> listMacros() {
        return macroRepository.findAllByOrderByUsageCountDescIdAsc();
    }

    @Transactional(rollbackFor = Throwable.class)
    public SupportCannedResponse createMacro(Map<String, Object> payload) {
        String title = str(payload.get("title"));
        String content = str(payload.get("content"));
        if (title.isBlank() || content.isBlank()) {
            throw new IllegalArgumentException("Vui lòng nhập tiêu đề và nội dung mẫu phản hồi.");
        }
        String code = str(payload.get("code"));
        if (code.isBlank()) {
            code = "MACRO_" + System.currentTimeMillis();
        }
        return macroRepository.save(SupportCannedResponse.builder()
                .code(code.toUpperCase(Locale.ROOT))
                .title(title)
                .category(str(payload.get("category")).isBlank() ? "BOOKING" : str(payload.get("category")).toUpperCase(Locale.ROOT))
                .shortcut(str(payload.get("shortcut")))
                .content(content)
                .usageCount(0)
                .validFlag(1)
                .build());
    }

    @Transactional(rollbackFor = Throwable.class)
    public void deleteMacro(Long id) {
        SupportCannedResponse macro = macroRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mẫu phản hồi #" + id));
        macro.setValidFlag(2);
        macroRepository.save(macro);
    }

    // ===== VIEW MAPPER =====
    private Map<String, Object> toTicketView(SupportTicket t) {
        LocalDateTime now = LocalDateTime.now();
        boolean breached = isSlaBreached(t, now);
        long slaRemainingMinutes = (t.getSlaDueAt() != null && !"RESOLVED".equalsIgnoreCase(t.getStatus()) && !"CLOSED".equalsIgnoreCase(t.getStatus()))
                ? Duration.between(now, t.getSlaDueAt()).toMinutes()
                : 0L;

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", t.getId());
        m.put("ticketCode", t.getTicketCode());
        m.put("userId", t.getUserId());
        m.put("username", t.getUsername());
        m.put("userFullName", t.getUserFullName());
        m.put("userEmail", t.getUserEmail());
        m.put("userPhone", t.getUserPhone());
        m.put("userRole", t.getUserRole());
        m.put("subject", t.getSubject());
        m.put("category", t.getCategory());
        m.put("categoryLabel", intelligenceService.getCategoryLabel(t.getCategory()));
        m.put("priority", t.getPriority());
        m.put("priorityLabel", intelligenceService.getPriorityLabel(t.getPriority()));
        m.put("status", t.getStatus());
        m.put("bookingRef", t.getBookingRef());
        m.put("ticketType", t.getTicketType() != null ? t.getTicketType() : "GENERAL");
        m.put("ticketTypeLabel", intelligenceService.getTicketTypeLabel(t.getTicketType()));
        m.put("disputeReason", t.getDisputeReason());
        m.put("disputeReasonLabel", intelligenceService.getDisputeReasonLabel(t.getDisputeReason()));
        m.put("bookingId", t.getBookingId());
        m.put("propertyName", t.getPropertyName());
        m.put("roomInfo", t.getRoomInfo());
        m.put("paidAmount", t.getPaidAmount());
        m.put("paymentMethod", t.getPaymentMethod());
        m.put("refundRequested", Boolean.TRUE.equals(t.getRefundRequested()));
        m.put("refundAmountRequested", t.getRefundAmountRequested());
        m.put("refundAmountApproved", t.getRefundAmountApproved());
        m.put("refundStatus", t.getRefundStatus() != null ? t.getRefundStatus() : "NONE");
        m.put("refundStatusLabel", intelligenceService.getRefundStatusLabel(t.getRefundStatus()));
        m.put("refundDestination", t.getRefundDestination());
        m.put("refundTransactionRef", t.getRefundTransactionRef());
        m.put("resolutionSummary", t.getResolutionSummary());
        m.put("resolvedByAdmin", t.getResolvedByAdmin());
        m.put("refundProcessedAt", t.getRefundProcessedAt());
        m.put("assignedAdmin", t.getAssignedAdmin());
        m.put("sentiment", t.getSentiment());
        m.put("smartSummary", t.getSmartSummary());
        m.put("slaDueAt", t.getSlaDueAt());
        m.put("slaBreached", breached);
        m.put("slaRemainingMinutes", slaRemainingMinutes);
        m.put("firstResponseAt", t.getFirstResponseAt());
        m.put("resolvedAt", t.getResolvedAt());
        m.put("csatRating", t.getCsatRating());
        m.put("csatComment", t.getCsatComment());
        m.put("unreadByAdmin", t.getUnreadByAdmin());
        m.put("unreadByUser", t.getUnreadByUser());
        m.put("lastMessagePreview", t.getLastMessagePreview());
        m.put("lastMessageAt", t.getLastMessageAt());
        m.put("createdAt", t.getCreatedAt());
        m.put("updatedAt", t.getUpdatedAt());
        return m;
    }

    private boolean isSlaBreached(SupportTicket t, LocalDateTime now) {
        if (t.getSlaDueAt() == null) return false;
        if ("RESOLVED".equalsIgnoreCase(t.getStatus()) || "CLOSED".equalsIgnoreCase(t.getStatus())) {
            return false;
        }
        return now.isAfter(t.getSlaDueAt());
    }

    private String str(Object o) {
        return o != null ? String.valueOf(o).trim() : "";
    }

    private Long parseLong(Object o) {
        if (o == null) return null;
        if (o instanceof Number n) return n.longValue();
        try {
            String s = String.valueOf(o).trim();
            return s.isEmpty() ? null : Long.parseLong(s);
        } catch (Exception e) {
            return null;
        }
    }

    private BigDecimal parseDecimal(Object o) {
        if (o == null) return null;
        if (o instanceof BigDecimal bd) return bd;
        if (o instanceof Number n) return BigDecimal.valueOf(n.doubleValue());
        try {
            String s = String.valueOf(o).trim().replace(",", "");
            return s.isEmpty() ? null : new BigDecimal(s);
        } catch (Exception e) {
            return null;
        }
    }

    private String truncate(String s, int max) {
        if (s == null) return "";
        String clean = s.trim().replaceAll("\\s+", " ");
        return clean.length() <= max ? clean : clean.substring(0, max - 1) + "…";
    }
}
