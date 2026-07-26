package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.UserFollow;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserFollowRepository extends JpaRepository<UserFollow, Long> {

    boolean existsByFollowerUsernameAndFollowingUsername(String followerUsername, String followingUsername);

    Optional<UserFollow> findByFollowerUsernameAndFollowingUsername(String followerUsername, String followingUsername);

    List<UserFollow> findByFollowerUsernameOrderByCreatedAtDesc(String followerUsername);

    List<UserFollow> findByFollowingUsernameOrderByCreatedAtDesc(String followingUsername);

    long countByFollowerUsername(String followerUsername);

    long countByFollowingUsername(String followingUsername);
}
