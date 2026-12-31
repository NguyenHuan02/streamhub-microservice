package com.ecomer.location.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * 100% Public CORS Configuration — no authentication or authorization required.
 */
@Configuration
public class PublicWebConfig implements WebMvcConfigurer {

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                .allowedOriginPatterns("*")
                .allowedMethods("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS", "HEAD")
                .allowedHeaders("*")
                .maxAge(3600);
    }

    @Bean
    public RestTemplate restTemplate() {
        return new RestTemplate();
    }

    @Bean
    public OpenAPI locationOpenAPI() {
        return new OpenAPI()
                .info(new Info()
                        .title("Location & Postal Code Public Microservice")
                        .version("1.0.0")
                        .description("Public standalone microservice for administrative locations (Province/City -> Ward/Commune -> Hamlet/Neighborhood) and National Postal Codes. Open access — no auth required."));
    }
}
