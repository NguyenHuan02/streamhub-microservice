package com.ecomer.location.repository;

import com.ecomer.location.entity.Province;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProvinceRepository extends JpaRepository<Province, String> {

    List<Province> findByIsActiveTrueOrderByNameAsc();

    @Query("""
            SELECT p FROM Province p
            WHERE p.isActive = true
              AND (LOWER(p.searchText) LIKE CONCAT('%', :q, '%')
                   OR LOWER(p.code) = :q
                   OR LOWER(p.postcodePrefix) LIKE CONCAT('%', :q, '%'))
            ORDER BY p.name ASC
            """)
    List<Province> searchByQuery(@Param("q") String normalizedQuery, Pageable pageable);

    @Query("""
            SELECT p FROM Province p
            WHERE p.isActive = true
              AND (p.defaultPostcode = :pc OR p.postcodePrefix LIKE CONCAT('%', :prefix, '%'))
            ORDER BY p.name ASC
            """)
    List<Province> findByPostcodeOrPrefix(@Param("pc") String postcode, @Param("prefix") String prefix);
}
