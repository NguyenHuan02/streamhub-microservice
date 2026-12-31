package com.ecomer.notification.messaging;

import com.ecomer.notification.config.RabbitMQConfig;
import com.ecomer.notification.service.NotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
@RequiredArgsConstructor
@Slf4j
public class NotificationEventListener {

    private final NotificationService notificationService;

    /**
     * Listens to incoming notification events from RabbitMQ queue.
     */
    @RabbitListener(queues = RabbitMQConfig.NOTIFICATION_QUEUE)
    public void handleNotificationEvent(@Payload Map<String, Object> event) {
        log.info("Received notification event: {}", event);
        try {
            String eventType = (String) event.get("eventType");
            if (eventType == null) {
                eventType = (String) event.get("type");
            }

            if (eventType == null) {
                log.warn("Event type not found in payload: {}", event);
                return;
            }

            switch (eventType.toUpperCase()) {
                case "USER_FOLLOWED":
                    handleUserFollowed(event);
                    break;
                case "VIDEO_UPLOADED":
                    handleVideoUploaded(event);
                    break;
                case "VIDEO_COMMENTED":
                    handleVideoCommented(event);
                    break;
                case "COMMENT_REPLIED":
                    handleCommentReplied(event);
                    break;
                case "VIDEO_LIKED":
                    handleVideoLiked(event);
                    break;
                case "AGENT_UPGRADE_APPROVED":
                case "HOST_REQUEST_APPROVED":
                    handleAgentUpgradeApproved(event);
                    break;
                case "AGENT_UPGRADE_REJECTED":
                case "HOST_REQUEST_REJECTED":
                    handleAgentUpgradeRejected(event);
                    break;
                case "HOST_REQUEST_CREATED":
                    handleHostRequestCreated(event);
                    break;
                case "USER_UPDATED":
                    handleUserUpdated(event);
                    break;
                default:
                    log.warn("Unsupported event type: {}", eventType);
                    break;
            }
        } catch (Exception e) {
            log.error("Error processing notification event", e);
        }
    }

    /**
     * Handles event when a user follows another channel.
     */
    private void handleUserFollowed(Map<String, Object> event) {
        String follower = (String) event.get("followerUsername");
        String target = (String) event.get("targetUsername");

        if (isSameUserOrAlias(follower, target)) {
            log.info("Skipping self-notification for follow event: {} -> {}", follower, target);
            return;
        }

        notificationService.createNotification(
                target,
                follower,
                "NEW_FOLLOW",
                follower + " has started following you",
                follower + " has followed your personal channel.",
                "/channel/" + follower,
                "fas fa-user-plus text-info",
                "bg-info bg-opacity-20"
        );
    }

    /**
     * Handles event when a new video is uploaded.
     */
    private void handleVideoUploaded(Map<String, Object> event) {
        String uploader = (String) event.get("uploaderUsername");
        String uploaderName = (String) event.get("uploaderFullName");
        String videoTitle = (String) event.get("title");
        Object videoId = event.get("videoId");

        notificationService.createNotification(
                "ALL",
                uploader,
                "NEW_VIDEO",
                (uploaderName != null ? uploaderName : uploader) + " published a new video",
                "Video: \"" + videoTitle + "\" was uploaded publicly.",
                "/watch/" + videoId,
                "fas fa-video text-danger",
                "bg-danger bg-opacity-20"
        );
    }

    /**
     * Handles event when a new comment is posted on a video.
     */
    private void handleVideoCommented(Map<String, Object> event) {
        String commenter = (String) event.get("commenterUsername");
        String uploader = (String) event.get("uploaderUsername");
        String videoTitle = (String) event.get("videoTitle");
        String content = (String) event.get("content");
        Object videoId = event.get("videoId");

        if (uploader == null || uploader.trim().isEmpty()) uploader = "agent";
        if (commenter == null || commenter.trim().isEmpty()) commenter = "Guest User";

        if (isSameUserOrAlias(commenter, uploader)) {
            log.info("Skipping self-notification for comment: {} on video of {}", commenter, uploader);
            return;
        }

        notificationService.createNotification(
                uploader,
                commenter,
                "NEW_COMMENT",
                commenter + " commented on your video",
                "Content: \"" + (content != null ? content : "") + "\" on video \"" + (videoTitle != null ? videoTitle : "Video") + "\"",
                "/watch/" + (videoId != null ? videoId : "1"),
                "far fa-comment-dots text-primary",
                "bg-primary bg-opacity-20"
        );
    }

    /**
     * Handles event when a comment is replied to.
     */
    private void handleCommentReplied(Map<String, Object> event) {
        String replyer = (String) event.get("replyerUsername");
        String parentUser = (String) event.get("parentCommenterUsername");
        String content = (String) event.get("content");
        Object videoId = event.get("videoId");

        if (parentUser == null || parentUser.trim().isEmpty()) parentUser = "agent";
        if (replyer == null || replyer.trim().isEmpty()) replyer = "Guest User";

        if (isSameUserOrAlias(replyer, parentUser)) {
            log.info("Skipping self-notification for reply: {} responding to {}", replyer, parentUser);
            return;
        }

        notificationService.createNotification(
                parentUser,
                replyer,
                "REPLY_COMMENT",
                replyer + " replied to your comment",
                "Reply content: \"" + (content != null ? content : "") + "\"",
                "/watch/" + (videoId != null ? videoId : "1"),
                "fas fa-reply text-success",
                "bg-success bg-opacity-20"
        );
    }

    /**
     * Handles event when a video is liked.
     */
    private void handleVideoLiked(Map<String, Object> event) {
        String liker = (String) event.get("likerUsername");
        String uploader = (String) event.get("uploaderUsername");
        String videoTitle = (String) event.get("videoTitle");
        Object videoId = event.get("videoId");

        if (uploader == null || uploader.trim().isEmpty()) uploader = "agent";
        if (liker == null || liker.trim().isEmpty()) liker = "Guest User";

        if (isSameUserOrAlias(liker, uploader)) {
            log.info("Skipping self-notification for like: {} interacting with {}", liker, uploader);
            return;
        }

        notificationService.createNotification(
                uploader,
                liker,
                "NEW_LIKE",
                liker + " liked your video",
                "Loved video: \"" + (videoTitle != null ? videoTitle : "Video") + "\"",
                "/watch/" + (videoId != null ? videoId : "1"),
                "fas fa-heart text-danger",
                "bg-danger bg-opacity-20"
        );
    }

    /**
     * Handles event when a creator upgrade request is approved by the admin.
     */
    private void handleAgentUpgradeApproved(Map<String, Object> event) {
        String recipient = (String) event.get("recipientUsername");
        String note = (String) event.get("adminNote");
        if (recipient != null && !recipient.trim().isEmpty()) {
            notificationService.createNotification(
                    recipient,
                    "System Admin",
                    "AGENT_UPGRADE",
                    "🎉 Yêu cầu nâng cấp Agent Creator đã được Phê Duyệt!",
                    "Chúc mừng! Admin đã chấp nhận yêu cầu nâng cấp quyền AGENT Creator cho tài khoản của bạn. Ghi chú: " + (note != null ? note : "Đã duyệt.") + " Vui lòng đăng nhập lại để sử dụng với tài khoản agent.",
                    null,
                    "fas fa-rocket text-success",
                    "bg-success bg-opacity-20"
            );
        }
    }

    /**
     * Handles event when a creator upgrade request is rejected.
     */
    private void handleAgentUpgradeRejected(Map<String, Object> event) {
        String recipient = (String) event.get("recipientUsername");
        String note = (String) event.get("adminNote");
        if (recipient != null && !recipient.trim().isEmpty()) {
            notificationService.createNotification(
                    recipient,
                    "System Admin",
                    "AGENT_UPGRADE",
                    "⚠️ Phiếu đăng ký nâng cấp Agent Creator bị từ chối",
                    "Rất tiếc! Admin chưa thể phê duyệt phiếu nâng cấp. Lý do: " + (note != null ? note : "Chưa đủ điều kiện."),
                    null,
                    "fas fa-times-circle text-danger",
                    "bg-danger bg-opacity-20"
            );
        }
    }

    /**
     * Handles event when a new host onboarding request is created.
     */
     private void handleHostRequestCreated(Map<String, Object> event) {
        String ownerName = (String) event.get("ownerName");
        String propertyName = (String) event.get("propertyName");
        String city = (String) event.get("city");
        String username = (String) event.get("username");

        String displayProp = propertyName != null ? propertyName : "Cơ sở lưu trú mới";
        String displayOwner = ownerName != null ? ownerName : (username != null ? username : "Đối tác mới");
        String displayCity = city != null ? " (" + city + ")" : "";

        notificationService.createNotification(
                "admin",
                displayOwner,
                "HOST_REQUEST",
                "🏨 Đơn Đăng Ký Cơ Sở Mới",
                "\"" + displayProp + "\"" + displayCity + " — Chủ: " + displayOwner + " — đang chờ duyệt lên sàn.",
                "/super-admin?tab=REQUESTS",
                "fas fa-hotel text-amber-500",
                "bg-amber-500 bg-opacity-20"
        );
        log.info("Dispatched notification to admin for new host onboarding: {}", displayProp);
    }

    /**
     * Handles event when user profile is updated (account locked or role downgraded).
     */
    private void handleUserUpdated(Map<String, Object> event) {
        String recipient = (String) event.get("username");
        String role = (String) event.get("role");
        Object isActiveObj = event.get("isActive");
        Boolean isActive = null;

        if (isActiveObj instanceof Boolean) {
            isActive = (Boolean) isActiveObj;
        } else if (isActiveObj instanceof String) {
            isActive = Boolean.parseBoolean((String) isActiveObj);
        }

        if (recipient == null) return;

        // Case 1: Account is locked by admin
        if (Boolean.FALSE.equals(isActive)) {
            notificationService.createNotification(
                    recipient,
                    "System Admin",
                    "ACCOUNT_LOCKED",
                    "🚫 Tài khoản của bạn đã bị khóa bởi Ban Quản Trị",
                    "Tài khoản của bạn đã bị vô hiệu hóa vì vi phạm chính sách hệ thống. Vui lòng liên hệ admin2002@gmail.com để được giải đáp và xử lý.",
                    null,
                    "fas fa-user-slash text-danger",
                    "bg-danger bg-opacity-20"
            );
        } 

    }

    /**
     * Checks if the actor and the notification recipient are the same user or aliases.
     */
    private boolean isSameUserOrAlias(String userA, String userB) {
        if (userA == null || userB == null) return false;
        String a = userA.trim().toLowerCase();
        String b = userB.trim().toLowerCase();
        if (a.equals(b)) return true;

        boolean aIsAgent = a.equals("agent") || a.equals("nguyen_agent") || a.equals("admin");
        boolean bIsAgent = b.equals("agent") || b.equals("nguyen_agent") || b.equals("admin");
        return aIsAgent && bIsAgent;
    }
}
