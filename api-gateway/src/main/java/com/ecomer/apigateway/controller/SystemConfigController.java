package com.ecomer.apigateway.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import reactor.core.publisher.Mono;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/system")
@CrossOrigin(origins = "*", allowedHeaders = "*")
public class SystemConfigController {

    @Value("${app.security.anti-debug.enabled:false}")
    private boolean antiDebugEnabled;

    @Value("${app.security.anti-debug.block-shortcuts:true}")
    private boolean blockShortcuts;

    @Value("${app.security.anti-debug.disable-console:true}")
    private boolean disableConsole;

    @Value("${app.security.anti-debug.freeze-debugger:true}")
    private boolean freezeDebugger;

    @Value("${app.security.anti-debug.debugger-interval-ms:200}")
    private int debuggerIntervalMs;

    @GetMapping("/client-config")
    public Mono<ResponseEntity<Map<String, Object>>> getClientConfig() {
        Map<String, Object> config = new HashMap<>();
        config.put("antiDebugEnabled", antiDebugEnabled);
        config.put("blockShortcuts", blockShortcuts);
        config.put("disableConsole", disableConsole);
        config.put("freezeDebugger", freezeDebugger);
        config.put("debuggerIntervalMs", debuggerIntervalMs);
        return Mono.just(ResponseEntity.ok(config));
    }
}
