package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Amenity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
public interface AmenityRepository extends JpaRepository<Amenity, Long> {
    List<Amenity> findByPropertyIdOrderByIdAsc(Long propertyId);
    List<Amenity> findByPropertyIdOrderByIdDesc(Long propertyId);
    List<Amenity> findByPropertyIdIsNullOrderByIdAsc();

    @Modifying
    @Transactional(rollbackFor = Throwable.class)
    @Query("DELETE FROM Amenity a WHERE a.propertyId = :propertyId")
    void deleteByPropertyId(@Param("propertyId") Long propertyId);
}
