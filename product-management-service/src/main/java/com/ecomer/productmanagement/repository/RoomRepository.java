package com.ecomer.productmanagement.repository;

import com.ecomer.productmanagement.entity.Room;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface RoomRepository extends JpaRepository<Room, Long> {
    List<Room> findByPropertyId(Long propertyId);
    List<Room> findByPropertyIdIn(Collection<Long> propertyIds);
    List<Room> findByRoomTypeId(Long roomTypeId);
    List<Room> findByStatus(String status);
    List<Room> findByPropertyIdAndStatus(Long propertyId, String status);
}
