package com.ecomer.usermanagement.repository;

import com.ecomer.usermanagement.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByUsername(String username);
    Optional<User> findByEmail(String email);
    Optional<User> findByEmailIgnoreCase(String email);
    Optional<User> findByGoogleId(String googleId);
    Optional<User> findByUsernameOrEmail(String username, String email);
    boolean existsByUsername(String username);
    boolean existsByEmail(String email);

    List<User> findByParentAgentId(Long parentAgentId);
    List<User> findBySubRole(String subRole);
    List<User> findByRole(User.UserRole role);

    @Query(value = "SELECT * FROM users WHERE LOWER(username) = LOWER(:ident) OR LOWER(email) = LOWER(:ident) LIMIT 1", nativeQuery = true)
    Optional<User> findRawByUsernameOrEmail(@Param("ident") String ident);

    @Query(value = "SELECT * FROM users WHERE id = :id LIMIT 1", nativeQuery = true)
    Optional<User> findRawById(@Param("id") Long id);

    @Query(value = "SELECT * FROM users WHERE google_id = :gid OR LOWER(email) = LOWER(:email) LIMIT 1", nativeQuery = true)
    Optional<User> findRawByGoogleIdOrEmail(@Param("gid") String gid, @Param("email") String email);

    @Query(value = "SELECT COUNT(*) > 0 FROM users WHERE user_uid = :uid", nativeQuery = true)
    boolean existsRawByUserUid(@Param("uid") String uid);

    @Query(value = "SELECT COUNT(*) > 0 FROM users WHERE LOWER(username) = LOWER(:username)", nativeQuery = true)
    boolean existsRawByUsername(@Param("username") String username);

    @Query(value = "SELECT COUNT(*) > 0 FROM users WHERE LOWER(email) = LOWER(:email)", nativeQuery = true)
    boolean existsRawByEmail(@Param("email") String email);

    @Query(value = "SELECT * FROM users WHERE parent_agent_id IS NULL AND (is_active = false OR valid_flag IN (2, 3))", nativeQuery = true)
    List<User> findRawSuspendedOwners();

    @Query("SELECT u FROM User u WHERE " +
           "(:keyword IS NULL OR :keyword = '' OR " +
           "LOWER(u.username) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.userUid) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.firstName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.lastName) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.email) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.phoneNumber) LIKE LOWER(CONCAT('%', :keyword, '%')) OR " +
           "LOWER(u.propertyName) LIKE LOWER(CONCAT('%', :keyword, '%'))) " +
           "AND (:role IS NULL OR u.role = :role) " +
           "AND (:subRole IS NULL OR :subRole = '' OR u.subRole = :subRole) " +
           "AND (:parentAgentId IS NULL OR u.id = :parentAgentId OR u.parentAgentId = :parentAgentId) " +
           "AND (:isActive IS NULL OR u.isActive = :isActive) " +
           "AND (u.validFlag IS NULL OR u.validFlag <> 2)")
    Page<User> searchUsers(
            @Param("keyword") String keyword,
            @Param("role") User.UserRole role,
            @Param("subRole") String subRole,
            @Param("parentAgentId") Long parentAgentId,
            @Param("isActive") Boolean isActive,
            Pageable pageable);
}
