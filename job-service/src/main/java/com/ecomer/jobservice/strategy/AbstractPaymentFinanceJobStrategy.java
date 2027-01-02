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
 * Shared base strategy for background Finance Auto-Jobs that invoke payment-service internal endpoints
 * authenticated with X-Internal-Secret.
 */
@Slf4j
public abstract class AbstractPaymentFinanceJobStrategy implements JobStrategy {

    @Autowired
    protected RestTemplate restTemplate;

    @Value("${app.payment-service.url:http://localhost:8084}")
    protected String paymentServiceUrl;

    @Value("${rbac.internal-secret:your-secret-key-change-this-in-production-environment-please-use-at-least-32-characters}")
    protected String internalSecret;

    protected abstract String getEndpointPath();

    protected abstract String getDefaultSuccessMessage();

    @Override
    @SuppressWarnings("unchecked")
    public void execute(JobContext context) {
        String url = paymentServiceUrl + getEndpointPath();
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
            boolean manual = context.getAgentUsername() != null
                    && !"system-scheduler".equalsIgnoreCase(context.getAgentUsername());
            int scanned = readInt(body, "scannedCount", readInt(body, "processedHosts", readInt(body, "createdSettlements", 1)));
            int affected = readInt(body, "affectedCount", readInt(body, "createdSettlements", readInt(body, "autoCollectedCount", 0)));
            String message = body.get("message") != null
                    ? String.valueOf(body.get("message"))
                    : getDefaultSuccessMessage();

            context.setTotalRecords(scanned);
            context.setProcessedRecords(scanned);
            context.setSuccessCount(affected);
            context.setFileName(message);
            afterExecute(context, body, manual);
            context.updateProgress(context.getProcessedRecords(), Math.max(context.getTotalRecords(), 1));
            log.info("[AUTO-FINANCE-JOB:{}] {}", getJobType(), context.getFileName());
        }
    }

    protected void afterExecute(JobContext context, Map<String, Object> body, boolean manual) {
        // Hook for subclasses (e.g. automatic report file export after execution)
    }

    protected int readInt(Map<String, Object> map, String key, int fallback) {
        Object val = map.get(key);
        return val instanceof Number n ? n.intValue() : fallback;
    }

    @Override
    public byte[] generateSampleTemplate() {
        return new byte[0];
    }
}
