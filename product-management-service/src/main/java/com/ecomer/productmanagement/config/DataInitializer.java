package com.ecomer.productmanagement.config;

import com.ecomer.productmanagement.entity.Category;
import com.ecomer.productmanagement.entity.Video;
import com.ecomer.productmanagement.repository.CategoryRepository;
import com.ecomer.productmanagement.repository.VideoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.util.Arrays;
import java.util.List;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final CategoryRepository categoryRepository;
    private final VideoRepository videoRepository;

    @Override
    public void run(String... args) throws Exception {
        if (categoryRepository.count() == 0) {
            log.info("Seeding initial categories...");
            Category tech = categoryRepository.save(Category.builder().name("Công nghệ").slug("cong-nghe").description("Công nghệ & Phần mềm").icon("fas fa-laptop-code text-primary").build());
            Category edu = categoryRepository.save(Category.builder().name("Giáo dục").slug("giao-duc").description("Học tập & Đào tạo").icon("fas fa-graduation-cap text-success").build());
            Category ent = categoryRepository.save(Category.builder().name("Giải trí").slug("giai-tri").description("Giải trí & Đời sống").icon("fas fa-film text-danger").build());

            if (videoRepository.count() == 0) {
                log.info("Seeding initial videos into database...");
                List<Video> sampleVideos = Arrays.asList(
                    Video.builder()
                        .title("Building Microservices Architecture with Spring Boot & Docker")
                        .slug("building-microservices-architecture")
                        .description("Comprehensive video tutorial on microservice design patterns, API Gateways, and event streaming.")
                        .thumbnailUrl("https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600&auto=format&fit=crop")
                        .videoUrl("https://www.w3schools.com/html/mov_bbb.mp4")
                        .category(tech)
                        .uploaderUsername("nguyen_agent")
                        .uploaderFullName("Nguyen Agent")
                        .duration(840)
                        .views(14200L)
                        .status("PUBLISHED")
                        .isActive(true)
                        .build(),
                    Video.builder()
                        .title("Angular 18 Signals & Standalone Components Masterclass")
                        .slug("angular-18-signals-masterclass")
                        .description("Learn how to manage application state effortlessly using Angular 18 Signals and Reactive Extensions.")
                        .thumbnailUrl("https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=600&auto=format&fit=crop")
                        .videoUrl("https://www.w3schools.com/html/mov_bbb.mp4")
                        .category(tech)
                        .uploaderUsername("nguyen_agent")
                        .uploaderFullName("Nguyen Agent")
                        .duration(620)
                        .views(9850L)
                        .status("PUBLISHED")
                        .isActive(true)
                        .build(),
                    Video.builder()
                        .title("Top 10 AI Tools Developers Must Use in 2026")
                        .slug("top-10-ai-tools-developers")
                        .description("Discover the latest AI coding assistants, automated test generators, and cloud deployment bots.")
                        .thumbnailUrl("https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600&auto=format&fit=crop")
                        .videoUrl("https://www.w3schools.com/html/mov_bbb.mp4")
                        .category(tech)
                        .uploaderUsername("tech_master")
                        .uploaderFullName("Tech Master VIP")
                        .duration(450)
                        .views(24500L)
                        .status("PUBLISHED")
                        .isActive(true)
                        .build(),
                    Video.builder()
                        .title("Fullstack E-Commerce Microservices Blueprint 2026")
                        .slug("fullstack-ecommerce-microservices")
                        .description("End-to-end architecture breakdown for high throughput shopping platforms using Spring Cloud & Angular.")
                        .thumbnailUrl("https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=600&auto=format&fit=crop")
                        .videoUrl("https://www.w3schools.com/html/mov_bbb.mp4")
                        .category(tech)
                        .uploaderUsername("coder_pro")
                        .uploaderFullName("Coder Pro Channel")
                        .duration(1200)
                        .views(18900L)
                        .status("PUBLISHED")
                        .isActive(true)
                        .build(),
                    Video.builder()
                        .title("Luyện Nói Tiếng Anh Giao Tiếp Siêu Tốc Cho Người Mới Bắt Đầu")
                        .slug("luyen-noi-tieng-anh-giao-tiep")
                        .description("Lớp học trực tiếp luyện nói tiếng Anh giao tiếp chuẩn bản ngữ với Kevin Mark English.")
                        .thumbnailUrl("https://images.unsplash.com/photo-1522202176988-66273c2fd55f?w=600&auto=format&fit=crop")
                        .videoUrl("https://www.w3schools.com/html/mov_bbb.mp4")
                        .category(edu)
                        .uploaderUsername("kevinmarkenglish")
                        .uploaderFullName("Kevin Mark English 🇻🇳")
                        .duration(950)
                        .views(38200L)
                        .status("PUBLISHED")
                        .isActive(true)
                        .build()
                );
                videoRepository.saveAll(sampleVideos);
                log.info("Successfully seeded {} initial videos!", sampleVideos.size());
            }
        }
    }
}
