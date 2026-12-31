package com.streamhub.payment.controller;

import com.streamhub.payment.dto.PaymentRequest;
import com.streamhub.payment.dto.PaymentResponse;
import com.streamhub.payment.service.PaymentService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Mono;

@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @PostMapping
    public Mono<ResponseEntity<PaymentResponse>> createPayment(@RequestBody PaymentRequest request) {
        return paymentService.processPayment(request)
                .map(response -> ResponseEntity.status(HttpStatus.ACCEPTED).body(response));
    }

    @GetMapping("/{transactionId}")
    public Mono<ResponseEntity<PaymentResponse>> getPaymentStatus(@PathVariable String transactionId) {
        return paymentService.getPaymentStatus(transactionId)
                .map(ResponseEntity::ok)
                .defaultIfEmpty(ResponseEntity.notFound().build());
    }
}
