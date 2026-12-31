package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.enums.JobType;
import org.springframework.stereotype.Component;

@Component
public class FinanceSubscriptionAutoRenewStrategy extends AbstractPaymentFinanceJobStrategy {

    @Override
    public JobType getJobType() {
        return JobType.FINANCE_SUBSCRIPTION_AUTO_RENEW;
    }

    @Override
    protected String getEndpointPath() {
        return "/api/v1/finance/internal/subscriptions/run-auto-renew";
    }

    @Override
    protected String getDefaultSuccessMessage() {
        return "Auto-Job quét gia hạn gói thuê bao hàng tháng hoàn tất (tự trừ Ví Host nếu bật auto-renew).";
    }
}
