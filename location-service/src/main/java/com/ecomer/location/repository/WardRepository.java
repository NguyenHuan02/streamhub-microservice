package com.ecomer.location.repository;

import com.ecomer.location.entity.Ward;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface WardRepository extends JpaRepository<Ward, String> {

    List<Ward> findByProvinceCodeAndIsActiveTrueOrderByNameAsc(String provinceCode);

    @Query("""
            SELECT w FROM Ward w
            WHERE w.provinceCode = :provinceCode
              AND w.isActive = true
              AND (LOWER(w.searchText) LIKE CONCAT('%', :q, '%')
                   OR w.postcode LIKE CONCAT(:q, '%')
                   OR w.code = :q)
            ORDER BY w.name ASC
            """)
    List<Ward> searchInProvince(@Param("provinceCode") String provinceCode, @Param("q") String normalizedQuery);

    @Query("""
            SELECT w FROM Ward w
            WHERE w.isActive = true
              AND (LOWER(w.searchText) LIKE CONCAT('%', :q, '%')
                   OR w.postcode LIKE CONCAT(:q, '%'))
            ORDER BY w.name ASC
            """)
    List<Ward> searchGlobal(@Param("q") String normalizedQuery, Pageable pageable);

    List<Ward> findByPostcodeStartingWithAndIsActiveTrueOrderByNameAsc(String postcodePrefix, Pageable pageable);
}
