package com.ecomer.blog.repository;

import com.ecomer.blog.entity.BlogPost;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface BlogPostRepository extends JpaRepository<BlogPost, Long> {
    Optional<BlogPost> findBySlug(String slug);
    boolean existsBySlug(String slug);
    List<BlogPost> findByStatusOrderByIsFeaturedDescPublishedAtDescCreatedAtDesc(String status);
    List<BlogPost> findByAuthorUsernameOrderByCreatedAtDesc(String authorUsername);
    List<BlogPost> findAllByOrderByCreatedAtDesc();
}
