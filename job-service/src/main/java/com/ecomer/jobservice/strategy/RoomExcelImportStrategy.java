package com.ecomer.jobservice.strategy;

import com.ecomer.jobservice.core.JobContext;
import com.ecomer.jobservice.core.JobStrategy;
import com.ecomer.jobservice.enums.JobType;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.util.*;

@Component
@RequiredArgsConstructor
@Slf4j
public class RoomExcelImportStrategy implements JobStrategy {

    private final JdbcTemplate jdbcTemplate;

    @Override
    public JobType getJobType() {
        return JobType.ROOM_IMPORT_EXCEL;
    }

    @Override
    @Transactional(rollbackFor = Throwable.class)
    public void execute(JobContext context) throws Exception {
        log.info("Executing RoomExcelImportStrategy for Job [{}] - Property [{}]", context.getJobCode(), context.getPropertyId());

        if (context.getFileBytes() == null || context.getFileBytes().length == 0) {
            throw new IllegalArgumentException("Dữ liệu tệp Excel rỗng!");
        }

        List<Map<String, Object>> parsedRooms = new ArrayList<>();
        Set<String> roomNumbersInFile = new HashSet<>();

        // 1. Fetch existing room numbers in database for this property
        List<String> existingRoomNumbers = jdbcTemplate.query(
                "SELECT LOWER(TRIM(room_number)) FROM rooms WHERE property_id = ?",
                (rs, rowNum) -> rs.getString(1),
                context.getPropertyId()
        );
        Set<String> existingRoomSet = new HashSet<>(existingRoomNumbers);

        // 2. Parse Excel Workbook (release raw byte[] immediately after closing stream)
        byte[] rawBytes = context.getFileBytes();
        context.setFileBytes(null);
        try (Workbook workbook = WorkbookFactory.create(new ByteArrayInputStream(rawBytes))) {
            Sheet sheet = workbook.getSheetAt(0);
            int lastRowNum = sheet.getLastRowNum();
            int totalRows = Math.max(0, lastRowNum);
            context.setTotalRecords(totalRows);

            DataFormatter formatter = new DataFormatter();

            for (int r = 1; r <= lastRowNum; r++) {
                Row row = sheet.getRow(r);
                if (row == null) continue;

                String roomNumber = formatter.formatCellValue(row.getCell(0)).trim();
                if (roomNumber.isEmpty()) {
                    continue; // Skip completely empty rows
                }

                int rowDisplay = r + 1;
                String roomLower = roomNumber.toLowerCase();

                // Validate Duplicate in File
                if (roomNumbersInFile.contains(roomLower)) {
                    context.addError(rowDisplay, roomNumber, "Số Phòng", "Số phòng bị trùng lặp trong tệp Excel!", roomNumber);
                    continue;
                }
                roomNumbersInFile.add(roomLower);

                // Validate Duplicate in Database
                if (existingRoomSet.contains(roomLower)) {
                    context.addError(rowDisplay, roomNumber, "Số Phòng", "Số phòng đã tồn tại trong cơ sở dữ liệu của chi nhánh này!", roomNumber);
                    continue;
                }

                // Floor
                String floorStr = formatter.formatCellValue(row.getCell(1)).trim();
                Integer floor = 1;
                if (!floorStr.isEmpty()) {
                    try {
                        floor = (int) Double.parseDouble(floorStr);
                    } catch (Exception e) {
                        context.addError(rowDisplay, roomNumber, "Tầng", "Số tầng không hợp lệ (phải là số nguyên)!", floorStr);
                        continue;
                    }
                }

                // Room Type
                String roomType = formatter.formatCellValue(row.getCell(2)).trim().toUpperCase();
                if (roomType.isEmpty()) roomType = "SINGLE";
                if (!Arrays.asList("SINGLE", "DOUBLE", "SUITE", "VIP", "STUDIO", "DORM").contains(roomType)) {
                    roomType = "SINGLE";
                }

                // Base Price
                String priceStr = formatter.formatCellValue(row.getCell(3)).trim().replaceAll("[,.]", "");
                BigDecimal basePrice = BigDecimal.valueOf(350000);
                if (!priceStr.isEmpty()) {
                    try {
                        basePrice = new BigDecimal(priceStr);
                        if (basePrice.compareTo(BigDecimal.ZERO) <= 0) {
                            context.addError(rowDisplay, roomNumber, "Giá Phòng", "Giá phòng phải lớn hơn 0 VNĐ!", priceStr);
                            continue;
                        }
                    } catch (Exception e) {
                        context.addError(rowDisplay, roomNumber, "Giá Phòng", "Định dạng giá phòng không hợp lệ!", priceStr);
                        continue;
                    }
                }

                // Electricity Rate
                String elecStr = formatter.formatCellValue(row.getCell(4)).trim().replaceAll("[,.]", "");
                BigDecimal elecRate = BigDecimal.valueOf(3500);
                if (!elecStr.isEmpty()) {
                    try { elecRate = new BigDecimal(elecStr); } catch (Exception ignored) {}
                }

                // Water Rate
                String waterStr = formatter.formatCellValue(row.getCell(5)).trim().replaceAll("[,.]", "");
                BigDecimal waterRate = BigDecimal.valueOf(25000);
                if (!waterStr.isEmpty()) {
                    try { waterRate = new BigDecimal(waterStr); } catch (Exception ignored) {}
                }

                // Max Occupants
                String maxOccStr = formatter.formatCellValue(row.getCell(6)).trim();
                Integer maxOccupants = 2;
                if (!maxOccStr.isEmpty()) {
                    try { maxOccupants = (int) Double.parseDouble(maxOccStr); } catch (Exception ignored) {}
                }

                // Area m2
                String areaStr = formatter.formatCellValue(row.getCell(7)).trim();
                Double areaM2 = 25.0;
                if (!areaStr.isEmpty()) {
                    try { areaM2 = Double.parseDouble(areaStr); } catch (Exception ignored) {}
                }

                // Amenities
                String amenities = formatter.formatCellValue(row.getCell(8)).trim();
                if (amenities.isEmpty()) amenities = "Điều hòa, Nóng lạnh, Wifi miễn phí";

                // Description
                String description = formatter.formatCellValue(row.getCell(9)).trim();
                if (description.isEmpty()) description = "Phòng tiêu chuẩn " + roomType;

                Map<String, Object> roomData = new HashMap<>();
                roomData.put("propertyId", context.getPropertyId());
                roomData.put("roomNumber", roomNumber);
                roomData.put("floor", floor);
                roomData.put("roomType", roomType);
                roomData.put("status", "AVAILABLE");
                roomData.put("basePrice", basePrice);
                roomData.put("electricityRate", elecRate);
                roomData.put("waterRate", waterRate);
                roomData.put("maxOccupants", maxOccupants);
                roomData.put("areaSquareMeter", areaM2);
                roomData.put("amenities", amenities);
                roomData.put("description", description);

                parsedRooms.add(roomData);
                context.updateProgress(r, totalRows);
            }
        }

        // 3. Check Atomic Rollback Condition
        if (context.isRollbackOnError() && !context.getErrors().isEmpty()) {
            log.warn("Job [{}] has {} validation errors with rollbackOnError=TRUE. Rolling back entire transaction!",
                    context.getJobCode(), context.getErrors().size());
            throw new IllegalStateException("Phát hiện " + context.getErrors().size() + " dòng dữ liệu không hợp lệ trong tệp Excel! Hệ thống đã tự động ROLLBACK toàn bộ dữ liệu để đảm bảo an toàn.");
        }

        // 4. Batch Insert into PostgreSQL 'rooms' Table
        if (!parsedRooms.isEmpty()) {
            String insertSql = "INSERT INTO rooms (property_id, room_number, floor, room_type, status, base_price, electricity_rate, water_rate, max_occupants, area_m2, amenities, description, created_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

            jdbcTemplate.batchUpdate(insertSql, parsedRooms, 500, (ps, room) -> {
                ps.setLong(1, (Long) room.get("propertyId"));
                ps.setString(2, (String) room.get("roomNumber"));
                ps.setInt(3, (Integer) room.get("floor"));
                ps.setString(4, (String) room.get("roomType"));
                ps.setString(5, (String) room.get("status"));
                ps.setBigDecimal(6, (BigDecimal) room.get("basePrice"));
                ps.setBigDecimal(7, (BigDecimal) room.get("electricityRate"));
                ps.setBigDecimal(8, (BigDecimal) room.get("waterRate"));
                ps.setInt(9, (Integer) room.get("maxOccupants"));
                ps.setDouble(10, (Double) room.get("areaSquareMeter"));
                ps.setString(11, (String) room.get("amenities"));
                ps.setString(12, (String) room.get("description"));
            });

            context.setSuccessCount(parsedRooms.size());
            log.info("Job [{}] successfully batch inserted {} rooms into property [{}]!",
                    context.getJobCode(), parsedRooms.size(), context.getPropertyId());
        }
    }

    @Override
    public byte[] generateSampleTemplate() throws Exception {
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Danh Sách Phòng");

            // Header Style
            CellStyle headerStyle = workbook.createCellStyle();
            Font font = workbook.createFont();
            font.setBold(true);
            font.setColor(IndexedColors.WHITE.getIndex());
            headerStyle.setFont(font);
            headerStyle.setFillForegroundColor(IndexedColors.ROYAL_BLUE.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            headerStyle.setAlignment(HorizontalAlignment.CENTER);
            headerStyle.setVerticalAlignment(VerticalAlignment.CENTER);

            // Column Headers
            String[] headers = {
                    "Số Phòng (*)",
                    "Tầng (*)",
                    "Loại Phòng (SINGLE/DOUBLE/SUITE/VIP/STUDIO/DORM)",
                    "Giá Gốc / Ngày (VNĐ) (*)",
                    "Giá Điện (VNĐ/kWh)",
                    "Giá Nước (VNĐ/khối)",
                    "Sức Chứa Tối Đa (Khách)",
                    "Diện Tích (m2)",
                    "Tiện Ích (cách nhau dấu phẩy)",
                    "Mô Tả Chi Tiết"
            };

            Row headerRow = sheet.createRow(0);
            headerRow.setHeightInPoints(28);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // Sample Data Rows
            Object[][] sampleData = {
                    {"P.101", 1, "SINGLE", 350000, 3500, 25000, 2, 22.5, "Điều hòa, Nóng lạnh, Wifi", "Phòng đơn view vườn"},
                    {"P.102", 1, "DOUBLE", 500000, 3500, 25000, 4, 32.0, "Điều hòa, SmartTV, Tủ lạnh, Ban công", "Phòng đôi view thành phố"},
                    {"P.201", 2, "VIP", 850000, 3500, 25000, 4, 45.0, "Điều hòa, Bồn tắm, Sofa, Ban công kính", "Phòng VIP cao cấp"},
                    {"P.202", 2, "STUDIO", 600000, 3500, 25000, 2, 35.0, "Bếp mini, Điều hòa, Máy giặt riêng", "Căn hộ Studio đầy đủ tiện nghi"}
            };

            for (int i = 0; i < sampleData.length; i++) {
                Row row = sheet.createRow(i + 1);
                for (int j = 0; j < sampleData[i].length; j++) {
                    Cell cell = row.createCell(j);
                    Object val = sampleData[i][j];
                    if (val instanceof Number) {
                        cell.setCellValue(((Number) val).doubleValue());
                    } else {
                        cell.setCellValue(val.toString());
                    }
                }
            }

            // Auto-size columns
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return out.toByteArray();
        }
    }
}
