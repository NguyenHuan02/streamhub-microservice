package com.ecomer.jobservice.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.web.client.RestTemplate;

import java.util.concurrent.ThreadPoolExecutor;

/**
 * Resource-Optimized Bulkhead Thread Pool Configuration for job-service:
 * - jobTaskExecutor: Heavy on-demand batch jobs (Excel Import/Export, Bulk Updates)
 * - automationTaskScheduler: Isolated lean pool for recurring background automation jobs
 * Both pools support live resizing via JobResourceGovernorService.
 */
@Configuration
@EnableAsync
@EnableScheduling
public class JobThreadPoolConfig {

    @Value("${app.job.thread-pool.core-size:2}")
    private int coreSize;

    @Value("${app.job.thread-pool.max-size:4}")
    private int maxSize;

    @Value("${app.job.thread-pool.queue-capacity:200}")
    private int queueCapacity;

    @Value("${app.job.thread-pool.thread-name-prefix:JobWorker-}")
    private String threadNamePrefix;

    @Value("${app.job.scheduler.pool-size:2}")
    private int schedulerPoolSize;

    @Value("${app.job.http.connect-timeout-ms:3000}")
    private int httpConnectTimeoutMs;

    @Value("${app.job.http.read-timeout-ms:15000}")
    private int httpReadTimeoutMs;

    @Bean(name = "jobTaskExecutor")
    public ThreadPoolTaskExecutor jobTaskExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(coreSize);
        executor.setMaxPoolSize(Math.max(coreSize, maxSize));
        executor.setQueueCapacity(queueCapacity);
        executor.setKeepAliveSeconds(60);
        executor.setAllowCoreThreadTimeOut(true);
        executor.setThreadNamePrefix(threadNamePrefix);
        executor.setWaitForTasksToCompleteOnShutdown(true);
        executor.setAwaitTerminationSeconds(30);
        executor.setRejectedExecutionHandler(new ThreadPoolExecutor.AbortPolicy());
        executor.initialize();
        return executor;
    }

    @Bean(name = "automationTaskScheduler")
    public ThreadPoolTaskScheduler automationTaskScheduler() {
        ThreadPoolTaskScheduler scheduler = new ThreadPoolTaskScheduler();
        scheduler.setPoolSize(Math.max(1, schedulerPoolSize));
        scheduler.setThreadNamePrefix("AutoJob-");
        scheduler.setWaitForTasksToCompleteOnShutdown(true);
        scheduler.setAwaitTerminationSeconds(20);
        scheduler.setRemoveOnCancelPolicy(true);
        scheduler.initialize();
        return scheduler;
    }

    @Bean
    public RestTemplate restTemplate() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(httpConnectTimeoutMs);
        factory.setReadTimeout(httpReadTimeoutMs);
        return new RestTemplate(factory);
    }
}
