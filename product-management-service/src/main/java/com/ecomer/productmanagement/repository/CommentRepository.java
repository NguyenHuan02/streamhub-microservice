package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Comment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommentRepository extends JpaRepository<Comment, Long> {

    List<Comment> findByVideoIdAndParentIdIsNullOrderByCreatedAtDesc(Long videoId);

    List<Comment> findByParentIdOrderByCreatedAtAsc(Long parentId);

    void deleteByVideoId(Long videoId);
}
