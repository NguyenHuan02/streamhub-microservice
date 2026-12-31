package com.ecomer.blog.config;

import com.ecomer.blog.entity.BlogPost;
import com.ecomer.blog.repository.BlogPostRepository;
import com.ecomer.blog.service.BlogService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Slf4j
@Component
@RequiredArgsConstructor
public class BlogDataInitializer implements CommandLineRunner {

    private final BlogService blogService;
    private final BlogPostRepository postRepository;

    @Override
    public void run(String... args) {
        blogService.getOrCreateConfig();
        if (postRepository.count() > 0) return;

        LocalDateTime now = LocalDateTime.now();

        String blocks1 = """
                [
                  {
                    "id": "b1", "type": "heading", "level": 2,
                    "text": "Xu hướng du lịch nghỉ dưỡng cuối năm: Trải nghiệm bản địa lên ngôi",
                    "fontFamily": "Georgia, serif", "fontSize": 26, "fontWeight": "700", "textAlign": "left", "textColor": ""
                  },
                  {
                    "id": "b2", "type": "paragraph",
                    "text": "Bước vào mùa du lịch cuối năm, du khách Việt Nam ngày càng ưu tiên những điểm lưu trú mang đậm dấu ấn văn hóa địa phương thay vì chỉ tìm nơi nghỉ chân đơn thuần. Từ phố cổ Hà Nội trầm mặc, cố đô Huế thơ mộng bên dòng Hương Giang đến cao nguyên Đà Lạt lộng gió, chất lượng dịch vụ và sự minh bạch giá phòng trở thành tiêu chí hàng đầu.",
                    "fontFamily": "Inter, sans-serif", "fontSize": 16, "fontWeight": "400", "textAlign": "justify", "textColor": ""
                  },
                  {
                    "id": "b3", "type": "image", "imageLayout": "LEFT",
                    "imageUrl": "https://images.unsplash.com/photo-1509030450996-dd1a26dda07a?auto=format&fit=crop&w=1000&q=80",
                    "caption": "Hà Nội dẫn đầu nhóm điểm đến được đặt phòng nhiều nhất quý IV.",
                    "sideText": "Theo dữ liệu đặt phòng thực tế từ SmartStay SmartTrend v2.0, Hà Nội và Huế liên tục giữ vững vị trí dẫn đầu nhờ sự kết hợp giữa di sản kiến trúc, ẩm thực mùa lạnh và hệ thống khách sạn boutique nâng cấp toàn diện.",
                    "borderRadius": 14, "imageHeight": 280
                  },
                  {
                    "id": "b4", "type": "quote",
                    "text": "Một chuyến đi trọn vẹn bắt đầu từ việc chọn đúng không gian lưu trú phù hợp nhịp sống và cảm xúc của chính bạn.",
                    "fontFamily": "Georgia, serif", "fontSize": 19, "textAlign": "center"
                  },
                  {
                    "id": "b5", "type": "cta",
                    "ctaLabel": "Khám phá phòng trống đang có ưu đãi",
                    "ctaUrl": "/search",
                    "textAlign": "center"
                  }
                ]
                """;

        String blocks2 = """
                [
                  {
                    "id": "c1", "type": "heading", "level": 2,
                    "text": "Bí quyết săn phòng đẹp với chi phí tối ưu trên SmartStay",
                    "fontFamily": "Inter, sans-serif", "fontSize": 25, "fontWeight": "800", "textAlign": "left", "textColor": ""
                  },
                  {
                    "id": "c2", "type": "paragraph",
                    "text": "Với hệ thống hội viên SmartStay VIP Club cùng Kho mã ưu đãi tập trung, du khách có thể tiết kiệm lên đến 12% tự động trên mỗi chuyến đi mà không cần chờ đợi các đợt săn sale ngắn ngủi.",
                    "fontFamily": "Inter, sans-serif", "fontSize": 16, "fontWeight": "400", "textAlign": "left", "textColor": ""
                  },
                  {
                    "id": "c3", "type": "image", "imageLayout": "FULL",
                    "imageUrl": "https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1200&q=80",
                    "caption": "Không gian lưu trú được kiểm duyệt trực tiếp hình ảnh và tình trạng phòng trống thực tế.",
                    "borderRadius": 16, "imageHeight": 360
                  },
                  {
                    "id": "c4", "type": "callout",
                    "text": "Mẹo nhanh: Bạn có thể nhắn trực tiếp cho Trợ lý AI SmartStay góc dưới màn hình theo ngân sách và thành phố mong muốn để nhận danh sách phòng trống chính xác ngay lập tức.",
                    "fontSize": 15
                  }
                ]
                """;

        postRepository.save(BlogPost.builder()
                .slug("top-diem-den-thinh-hanh-va-xu-huong-luu-tru-smartstay-2026")
                .title("Top điểm đến thịnh hành & Xu hướng lưu trú tinh tế trên SmartStay 2026")
                .summary("Khám phá 4 điểm đến được du khách đặt phòng nhiều nhất theo dữ liệu thực tế cùng góc nhìn về phong cách lưu trú Calm Luxury.")
                .coverImageUrl("https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&w=1200&q=80")
                .category("DESTINATION")
                .tags("Xu hướng, Hà Nội, Huế, Đà Nẵng, SmartStay")
                .blocksJson(blocks1.trim())
                .themeConfigJson("{\"fontFamily\":\"Inter, sans-serif\",\"baseFontSize\":16,\"maxWidth\":\"standard\",\"accentColor\":\"#4f46e5\"}")
                .authorUsername("admin")
                .authorName("Ban Biên Tập SmartStay")
                .authorRole("ADMIN")
                .city("Đà Nẵng")
                .status("PUBLISHED")
                .isFeatured(true)
                .publishedAt(now.minusDays(1))
                .reviewedBy("admin")
                .reviewedAt(now.minusDays(1))
                .isPaidPost(false)
                .feeAmount(BigDecimal.ZERO)
                .paymentStatus("FREE_ADMIN")
                .viewCount(186L)
                .readTimeMinutes(4)
                .validFlag(1)
                .build());

        postRepository.save(BlogPost.builder()
                .slug("cam-nang-dat-phong-thong-minh-va-toi-uu-quyen-loi-vip-smartstay")
                .title("Cẩm nang đặt phòng thông minh & tối ưu đặc quyền Hội viên VIP SmartStay")
                .summary("Hướng dẫn chi tiết cách tích điểm VIP từ các chuyến đi hoàn tất, sử dụng Ví Voucher và thanh toán 100% trực tuyến an toàn.")
                .coverImageUrl("https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=80")
                .category("TRAVEL_GUIDE")
                .tags("Cẩm nang, VIP Club, Voucher, Thanh toán Online")
                .blocksJson(blocks2.trim())
                .themeConfigJson("{\"fontFamily\":\"Inter, sans-serif\",\"baseFontSize\":16,\"maxWidth\":\"standard\",\"accentColor\":\"#4f46e5\"}")
                .authorUsername("admin")
                .authorName("Ban Biên Tập SmartStay")
                .authorRole("ADMIN")
                .city("Toàn quốc")
                .status("PUBLISHED")
                .isFeatured(false)
                .publishedAt(now.minusHours(12))
                .reviewedBy("admin")
                .reviewedAt(now.minusHours(12))
                .isPaidPost(false)
                .feeAmount(BigDecimal.ZERO)
                .paymentStatus("FREE_ADMIN")
                .viewCount(112L)
                .readTimeMinutes(3)
                .validFlag(1)
                .build());

        log.info("[BLOG-INIT] Seeded default pricing config and 2 editorial articles.");
    }
}
