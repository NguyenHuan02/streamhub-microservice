package com.streamhub.payment.exception;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import reactor.core.publisher.Mono;

import java.time.LocalDateTime;
import java.util.Map;

@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(IllegalArgumentException.class)
    public Mono<ResponseEntity<Map<String, Object>>> handleBadRequest(IllegalArgumentException ex) {
        log.warn("Payment/Finance validation error (transaction rolled back): {}", ex.getMessage());
        return Mono.just(ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "status", HttpStatus.BAD_REQUEST.value(),
                "error", "Bad Request",
                "message", ex.getMessage() != null ? ex.getMessage() : "Dữ liệu không hợp lệ",
                "rolledBack", true,
                "timestamp", LocalDateTime.now().toString()
        )));
    }

    @ExceptionHandler(Throwable.class)
    public Mono<ResponseEntity<Map<String, Object>>> handleGeneral(Throwable ex) {
        log.error("Payment/Finance unhandled error (transaction rolled back): {}", ex.getMessage(), ex);
        return Mono.just(ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(
                "status", HttpStatus.INTERNAL_SERVER_ERROR.value(),
                "error", "Internal Server Error",
                "message", ex.getMessage() != null ? ex.getMessage() : "Lỗi hệ thống — giao dịch đã được rollback an toàn",
                "rolledBack", true,
                "timestamp", LocalDateTime.now().toString()
        )));
    }
}
