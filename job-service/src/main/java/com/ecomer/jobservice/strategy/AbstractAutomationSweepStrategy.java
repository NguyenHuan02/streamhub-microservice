package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.core.JobStrategy;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.web.client.RestTemplate;

import java.util.Map;

/**
 * Clean template base class for recurring background automation strategies.
 * Adding a new background automation job only requires subclassing this and specifying JobType + endpoint path.
 */
@Slf4j
public abstract class AbstractAutomationSweepStrategy implements JobStrategy {

    @Autowired
    protected RestTemplate restTemplate;

    @Value("${app.product-service.url:http://localhost:8082}")
    protected String productServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    protected String internalSecret;

    protected abstract String getInternalEndpointPath();

    @Override
    @SuppressWarnings("unchecked")
    public void execute(JobContext context) {
        StringBuilder url = new StringBuilder(productServiceUrl)
                .append("/api/v1")
                .append(getInternalEndpointPath());
        boolean manual = context.getAgentUsername() != null && !"system-scheduler".equalsIgnoreCase(context.getAgentUsername());
        String sep = "?";
        if (context.getPropertyId() != null) {
            url.append(sep).append("propertyId=").append(context.getPropertyId());
            sep = "&";
        }
        if (manual) {
            url.append(sep).append("manual=true");
        }

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("X-Internal-Secret", internalSecret);

        ResponseEntity<Map> resp = restTemplate.exchange(
                url.toString(),
                HttpMethod.POST,
                new HttpEntity<>(null, headers),
                Map.class
        );

        Map<String, Object> body = resp.getBody();
        if (body != null) {
            int scanned = body.get("scannedCount") instanceof Number n ? n.intValue() : 0;
            int affected = body.get("affectedCount") instanceof Number n ? n.intValue() : 0;
            String message = body.get("message") != null ? String.valueOf(body.get("message")) : "Hoàn tất quét tự động.";

            context.setTotalRecords(scanned);
            context.setProcessedRecords(scanned);
            context.setSuccessCount(affected);
            context.setFileName(message); // Reuse compact summary field for display in job_records
            context.updateProgress(scanned, Math.max(scanned, 1));
            log.info("[AUTO-STRATEGY:{}] {}", getJobType(), message);
        }
    }

    @Override
    public byte[] generateSampleTemplate() {
        return new byte[0];
    }
}
