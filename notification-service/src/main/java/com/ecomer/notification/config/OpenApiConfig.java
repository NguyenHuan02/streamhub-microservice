package com.ecomer.notification.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI notificationOpenAPI() {
        return new OpenAPI()
                .info(new Info()
                        .title("Smart Stay Manager - Notification & Real-Time SSE API")
                        .description("API quản lý thông báo, sự kiện RabbitMQ và Server-Sent Events (SSE) Stream")
                        .version("v1.0.0")
                        .contact(new Contact().name("SmartStay Engineering Team").email("support@smartstay.vn"))
                        .license(new License().name("Apache 2.0").url("http://springdoc.org")));
    }
}
