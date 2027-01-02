package com.ecomer.usermanagement.service;

import com.ecomer.usermanagement.entity.PlatformAuditLog;
import com.ecomer.usermanagement.repository.PlatformAuditLogRepository;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Slf4j
@Service
@RequiredArgsConstructor
public class PlatformAuditLogService {

    private static final String REPORT_SUBFOLDER = "SYSTEM_AUDIT_LOG";
    private static final String UTF8_BOM = "\uFEFF";
    private static final DateTimeFormatter YEAR_FMT = DateTimeFormatter.ofPattern("yyyy");
    private static final DateTimeFormatter MONTH_FMT = DateTimeFormatter.ofPattern("MM");
    private static final DateTimeFormatter DAY_FMT = DateTimeFormatter.ofPattern("dd");
    private static final DateTimeFormatter DATE_FILE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter TIME_FILE_FMT = DateTimeFormatter.ofPattern("HHmmss");
    private static final DateTimeFormatter DISPLAY_DT_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");

    private final PlatformAuditLogRepository auditRepo;

    @Value("${app.audit.reports-dir:/Users/huannguyen/Documents/stay-manager-microservice/finder/reports}")
    private String reportsBaseDir;

    @PostConstruct
    public void seedInitialAuditIfEmpty() {
        try {
            if (auditRepo.count() > 0) return;
            auditRepo.saveAll(List.of(
                    PlatformAuditLog.builder()
                            .actorUsername("admin")
                            .actorRole("SUPER_ADMIN")
                            .actionType("RBAC_UPDATE")
                            .targetResource("api_endpoint_permissions")
                            .severity("INFO")
                            .ipAddress("127.0.0.1")
                            .details("Khởi tạo ma trận phân quyền RBAC đồng bộ thời gian thực trên API Gateway.")
                            .createdAt(LocalDateTime.now().minusHours(2))
                            .build(),
                    PlatformAuditLog.builder()
                            .actorUsername("system")
                            .actorRole("SYSTEM")
                            .actionType("SECURITY_ALERT")
                            .targetResource("platform_security")
                            .severity("INFO")
                            .ipAddress("127.0.0.1")
                            .details("Hệ thống ghi nhận Audit Log bảo mật PostgreSQL đã kích hoạt thành công.")
                            .createdAt(LocalDateTime.now().minusMinutes(30))
                            .build()
            ));
        } catch (Exception e) {
            log.warn("[PLATFORM-AUDIT] Initial seed skipped: {}", e.getMessage());
        }
    }

    public void record(String actorUsername, String actorRole, String actionType,
                       String targetResource, String severity, String ipAddress, String details) {
        try {
            auditRepo.save(PlatformAuditLog.builder()
                    .actorUsername(actorUsername != null && !actorUsername.isBlank() ? actorUsername : "anonymous")
                    .actorRole(actorRole != null && !actorRole.isBlank() ? actorRole : "USER")
                    .actionType(actionType != null ? actionType : "ACTION")
                    .targetResource(targetResource != null ? targetResource : "system")
                    .severity(severity != null ? severity : "INFO")
                    .ipAddress(ipAddress != null && !ipAddress.isBlank() ? ipAddress : "127.0.0.1")
                    .details(details != null ? details : "")
                    .build());
        } catch (Exception e) {
            log.debug("[PLATFORM-AUDIT] Failed to save audit log: {}", e.getMessage());
        }
    }

    public List<PlatformAuditLog> listRecent() {
        return auditRepo.findTop200ByOrderByCreatedAtDesc();
    }

    /**
     * Combined backend filtering by actionType, targetResource, status/severity, dateFrom..dateTo, and keyword.
     */
    public List<PlatformAuditLog> listFiltered(
            String actionType,
            String targetResource,
            String statusOrSeverity,
            String dateFrom,
            String dateTo,
            String keyword) {

        String normAction = normalizeFilter(actionType);
        String normResource = normalizeFilter(targetResource);
        String normStatus = normalizeFilter(statusOrSeverity);
        String normKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim().toLowerCase(Locale.ROOT) : null;

        LocalDateTime fromDt = parseStartDate(dateFrom);
        LocalDateTime toDt = parseEndDate(dateTo);

        List<PlatformAuditLog> base = auditRepo.findTop1000ByOrderByCreatedAtDesc();
        return base.stream()
                .filter(logItem -> normAction == null
                        || (logItem.getActionType() != null && logItem.getActionType().equalsIgnoreCase(normAction)))
                .filter(logItem -> normResource == null
                        || (logItem.getTargetResource() != null && logItem.getTargetResource().equalsIgnoreCase(normResource)))
                .filter(logItem -> matchesStatusOrSeverity(logItem.getSeverity(), normStatus))
                .filter(logItem -> {
                    if (fromDt == null && toDt == null) return true;
                    if (logItem.getCreatedAt() == null) return false;
                    if (fromDt != null && logItem.getCreatedAt().isBefore(fromDt)) return false;
                    if (toDt != null && logItem.getCreatedAt().isAfter(toDt)) return false;
                    return true;
                })
                .filter(logItem -> {
                    if (normKeyword == null) return true;
                    String haystack = String.join(" ",
                            safe(logItem.getActorUsername()),
                            safe(logItem.getActorRole()),
                            safe(logItem.getActionType()),
                            safe(logItem.getTargetResource()),
                            safe(logItem.getIpAddress()),
                            safe(logItem.getSeverity()),
                            safe(logItem.getDetails())
                    ).toLowerCase(Locale.ROOT);
                    return haystack.contains(normKeyword);
                })
                .limit(500)
                .collect(Collectors.toList());
    }

    /**
     * Scheduled daily audit log archive at 23:55 every day into:
     *   finder/reports/SYSTEM_AUDIT_LOG/<YYYY>/<MM>/<DD>/SYSTEM_AUDIT_LOG_<YYYY-MM-DD>_235500_AUTO_...csv
     */
    @Scheduled(cron = "0 55 23 * * *")
    public void scheduledDailyAuditArchive() {
        try {
            String today = LocalDate.now().format(DATE_FILE_FMT);
            Map<String, Object> archived = archiveAuditReport(
                    null, null, null, today, today, null, "AUTO", "system-scheduler"
            );
            log.info("[PLATFORM-AUDIT] Daily scheduled audit report archived: {}", archived.get("finderPath"));
        } catch (Exception e) {
            log.error("[PLATFORM-AUDIT] Daily scheduled audit report failed: {}", e.getMessage());
        }
    }

    /**
     * Archives filtered Audit Logs into finder/reports/SYSTEM_AUDIT_LOG/<YYYY>/<MM>/<DD>/<detailed-filename>.csv.
     */
    public Map<String, Object> archiveAuditReport(
            String actionType,
            String targetResource,
            String statusOrSeverity,
            String dateFrom,
            String dateTo,
            String keyword,
            String triggerMode,
            String actor) {
        return archiveAuditReport(actionType, targetResource, statusOrSeverity, dateFrom, dateTo, keyword, triggerMode, actor, "vi");
    }

    public Map<String, Object> archiveAuditReport(
            String actionType,
            String targetResource,
            String statusOrSeverity,
            String dateFrom,
            String dateTo,
            String keyword,
            String triggerMode,
            String actor,
            String language) {

        List<PlatformAuditLog> rows = listFiltered(actionType, targetResource, statusOrSeverity, dateFrom, dateTo, keyword);
        LocalDateTime now = LocalDateTime.now();

        long successCount = rows.stream().filter(r -> "SUCCESS".equals(mapSeverityToStatus(r.getSeverity()))).count();
        long warningCount = rows.stream().filter(r -> "WARNING".equals(mapSeverityToStatus(r.getSeverity()))).count();
        long blockedCount = rows.stream().filter(r -> "BLOCKED".equals(mapSeverityToStatus(r.getSeverity()))).count();
        long uniqueIps = rows.stream().map(PlatformAuditLog::getIpAddress).filter(Objects::nonNull).distinct().count();

        String normAction = normalizeFilter(actionType);
        String normResource = normalizeFilter(targetResource);
        String normStatus = normalizeFilter(statusOrSeverity);
        String mode = (triggerMode != null && !triggerMode.isBlank()) ? triggerMode.trim().toUpperCase(Locale.ROOT) : "MANUAL";

        String lang = (language != null && language.trim().toLowerCase(Locale.ROOT).startsWith("en"))
                ? "en"
                : (language != null && language.trim().toLowerCase(Locale.ROOT).startsWith("ja")) ? "ja" : "vi";
        boolean isEn = "en".equals(lang);
        boolean isJa = "ja".equals(lang);

        String fileName = String.format("audit_log_%s_%s.csv", now.format(DATE_FILE_FMT), now.format(TIME_FILE_FMT));

        String filterSummary = String.join(" | ",
                normAction != null ? normAction : (isEn ? "ALL_ACTIONS" : isJa ? "全操作" : "Tất cả hành động"),
                normStatus != null ? normStatus : (isEn ? "ALL_STATUS" : isJa ? "全ステータス" : "Tất cả trạng thái"),
                ((dateFrom != null && !dateFrom.isBlank()) || (dateTo != null && !dateTo.isBlank()))
                        ? (safe(dateFrom) + " -> " + safe(dateTo)) : (isEn ? "All time" : isJa ? "全期間" : "Toàn thời gian")
        );

        StringBuilder csv = new StringBuilder(UTF8_BOM);
        appendRow(csv, isEn ? "SYSTEM AUDIT LOG REPORT" : isJa ? "システム監査ログレポート" : "BÁO CÁO NHẬT KÝ KIỂM TOÁN HỆ THỐNG");
        if (isEn) {
            appendRow(csv, "Exported At", now.format(DISPLAY_DT_FMT), "Exported By", safe(actor != null ? actor : "admin"), "Filters", filterSummary);
            appendRow(csv, "Total Records", String.valueOf(rows.size()), "Success / Warning / Blocked", successCount + " / " + warningCount + " / " + blockedCount, "Unique IPs", String.valueOf(uniqueIps));
        } else if (isJa) {
            appendRow(csv, "出力日時", now.format(DISPLAY_DT_FMT), "出力者", safe(actor != null ? actor : "admin"), "フィルター", filterSummary);
            appendRow(csv, "総件数", String.valueOf(rows.size()), "成功 / 警告 / ブロック", successCount + " / " + warningCount + " / " + blockedCount, "ユニークIP数", String.valueOf(uniqueIps));
        } else {
            appendRow(csv, "Thời điểm xuất", now.format(DISPLAY_DT_FMT), "Người xuất", safe(actor != null ? actor : "admin"), "Bộ lọc", filterSummary);
            appendRow(csv, "Tổng bản ghi", String.valueOf(rows.size()), "Thành công / Cảnh báo / Bị chặn", successCount + " / " + warningCount + " / " + blockedCount, "IP độc lập", String.valueOf(uniqueIps));
        }
        csv.append("\r\n");

        if (isEn) {
            appendRow(csv, "No.", "Audit ID", "Timestamp", "Actor", "Role", "Action", "Resource", "IP Address", "Status", "Details");
        } else if (isJa) {
            appendRow(csv, "No.", "監査ID", "日時", "実行者", "権限", "操作", "リソース", "IPアドレス", "ステータス", "詳細");
        } else {
            appendRow(csv, "STT", "Mã Audit", "Thời Gian", "Người Thực Hiện", "Vai Trò", "Hành Động", "Tài Nguyên", "IP", "Trạng Thái", "Chi Tiết");
        }

        if (rows.isEmpty()) {
            appendRow(csv, "-", isEn
                    ? "No audit log records matched the selected filters."
                    : isJa
                        ? "条件に一致する監査ログはありませんでした。"
                        : "Không có bản ghi Nhật ký Kiểm toán nào khớp bộ lọc.");
        } else {
            int idx = 1;
            for (PlatformAuditLog r : rows) {
                appendRow(csv,
                        String.valueOf(idx++),
                        r.getId() != null ? ("AUD-" + r.getId()) : "",
                        r.getCreatedAt() != null ? r.getCreatedAt().format(DISPLAY_DT_FMT) : "",
                        safe(r.getActorUsername()),
                        safe(r.getActorRole()),
                        safe(r.getActionType()),
                        safe(r.getTargetResource()),
                        safe(r.getIpAddress()),
                        mapSeverityToStatus(r.getSeverity()),
                        safe(r.getDetails())
                );
            }
        }

        try {
            Path base = getReportsBasePath();
            Path targetDir = base
                    .resolve(REPORT_SUBFOLDER)
                    .resolve(now.format(YEAR_FMT))
                    .resolve(now.format(MONTH_FMT))
                    .resolve(now.format(DAY_FMT));
            Files.createDirectories(targetDir);
            Path filePath = targetDir.resolve(fileName);
            Files.writeString(filePath, csv.toString(), StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);

            String relPath = base.relativize(filePath).toString().replace('\\', '/');
            long size = Files.size(filePath);
            log.info("[PLATFORM-AUDIT] Archived audit report: {}", filePath);

            Map<String, Object> out = new LinkedHashMap<>();
            out.put("relativePath", relPath);
            out.put("finderPath", "reports/" + relPath);
            out.put("folderPath", REPORT_SUBFOLDER + "/" + now.format(YEAR_FMT) + "/" + now.format(MONTH_FMT) + "/" + now.format(DAY_FMT));
            out.put("fileName", fileName);
            out.put("recordCount", rows.size());
            out.put("sizeBytes", size);
            out.put("modifiedAt", now.toString());
            out.put("message", "Đã lưu báo cáo Nhật ký Kiểm toán (" + rows.size() + " bản ghi) vào finder/reports/" + relPath);
            return out;
        } catch (IOException e) {
            throw new IllegalStateException("Không thể ghi file báo cáo Audit Log: " + e.getMessage(), e);
        }
    }

    public List<Map<String, Object>> listArchivedReports() {
        Path base = getReportsBasePath();
        Path auditDir = base.resolve(REPORT_SUBFOLDER);
        if (!Files.exists(auditDir)) {
            return Collections.emptyList();
        }
        List<Map<String, Object>> results = new ArrayList<>();
        try (Stream<Path> walk = Files.walk(auditDir, 4)) {
            walk.filter(Files::isRegularFile)
                    .filter(p -> p.getFileName().toString().toLowerCase(Locale.ROOT).endsWith(".csv"))
                    .forEach(p -> {
                        try {
                            Path rel = base.relativize(p);
                            String relPath = rel.toString().replace('\\', '/');
                            String[] parts = relPath.split("/");
                            String year = parts.length >= 2 ? parts[1] : "";
                            String month = parts.length >= 3 ? parts[2] : "";
                            String day = parts.length >= 4 ? parts[3] : "";
                            long size = Files.size(p);
                            Instant modified = Files.getLastModifiedTime(p).toInstant();

                            Map<String, Object> item = new LinkedHashMap<>();
                            item.put("relativePath", relPath);
                            item.put("finderPath", "reports/" + relPath);
                            item.put("jobType", REPORT_SUBFOLDER);
                            item.put("year", year);
                            item.put("month", month);
                            item.put("day", day);
                            item.put("folderPath", parts.length >= 4 ? (REPORT_SUBFOLDER + "/" + year + "/" + month + "/" + day) : REPORT_SUBFOLDER);
                            item.put("fileName", p.getFileName().toString());
                            item.put("sizeBytes", size);
                            item.put("modifiedAt", LocalDateTime.ofInstant(modified, ZoneId.systemDefault()).toString());
                            item.put("_sortEpoch", modified.toEpochMilli());
                            results.add(item);
                        } catch (IOException ignored) {
                        }
                    });
        } catch (IOException e) {
            log.warn("[PLATFORM-AUDIT] Could not list audit reports: {}", e.getMessage());
        }
        results.sort((a, b) -> Long.compare((Long) b.get("_sortEpoch"), (Long) a.get("_sortEpoch")));
        for (Map<String, Object> r : results) {
            r.remove("_sortEpoch");
        }
        return results;
    }

    public Path resolveReportFileSafely(String relativePath) {
        if (relativePath == null || relativePath.isBlank()) {
            throw new IllegalArgumentException("Thiếu đường dẫn file report Audit Log.");
        }
        String cleaned = relativePath.trim().replace('\\', '/');
        if (cleaned.startsWith("reports/")) {
            cleaned = cleaned.substring("reports/".length());
        }
        if (cleaned.startsWith("/") || cleaned.contains("..")) {
            throw new IllegalArgumentException("Đường dẫn file report không hợp lệ.");
        }
        Path auditRoot = getReportsBasePath().resolve(REPORT_SUBFOLDER).normalize();
        Path target = getReportsBasePath().resolve(cleaned).normalize();
        if (!target.startsWith(auditRoot) || !Files.exists(target) || !Files.isRegularFile(target)) {
            throw new IllegalArgumentException("Không tìm thấy file report Audit Log: " + relativePath);
        }
        return target;
    }

    private Path getReportsBasePath() {
        return Paths.get(reportsBaseDir).toAbsolutePath().normalize();
    }

    private boolean matchesStatusOrSeverity(String rawSeverity, String normStatus) {
        if (normStatus == null) return true;
        String sev = rawSeverity != null ? rawSeverity.trim().toUpperCase(Locale.ROOT) : "INFO";
        String mappedStatus = mapSeverityToStatus(sev);
        if (sev.equalsIgnoreCase(normStatus) || mappedStatus.equalsIgnoreCase(normStatus)) {
            return true;
        }
        if ("BLOCKED".equalsIgnoreCase(normStatus) || "FAILED".equalsIgnoreCase(normStatus)) {
            return "CRITICAL".equals(sev) || "BLOCKED".equals(sev) || "FAILED".equals(sev);
        }
        return false;
    }

    private String mapSeverityToStatus(String severity) {
        if (severity == null) return "SUCCESS";
        String s = severity.trim().toUpperCase(Locale.ROOT);
        if ("CRITICAL".equals(s) || "BLOCKED".equals(s) || "FAILED".equals(s)) return "BLOCKED";
        if ("WARNING".equals(s)) return "WARNING";
        return "SUCCESS";
    }

    private String normalizeFilter(String value) {
        if (value == null || value.isBlank() || "ALL".equalsIgnoreCase(value.trim())) {
            return null;
        }
        return value.trim();
    }

    private LocalDateTime parseStartDate(String dateStr) {
        if (dateStr == null || dateStr.isBlank()) return null;
        try {
            return LocalDate.parse(dateStr.trim().substring(0, Math.min(10, dateStr.trim().length()))).atStartOfDay();
        } catch (Exception e) {
            return null;
        }
    }

    private LocalDateTime parseEndDate(String dateStr) {
        if (dateStr == null || dateStr.isBlank()) return null;
        try {
            return LocalDate.parse(dateStr.trim().substring(0, Math.min(10, dateStr.trim().length()))).atTime(23, 59, 59, 999_000_000);
        } catch (Exception e) {
            return null;
        }
    }

    private void appendRow(StringBuilder sb, String... cells) {
        for (int i = 0; i < cells.length; i++) {
            if (i > 0) sb.append(',');
            sb.append(escapeCsv(cells[i]));
        }
        sb.append("\r\n");
    }

    private String escapeCsv(String val) {
        String s = val == null ? "" : val;
        if (s.contains(",") || s.contains("\"") || s.contains("\n") || s.contains("\r")) {
            return "\"" + s.replace("\"", "\"\"") + "\"";
        }
        return s;
    }

    private String sanitizeFilenamePart(String input) {
        if (input == null || input.isBlank()) return "ALL";
        return input.replaceAll("[^a-zA-Z0-9_-]", "_");
    }

    private String safe(String val) {
        return val == null ? "" : val;
    }
}
