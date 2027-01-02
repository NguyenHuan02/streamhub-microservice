package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.core.JobStrategy;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.service.JobReportGeneratorService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;

import java.util.Map;

/**
 * Daily Check-In (100% net after VAT & commission) & No-Show/Cancel (% configured, default 40% net)
 * Auto-Payout Job into Host Electronic Wallets (runs at configured hostPayoutTime, default 18:00 daily).
 */
@Slf4j
@Component
public class HostDailyCheckInPayoutStrategy implements JobStrategy {

    @Autowired
    private RestTemplate restTemplate;

    @Autowired
    private JobReportGeneratorService reportGeneratorService;

    @Value("${app.payment-service.url:http://localhost:8084}")
    private String paymentServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    private String internalSecret;

    @Override
    public JobType getJobType() {
        return JobType.HOST_DAILY_CHECKIN_PAYOUT;
    }

    @Override
    @SuppressWarnings("unchecked")
    public void execute(JobContext context) {
        boolean manual = context.getAgentUsername() != null
                && !"system-scheduler".equalsIgnoreCase(context.getAgentUsername());
        String url = paymentServiceUrl + "/api/v1/finance/internal/payouts/run-checkin-job?manual=" + manual;

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("X-Internal-Secret", internalSecret);

        ResponseEntity<Map> resp = restTemplate.exchange(
                url,
                HttpMethod.POST,
                new HttpEntity<>(null, headers),
                Map.class
        );

        Map<String, Object> body = resp.getBody();
        if (body != null) {
            int scanned = body.get("scannedCount") instanceof Number n ? n.intValue() : 0;
            int affected = body.get("affectedCount") instanceof Number n ? n.intValue() : 0;
            String message = body.get("message") != null
                    ? String.valueOf(body.get("message"))
                    : "Hoàn tất chạy Auto-Job chi trả tiền phòng cho Host.";

            String reportRelPath = reportGeneratorService.generateHostDailyCheckInPayoutReport(context, body, manual);
            if (reportRelPath != null) {
                context.setReportRelativePath(reportRelPath);
            }

            context.setTotalRecords(scanned);
            context.setProcessedRecords(scanned);
            context.setSuccessCount(affected);
            context.setFileName(message);
            context.updateProgress(scanned, Math.max(scanned, 1));
            log.info("[AUTO-STRATEGY:HOST_DAILY_CHECKIN_PAYOUT] {}", message);
        }
    }

    @Override
    public byte[] generateSampleTemplate() {
        return new byte[0];
    }
}
