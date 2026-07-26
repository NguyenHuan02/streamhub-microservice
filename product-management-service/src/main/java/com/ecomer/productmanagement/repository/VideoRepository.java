package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Video;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface VideoRepository extends JpaRepository<Video, Long> {
    Optional<Video> findBySlug(String slug);
    boolean existsBySlug(String slug);

    Page<Video> findByCategoryId(Long categoryId, Pageable pageable);
    Page<Video> findByIsActiveTrue(Pageable pageable);
    Page<Video> findByTitleContainingIgnoreCase(String title, Pageable pageable);
    Page<Video> findByCategoryIdAndIsActiveTrue(Long categoryId, Pageable pageable);
    Page<Video> findByTitleContainingIgnoreCaseAndIsActiveTrue(String title, Pageable pageable);
    
    @Query("SELECT v FROM Video v WHERE LOWER(v.uploaderUsername) = LOWER(:username)")
    Page<Video> findByUploaderUsernameIgnoreCase(@Param("username") String username, Pageable pageable);
}
