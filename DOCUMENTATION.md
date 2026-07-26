# StreamHub Microservices - Backend Documentation

This document provides a comprehensive overview of the architecture, controllers, services, and methods implemented in the StreamHub Spring Boot microservices backend.

---

## 1. System Architecture Overview

The backend uses a distributed microservice architecture managed by a Spring Cloud API Gateway:
* **API Gateway (`8080`)**: Configures routing rules, gateway filters, and acts as the entry point for all frontend requests.
* **User Management Service (`8081`)**: Manages user accounts, authorization roles (`USER`, `AGENT`, `ADMIN`), follow actions, and creator credentials.
* **Product/Video Management Service (`8082`)**: Stores metadata, links, files for videos, thumbnails, and comments database.
* **Notification Service (`8083`)**: Listens to RabbitMQ event exchanges and exposes Server-Sent Events (SSE) streaming connections.

---

## 2. API Services & Controller Methods

### 2.1 API Gateway (`api-gateway`)
* **`GatewayRouting`**: Filters inbound HTTP requests, verifies security headers, and routes traffic base path prefixes to `/api/v1/auth`, `/api/v1/users`, `/api/v1/videos`, and `/api/v1/notifications` to their respective microservices.

### 2.2 User Management Service (`user-management-service`)

#### `AuthenticationController`
* **`register(UserRegistrationDTO)`**: Inserts a new user record. Hashes user password with BCrypt.
* **`login(AuthRequest)`**: Validates username and password. Returns access and refresh JWT tokens.
* **`refreshToken(RefreshRequest)`**: Verifies and decodes the JWT refresh token, returning a new short-lived access token.
* **`validateToken(TokenDTO)`**: Internal endpoint queried by the Gateway to authenticate incoming request tokens.

#### `UserController`
* **`getUserProfile(username)`**: Fetches personal data profile of the logged-in user.
* **`updateUserProfile(UserUpdateDTO)`**: Modifies user metadata (First Name, Last Name, email).

#### `FollowController`
* **`followUser(follower, followed)`**: Subscribes a user to another creator's channel. Inserts follow mappings in the relational database.
* **`unfollowUser(follower, followed)`**: Removes subscription follow relationship records.
* **`getFollowingList(username)`**: Lists all creators followed by a specific user profile.

#### `AgentUpgradeRequestController`
* **`submitUpgradeRequest(UpgradeRequestDTO)`**: Allows standard users to request elevation to the `AGENT` creator role.
* **`approveUpgradeRequest(requestId)`**: Admin updates requests to status `APPROVED` and changes target user role to `AGENT`.
* **`rejectUpgradeRequest(requestId)`**: Sets request status to `REJECTED`.

---

### 2.3 Product/Video Service (`product-management-service`)

#### `VideoController`
* **`getVideos()`**: Fetches all video records.
* **`getVideoById(id)`**: Fetches a single video metadata record.
* **`uploadVideo(MultipartFile videoFile, MultipartFile thumbnailFile, ...)`**: Saves files locally to file storage directories and creates a new video record entry.
* **`deleteVideo(id)`**: Checks authorization permissions and removes video records and corresponding physical storage files.
* **`likeVideo(videoId, username)`**: Adds a user like relation. Dispatches a message event to RabbitMQ broker containing uploader notification information.
* **`incrementViews(videoId)`**: Increments view counts of a video record.

#### `CommentController`
* **`getCommentsByVideoId(videoId)`**: Fetches hierarchical/flat comments list.
* **`addComment(CommentDTO)`**: Posts a root comment. Dispatches comment notification events to RabbitMQ if comments are posted on others' videos.
* **`replyToComment(commentId, ReplyDTO)`**: Inserts a response nested comment. Dispatches notification event to uploader and parent commenter.
* **`deleteComment(commentId)`**: Flags comment text as `[Bình luận này đã bị xóa]` or physically removes replies.

---

### 2.4 Notification Service (`notification-service`)

#### `NotificationEventListener` (RabbitMQ Listener)
* **`handleNotificationEvent(Message)`**: Listens to messages from the RabbitMQ message queue. Maps payloads to `Notification` entities and saves them to the notifications database. Automatically calls SSE emitters to push real-time alerts.

#### `SseNotificationService`
* **`createSseEmitter(username)`**: Allocates and stores an active `SseEmitter` connection mapping for active users.
* **`sendRealTimeNotification(username, Notification)`**: Pushes serialized DTO payload directly down the corresponding `SseEmitter` socket.
* **`removeEmitter(username)`**: Closes and garbage-collects inactive emitters.

#### `NotificationController`
* **`getNotificationsByUsername(username)`**: Fetches past notifications history records.
* **`markAsRead(notificationId)`**: Marks a single notification row as read.
* **`markAllAsRead(username)`**: Clears unread counts by updating all user records to read.
