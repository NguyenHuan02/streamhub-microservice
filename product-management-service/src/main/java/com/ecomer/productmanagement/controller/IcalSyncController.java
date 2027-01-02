package com.ecomer.productmanagement.controller;

import com.ecomer.productmanagement.security.PropertyOwnershipGuard;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * RFC 5545 iCalendar (.ics) Channel Manager Sync Controller.
 * - Export: Booking.com, Agoda, Airbnb can subscribe to /stay-manager/ical/rooms/{roomId}.ics
 *   or /stay-manager/ical/properties/{propertyId}.ics to block SmartStay booked dates automatically.
 * - Import: Hosts can import external OTA .ics feeds to detect external blocked ranges & overbooking conflicts.
 */
@Slf4j
@RestController
@RequestMapping("/stay-manager/ical")
@RequiredArgsConstructor
public class IcalSyncController {

    private static final DateTimeFormatter ICS_DATE = DateTimeFormatter.ofPattern("yyyyMMdd");
    private static final DateTimeFormatter ICS_STAMP = DateTimeFormatter.ofPattern("yyyyMMdd'T'HHmmss'Z'");

    private final JdbcTemplate jdbcTemplate;
    private final PropertyOwnershipGuard ownershipGuard;

    @GetMapping(value = "/rooms/{roomId}.ics", produces = "text/calendar;charset=UTF-8")
    public ResponseEntity<String> exportRoomIcal(@PathVariable Long roomId) {
        List<Map<String, Object>> bookings = jdbcTemplate.queryForList(
                "SELECT b.id, b.check_in_date, b.check_out_date, b.status, r.room_number, p.name AS property_name " +
                "FROM bookings b " +
                "LEFT JOIN rooms r ON r.id = b.room_id " +
                "LEFT JOIN properties p ON p.id = b.property_id " +
                "WHERE b.room_id = ? AND UPPER(COALESCE(b.status, '')) IN ('CONFIRMED', 'CHECKED_IN', 'PENDING') " +
                "ORDER BY b.check_in_date ASC",
                roomId);
        String ics = buildIcalDocument("SmartStay Room #" + roomId, bookings);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"smartstay-room-" + roomId + ".ics\"")
                .contentType(MediaType.parseMediaType("text/calendar;charset=UTF-8"))
                .body(ics);
    }

    @GetMapping(value = "/properties/{propertyId}.ics", produces = "text/calendar;charset=UTF-8")
    public ResponseEntity<String> exportPropertyIcal(@PathVariable Long propertyId) {
        List<Map<String, Object>> bookings = jdbcTemplate.queryForList(
                "SELECT b.id, b.check_in_date, b.check_out_date, b.status, r.room_number, p.name AS property_name " +
                "FROM bookings b " +
                "LEFT JOIN rooms r ON r.id = b.room_id " +
                "LEFT JOIN properties p ON p.id = b.property_id " +
                "WHERE b.property_id = ? AND UPPER(COALESCE(b.status, '')) IN ('CONFIRMED', 'CHECKED_IN', 'PENDING') " +
                "ORDER BY b.check_in_date ASC",
                propertyId);
        String ics = buildIcalDocument("SmartStay Property #" + propertyId, bookings);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"smartstay-property-" + propertyId + ".ics\"")
                .contentType(MediaType.parseMediaType("text/calendar;charset=UTF-8"))
                .body(ics);
    }

    @PostMapping("/rooms/{roomId}/import")
    public ResponseEntity<Map<String, Object>> importExternalIcal(
            @PathVariable Long roomId,
            @RequestBody Map<String, String> body,
            HttpServletRequest request) {
        ownershipGuard.requireRoomOwnership(request, roomId);
        String icsContent = body != null ? body.getOrDefault("icsContent", "") : "";
        String sourceChannel = body != null ? body.getOrDefault("channel", "EXTERNAL_OTA") : "EXTERNAL_OTA";
        List<Map<String, String>> externalEvents = parseIcalEvents(icsContent);

        List<Map<String, Object>> existingBookings = jdbcTemplate.queryForList(
                "SELECT id, check_in_date, check_out_date, status FROM bookings " +
                "WHERE room_id = ? AND UPPER(COALESCE(status, '')) IN ('CONFIRMED', 'CHECKED_IN', 'PENDING')",
                roomId);

        List<Map<String, Object>> conflicts = new ArrayList<>();
        for (Map<String, String> ev : externalEvents) {
            LocalDate extStart = parseDateSafe(ev.get("start"));
            LocalDate extEnd = parseDateSafe(ev.get("end"));
            if (extStart == null || extEnd == null) continue;
            for (Map<String, Object> bk : existingBookings) {
                LocalDate bkStart = toLocalDate(bk.get("check_in_date"));
                LocalDate bkEnd = toLocalDate(bk.get("check_out_date"));
                if (bkStart != null && bkEnd != null && extStart.isBefore(bkEnd) && extEnd.isAfter(bkStart)) {
                    Map<String, Object> c = new LinkedHashMap<>();
                    c.put("bookingId", bk.get("id"));
                    c.put("smartStayRange", bkStart + " -> " + bkEnd);
                    c.put("externalRange", extStart + " -> " + extEnd);
                    c.put("externalSummary", ev.getOrDefault("summary", sourceChannel));
                    conflicts.add(c);
                }
            }
        }

        Map<String, Object> resp = new LinkedHashMap<>();
        resp.put("roomId", roomId);
        resp.put("channel", sourceChannel);
        resp.put("parsedExternalEvents", externalEvents.size());
        resp.put("conflictCount", conflicts.size());
        resp.put("events", externalEvents);
        resp.put("conflicts", conflicts);
        return ResponseEntity.ok(resp);
    }

    private String buildIcalDocument(String calName, List<Map<String, Object>> bookings) {
        String nowStamp = LocalDateTime.now().format(ICS_STAMP);
        StringBuilder sb = new StringBuilder();
        sb.append("BEGIN:VCALENDAR\r\n");
        sb.append("VERSION:2.0\r\n");
        sb.append("PRODID:-//SmartStay PMS//Channel Sync v1.0//VI\r\n");
        sb.append("CALSCALE:GREGORIAN\r\n");
        sb.append("METHOD:PUBLISH\r\n");
        sb.append("X-WR-CALNAME:").append(escapeIcs(calName)).append("\r\n");

        for (Map<String, Object> bk : bookings) {
            LocalDate start = toLocalDate(bk.get("check_in_date"));
            LocalDate end = toLocalDate(bk.get("check_out_date"));
            if (start == null) continue;
            if (end == null || !end.isAfter(start)) {
                end = start.plusDays(1);
            }
            String id = String.valueOf(bk.get("id"));
            String roomNum = bk.get("room_number") != null ? "P." + bk.get("room_number") : "Room";
            String status = bk.get("status") != null ? bk.get("status").toString() : "BOOKED";

            sb.append("BEGIN:VEVENT\r\n");
            sb.append("UID:smartstay-bk-").append(id).append("@smartstay.vn\r\n");
            sb.append("DTSTAMP:").append(nowStamp).append("\r\n");
            sb.append("DTSTART;VALUE=DATE:").append(start.format(ICS_DATE)).append("\r\n");
            sb.append("DTEND;VALUE=DATE:").append(end.format(ICS_DATE)).append("\r\n");
            sb.append("SUMMARY:SmartStay Reserved (BK-").append(id).append(" - ").append(escapeIcs(roomNum)).append(")\r\n");
            sb.append("STATUS:").append("CONFIRMED".equalsIgnoreCase(status) || "CHECKED_IN".equalsIgnoreCase(status) ? "CONFIRMED" : "TENTATIVE").append("\r\n");
            sb.append("END:VEVENT\r\n");
        }
        sb.append("END:VCALENDAR\r\n");
        return sb.toString();
    }

    private List<Map<String, String>> parseIcalEvents(String ics) {
        List<Map<String, String>> events = new ArrayList<>();
        if (ics == null || ics.isBlank()) return events;
        String[] lines = ics.replace("\r\n", "\n").split("\n");
        Map<String, String> current = null;
        for (String raw : lines) {
            String line = raw.trim();
            if ("BEGIN:VEVENT".equalsIgnoreCase(line)) {
                current = new LinkedHashMap<>();
            } else if ("END:VEVENT".equalsIgnoreCase(line)) {
                if (current != null && current.containsKey("start")) {
                    events.add(current);
                }
                current = null;
            } else if (current != null) {
                if (line.toUpperCase().startsWith("DTSTART")) {
                    current.put("start", extractIcsDate(line));
                } else if (line.toUpperCase().startsWith("DTEND")) {
                    current.put("end", extractIcsDate(line));
                } else if (line.toUpperCase().startsWith("SUMMARY:")) {
                    current.put("summary", line.substring(8).trim());
                } else if (line.toUpperCase().startsWith("UID:")) {
                    current.put("uid", line.substring(4).trim());
                }
            }
        }
        return events;
    }

    private String extractIcsDate(String line) {
        int idx = line.indexOf(':');
        if (idx < 0 || idx + 1 >= line.length()) return "";
        String val = line.substring(idx + 1).trim();
        if (val.length() >= 8) {
            String d = val.substring(0, 8);
            return d.substring(0, 4) + "-" + d.substring(4, 6) + "-" + d.substring(6, 8);
        }
        return val;
    }

    private LocalDate parseDateSafe(String s) {
        if (s == null || s.isBlank()) return null;
        try {
            return LocalDate.parse(s.trim().substring(0, Math.min(10, s.trim().length())));
        } catch (Exception e) {
            return null;
        }
    }

    private LocalDate toLocalDate(Object obj) {
        if (obj == null) return null;
        if (obj instanceof java.sql.Date d) return d.toLocalDate();
        if (obj instanceof java.sql.Timestamp ts) return ts.toLocalDateTime().toLocalDate();
        if (obj instanceof LocalDate ld) return ld;
        if (obj instanceof LocalDateTime ldt) return ldt.toLocalDate();
        return parseDateSafe(obj.toString());
    }

    private String escapeIcs(String s) {
        return s != null ? s.replace(",", "\\,").replace(";", "\\;").replace("\n", " ") : "";
    }
}
