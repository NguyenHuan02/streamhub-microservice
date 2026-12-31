package com.ecomer.location.repository;

import com.ecomer.location.entity.Hamlet;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface HamletRepository extends JpaRepository<Hamlet, Long> {

    List<Hamlet> findByWardCodeAndIsActiveTrueOrderByFullNameAsc(String wardCode);

    @Query("""
            SELECT h FROM Hamlet h
            WHERE h.wardCode = :wardCode
              AND h.isActive = true
              AND (LOWER(h.searchText) LIKE CONCAT('%', :q, '%')
                   OR h.postcode LIKE CONCAT(:q, '%'))
            ORDER BY h.fullName ASC
            """)
    List<Hamlet> searchInWard(@Param("wardCode") String wardCode, @Param("q") String normalizedQuery);

    @Query("""
            SELECT h FROM Hamlet h
            WHERE h.isActive = true
              AND (LOWER(h.searchText) LIKE CONCAT('%', :q, '%')
                   OR h.postcode LIKE CONCAT(:q, '%'))
            ORDER BY h.fullName ASC
            """)
    List<Hamlet> searchGlobal(@Param("q") String normalizedQuery, Pageable pageable);

    @Query("SELECT h FROM Hamlet h WHERE h.wardCode = :wardCode AND LOWER(h.fullName) = LOWER(:fullName)")
    Optional<Hamlet> findByWardCodeAndFullNameIgnoreCase(@Param("wardCode") String wardCode, @Param("fullName") String fullName);

    List<Hamlet> findByPostcodeStartingWithAndIsActiveTrueOrderByFullNameAsc(String postcodePrefix, Pageable pageable);
}
