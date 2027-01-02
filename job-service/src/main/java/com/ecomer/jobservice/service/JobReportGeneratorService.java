package com.ecomer.jobservice.service;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.enums.JobType;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Stream;

/**
 * Auto-generates clean, concise, Excel-ready (UTF-8 BOM CSV) reports for scheduled finance batch jobs.
 * Directory layout inside System Finder:
 *   finder/reports/<JOB_TYPE>/<YYYY>/<MM>/<DD>/<short-filename>.csv
 */
@Slf4j
@Service
public class JobReportGeneratorService {

    private static final DateTimeFormatter YEAR_FMT = DateTimeFormatter.ofPattern("yyyy");
    private static final DateTimeFormatter MONTH_FMT = DateTimeFormatter.ofPattern("MM");
    private static final DateTimeFormatter DAY_FMT = DateTimeFormatter.ofPattern("dd");
    private static final DateTimeFormatter DATE_FILE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter TIME_FILE_FMT = DateTimeFormatter.ofPattern("HHmmss");
    private static final DateTimeFormatter DISPLAY_DT_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    private static final String UTF8_BOM = "\uFEFF";

    @Value("${app.job.reports-dir:/Users/huannguyen/Documents/stay-manager-microservice/finder/reports}")
    private String reportsBaseDir;

    public Path getReportsBasePath() {
        return Paths.get(reportsBaseDir).toAbsolutePath().normalize();
    }

    /**
     * Generates report for HOST_DAILY_CHECKIN_PAYOUT:
     *   finder/reports/HOST_DAILY_CHECKIN_PAYOUT/<YYYY>/<MM>/<DD>/payout_<YYYY-MM-DD>_<HHmmss>.csv
     */
    @SuppressWarnings("unchecked")
    public String generateHostDailyCheckInPayoutReport(JobContext context, Map<String, Object> body, boolean manual) {
        if (body == null || Boolean.TRUE.equals(body.get("skipped"))) {
            return null;
        }

        LocalDateTime now = LocalDateTime.now();
        int scanned = readInt(body, "scannedCount", 0);
        int affected = readInt(body, "affectedCount", 0);
        BigDecimal totalDisbursed = readDecimal(body, "totalDisbursed");
        BigDecimal totalPlatformShare = readDecimal(body, "totalPlatformNoShowShare");
        String noShowPct = readStr(body, "noShowCancelHostPayoutPercent", "40");
        List<Map<String, Object>> details = body.get("details") instanceof List<?> list
                ? (List<Map<String, Object>>) list
                : Collections.emptyList();

        if (!manual && affected == 0 && hasReportForDate(JobType.HOST_DAILY_CHECKIN_PAYOUT, now.toLocalDate())) {
            return null;
        }

        String lang = normalizeLang(context != null ? context.getLanguage() : "vi");
        boolean isEn = "en".equals(lang);
        boolean isJa = "ja".equals(lang);
        String fileName = String.format("payout_%s_%s.csv", now.format(DATE_FILE_FMT), now.format(TIME_FILE_FMT));

        StringBuilder csv = new StringBuilder(UTF8_BOM);
        appendRow(csv, isEn ? "HOST DAILY WALLET PAYOUT REPORT" : isJa ? "ホスト日次ウォレット支払レポート" : "BÁO CÁO CHI TRẢ TIỀN PHÒNG VÀO VÍ HOST");
        if (isEn) {
            appendRow(csv, "Executed At", now.format(DISPLAY_DT_FMT), "Job Code", safe(context.getJobCode()), "Mode", manual ? "Manual" : "Auto (18:00)");
            appendRow(csv, "Scanned / Paid", scanned + " / " + affected, "Total Host Payout (VND)", formatVndPlain(totalDisbursed), "Platform No-Show Share (VND)", formatVndPlain(totalPlatformShare));
        } else if (isJa) {
            appendRow(csv, "実行日時", now.format(DISPLAY_DT_FMT), "ジョブコード", safe(context.getJobCode()), "実行方式", manual ? "手動" : "自動 (18:00)");
            appendRow(csv, "対象 / 支払済", scanned + " / " + affected, "ホスト支払総額 (VND)", formatVndPlain(totalDisbursed), "プラットフォーム控除額 (VND)", formatVndPlain(totalPlatformShare));
        } else {
            appendRow(csv, "Thời điểm chạy", now.format(DISPLAY_DT_FMT), "Mã Job", safe(context.getJobCode()), "Hình thức", manual ? "Thủ công" : "Tự động (18:00)");
            appendRow(csv, "Đơn quét / Xử lý", scanned + " / " + affected, "Tổng trả Ví Host (VND)", formatVndPlain(totalDisbursed), "Tổng Sàn giữ No-Show (VND)", formatVndPlain(totalPlatformShare));
        }
        csv.append("\r\n");

        if (isEn) {
            appendRow(csv, "No.", "Booking Code", "Guest Name", "Property", "Room", "Check-in Date", "Host ID", "Host Wallet", "Payout Type", "Collected (VND)", "VAT (VND)", "Commission (VND)", "Host Payout (VND)", "Platform Share (VND)", "Settlement Code");
        } else if (isJa) {
            appendRow(csv, "No.", "予約番号", "宿泊者名", "施設名", "部屋番号", "チェックイン日", "ホストID", "ホストウォレット", "支払区分", "回収額 (VND)", "VAT (VND)", "手数料 (VND)", "ホスト支払額 (VND)", "プラットフォーム配分 (VND)", "精算コード");
        } else {
            appendRow(csv, "STT", "Mã Đơn", "Khách Đặt", "Cơ Sở", "Phòng", "Ngày Check-in", "Host ID", "Mã Ví Host", "Loại Chi Trả", "Tiền Thu (VND)", "VAT (VND)", "Hoa Hồng (VND)", "Trả Ví Host (VND)", "Sàn Giữ (VND)", "Mã Phiếu");
        }

        if (details.isEmpty()) {
            appendRow(csv, "-", isEn
                    ? "No eligible bookings for payout in this run."
                    : isJa
                        ? "今回の実行で支払対象の予約はありませんでした。"
                        : "Không có đơn đặt phòng phát sinh chi trả trong lần chạy này.");
        } else {
            int idx = 1;
            for (Map<String, Object> row : details) {
                String bkCode = formatBookingCode(row.get("bookingId"));
                String payoutType = readStr(row, "payoutType", "");
                String ratio = readStr(row, "payoutRatioPercent", "");
                String payoutLabel = "PAID_CHECKIN".equalsIgnoreCase(payoutType)
                        ? "Check-in (100%)"
                        : ("No-Show/Hủy (" + (ratio.isBlank() ? noShowPct : ratio) + "%)");

                appendRow(csv,
                        String.valueOf(idx++),
                        bkCode,
                        readStr(row, "customerName", "-"),
                        readStr(row, "propertyName", "-"),
                        readStr(row, "roomNumber", "-"),
                        readStr(row, "checkInDate", "-"),
                        readStr(row, "hostId", ""),
                        readStr(row, "walletCode", ""),
                        payoutLabel,
                        formatVndPlain(readDecimal(row, "collectedOnline")),
                        formatVndPlain(readDecimal(row, "vatDeducted")),
                        formatVndPlain(readDecimal(row, "commissionDeducted")),
                        formatVndPlain(readDecimal(row, "hostPayoutAmount")),
                        formatVndPlain(readDecimal(row, "platformNoShowShare")),
                        readStr(row, "settlementCode", "-")
                );
            }
        }

        return writeReportFile(JobType.HOST_DAILY_CHECKIN_PAYOUT, now, fileName, csv.toString());
    }

    /**
     * Generates report for FINANCE_MONTHLY_DEBT_COLLECTION:
     *   finder/reports/FINANCE_MONTHLY_DEBT_COLLECTION/<YYYY>/<MM>/<DD>/debt_collection_<YYYY-MM-DD>_<HHmmss>.csv
     */
    @SuppressWarnings("unchecked")
    public String generateMonthlyDebtCollectionReport(JobContext context, Map<String, Object> body, boolean manual) {
        if (body == null) {
            return null;
        }

        LocalDateTime now = LocalDateTime.now();
        int autoCollected = readInt(body, "autoCollectedCount", 0);
        int warned = readInt(body, "warnedCount", 0);
        int locked = readInt(body, "lockedCount", 0);
        int affected = autoCollected + warned + locked;
        BigDecimal collectedAmount = readDecimal(body, "autoCollectedAmount");
        List<Map<String, Object>> details = body.get("details") instanceof List<?> list
                ? (List<Map<String, Object>>) list
                : Collections.emptyList();

        if (!manual && affected == 0 && hasReportForDate(JobType.FINANCE_MONTHLY_DEBT_COLLECTION, now.toLocalDate())) {
            return null;
        }

        String lang = normalizeLang(context != null ? context.getLanguage() : "vi");
        boolean isEn = "en".equals(lang);
        boolean isJa = "ja".equals(lang);
        String fileName = String.format("debt_collection_%s_%s.csv", now.format(DATE_FILE_FMT), now.format(TIME_FILE_FMT));

        StringBuilder csv = new StringBuilder(UTF8_BOM);
        appendRow(csv, isEn ? "MONTHLY PLATFORM DEBT COLLECTION REPORT" : isJa ? "月次プラットフォーム未収金回収レポート" : "BÁO CÁO THU CÔNG NỢ PHÍ SÀN CUỐI THÁNG");
        if (isEn) {
            appendRow(csv, "Executed At", now.format(DISPLAY_DT_FMT), "Job Code", safe(context.getJobCode()), "Mode", manual ? "Manual" : "Auto");
            appendRow(csv, "Auto Debited", autoCollected + " Hosts (" + formatVndPlain(collectedAmount) + " VND)", "2-Day Warning", warned + " Hosts", "Locked Overdue", locked + " Hosts");
        } else if (isJa) {
            appendRow(csv, "実行日時", now.format(DISPLAY_DT_FMT), "ジョブコード", safe(context.getJobCode()), "実行方式", manual ? "手動" : "自動");
            appendRow(csv, "自動引落", autoCollected + "件 (" + formatVndPlain(collectedAmount) + " VND)", "2日猶予警告", warned + "件", "期限超過ロック", locked + "件");
        } else {
            appendRow(csv, "Thời điểm chạy", now.format(DISPLAY_DT_FMT), "Mã Job", safe(context.getJobCode()), "Hình thức", manual ? "Thủ công" : "Tự động");
            appendRow(csv, "Tự trừ Ví", autoCollected + " Host (" + formatVndPlain(collectedAmount) + " VND)", "Cảnh báo 2 ngày", warned + " Host", "Khóa quá hạn", locked + " Host");
        }
        csv.append("\r\n");

        if (isEn) {
            appendRow(csv, "No.", "Host ID", "Host Name", "Host Wallet", "Action Taken", "Debt Amount (VND)", "Wallet Balance (VND)", "Shortage (VND)", "Settlement / Lock Deadline");
        } else if (isJa) {
            appendRow(csv, "No.", "ホストID", "ホスト名", "ホストウォレット", "処理結果", "未収金額 (VND)", "ウォレット残高 (VND)", "不足額 (VND)", "精算コード / ロック期限");
        } else {
            appendRow(csv, "STT", "Host ID", "Tên Host", "Mã Ví Host", "Kết Quả Xử Lý", "Công Nợ (VND)", "Số Dư Ví (VND)", "Còn Thiếu (VND)", "Mã Phiếu / Hạn Khóa");
        }

        if (details.isEmpty()) {
            appendRow(csv, "-", isEn
                    ? "No host debt records processed in this run."
                    : isJa
                        ? "今回の実行で処理対象の未収金ホストはありませんでした。"
                        : "Không có Host nào phát sinh công nợ phí sàn trong lần chạy này.");
        } else {
            int idx = 1;
            for (Map<String, Object> row : details) {
                BigDecimal walletBefore = row.containsKey("walletBalanceBefore")
                        ? readDecimal(row, "walletBalanceBefore")
                        : readDecimal(row, "walletBalance");
                String action = readStr(row, "action", "");
                String actionLabel = switch (action) {
                    case "AUTO_DEBITED_FROM_WALLET" -> "Đã trừ Ví Host";
                    case "WARNING_2D_SENT" -> "Cảnh báo (hạn 2 ngày)";
                    case "HOST_LOCKED_OVERDUE_2D" -> "Đã khóa quá hạn";
                    default -> action;
                };
                String refOrDeadline = readStr(row, "settlementCode", "");
                if (refOrDeadline.isBlank()) {
                    refOrDeadline = readStr(row, "lockDeadline", "-");
                }

                appendRow(csv,
                        String.valueOf(idx++),
                        readStr(row, "hostId", ""),
                        readStr(row, "hostName", ""),
                        readStr(row, "walletCode", ""),
                        actionLabel,
                        formatVndPlain(readDecimal(row, "debtAmount")),
                        formatVndPlain(walletBefore),
                        row.containsKey("shortage") ? formatVndPlain(readDecimal(row, "shortage")) : "0",
                        refOrDeadline
                );
            }
        }

        return writeReportFile(JobType.FINANCE_MONTHLY_DEBT_COLLECTION, now, fileName, csv.toString());
    }

    /**
     * Lists generated batch reports under reportsBaseDir (newest first).
     */
    public List<Map<String, Object>> listGeneratedReports(String jobTypeFilter) {
        Path base = getReportsBasePath();
        if (!Files.exists(base)) {
            return Collections.emptyList();
        }
        String normalizedFilter = (jobTypeFilter != null && !jobTypeFilter.isBlank() && !"ALL".equalsIgnoreCase(jobTypeFilter))
                ? jobTypeFilter.trim().toUpperCase()
                : null;

        List<Map<String, Object>> results = new ArrayList<>();
        try (Stream<Path> walk = Files.walk(base, 5)) {
            walk.filter(Files::isRegularFile)
                    .filter(p -> p.getFileName().toString().toLowerCase().endsWith(".csv"))
                    .forEach(p -> {
                        try {
                            Path rel = base.relativize(p);
                            String relPath = rel.toString().replace('\\', '/');
                            String[] parts = relPath.split("/");
                            String jobType = parts.length >= 1 ? parts[0] : "UNKNOWN";
                            if ("SYSTEM_AUDIT_LOG".equalsIgnoreCase(jobType)) {
                                return; // Shown in dedicated Audit Log reports view
                            }
                            if (normalizedFilter != null && !normalizedFilter.equalsIgnoreCase(jobType)) {
                                return;
                            }
                            String year = parts.length >= 2 ? parts[1] : "";
                            String month = parts.length >= 3 ? parts[2] : "";
                            String day = parts.length >= 4 ? parts[3] : "";
                            long size = Files.size(p);
                            Instant modified = Files.getLastModifiedTime(p).toInstant();

                            Map<String, Object> item = new LinkedHashMap<>();
                            item.put("relativePath", relPath);
                            item.put("finderPath", "reports/" + relPath);
                            item.put("jobType", jobType);
                            item.put("year", year);
                            item.put("month", month);
                            item.put("day", day);
                            item.put("folderPath", parts.length >= 4 ? (jobType + "/" + year + "/" + month + "/" + day) : jobType);
                            item.put("fileName", p.getFileName().toString());
                            item.put("sizeBytes", size);
                            item.put("modifiedAt", LocalDateTime.ofInstant(modified, ZoneId.systemDefault()).toString());
                            item.put("_sortEpoch", modified.toEpochMilli());
                            results.add(item);
                        } catch (IOException ignored) {
                        }
                    });
        } catch (IOException e) {
            log.warn("[JOB-REPORT] Could not list reports in {}: {}", base, e.getMessage());
        }

        results.sort((a, b) -> Long.compare((Long) b.get("_sortEpoch"), (Long) a.get("_sortEpoch")));
        for (Map<String, Object> r : results) {
            r.remove("_sortEpoch");
        }
        return results;
    }

    /**
     * Resolves a relative report path safely inside reportsBaseDir (prevents path traversal).
     */
    public Path resolveReportFileSafely(String relativePath) {
        if (relativePath == null || relativePath.isBlank()) {
            throw new IllegalArgumentException("Thiếu đường dẫn file report.");
        }
        String cleaned = relativePath.trim().replace('\\', '/');
        if (cleaned.startsWith("reports/")) {
            cleaned = cleaned.substring("reports/".length());
        }
        if (cleaned.startsWith("/") || cleaned.contains("..")) {
            throw new IllegalArgumentException("Đường dẫn file report không hợp lệ.");
        }
        Path base = getReportsBasePath();
        Path target = base.resolve(cleaned).normalize();
        if (!target.startsWith(base) || !Files.exists(target) || !Files.isRegularFile(target)) {
            throw new IllegalArgumentException("Không tìm thấy file report: " + relativePath);
        }
        return target;
    }

    private boolean hasReportForDate(JobType jobType, LocalDate date) {
        Path dayDir = getReportsBasePath()
                .resolve(jobType.name())
                .resolve(date.format(YEAR_FMT))
                .resolve(date.format(MONTH_FMT))
                .resolve(date.format(DAY_FMT));
        if (!Files.exists(dayDir) || !Files.isDirectory(dayDir)) {
            return false;
        }
        try (Stream<Path> s = Files.list(dayDir)) {
            return s.anyMatch(p -> Files.isRegularFile(p) && p.getFileName().toString().toLowerCase().endsWith(".csv"));
        } catch (IOException e) {
            return false;
        }
    }

    private String writeReportFile(JobType jobType, LocalDateTime now, String fileName, String content) {
        try {
            Path base = getReportsBasePath();
            Path targetDir = base
                    .resolve(jobType.name())
                    .resolve(now.format(YEAR_FMT))
                    .resolve(now.format(MONTH_FMT))
                    .resolve(now.format(DAY_FMT));
            Files.createDirectories(targetDir);

            Path filePath = targetDir.resolve(fileName);
            Files.writeString(filePath, content, StandardCharsets.UTF_8, StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);

            String relativePath = base.relativize(filePath).toString().replace('\\', '/');
            log.info("[JOB-REPORT] Generated batch report: {}", filePath);
            return relativePath;
        } catch (IOException e) {
            log.error("[JOB-REPORT] Failed to write batch report for {}: {}", jobType, e.getMessage(), e);
            return null;
        }
    }

    private String normalizeLang(String lang) {
        if (lang == null) return "vi";
        String l = lang.trim().toLowerCase();
        if (l.startsWith("en")) return "en";
        if (l.startsWith("ja")) return "ja";
        return "vi";
    }

    private String formatBookingCode(Object raw) {
        if (raw == null) return "-";
        String s = String.valueOf(raw).trim();
        if (s.isEmpty()) return "-";
        return s.toUpperCase().startsWith("BK-") ? s.toUpperCase() : ("BK-" + s);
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

    private String safe(String val) {
        return val == null ? "" : val;
    }

    private int readInt(Map<String, Object> map, String key, int fallback) {
        Object val = map.get(key);
        return val instanceof Number n ? n.intValue() : fallback;
    }

    private BigDecimal readDecimal(Map<String, Object> map, String key) {
        Object val = map.get(key);
        if (val instanceof BigDecimal bd) return bd;
        if (val instanceof Number n) return BigDecimal.valueOf(n.doubleValue());
        if (val instanceof String s && !s.isBlank()) {
            try {
                return new BigDecimal(s.trim());
            } catch (NumberFormatException ignored) {
            }
        }
        return BigDecimal.ZERO;
    }

    private String readStr(Map<String, Object> map, String key, String fallback) {
        Object val = map.get(key);
        return val != null ? String.valueOf(val) : fallback;
    }

    private String formatVndPlain(BigDecimal amount) {
        if (amount == null) return "0";
        return String.valueOf(amount.longValue());
    }
}
