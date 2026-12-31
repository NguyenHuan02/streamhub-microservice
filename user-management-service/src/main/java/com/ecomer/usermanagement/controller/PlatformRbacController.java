package com.ecomer.usermanagement.controller;

import com.ecomer.usermanagement.dto.PlatformRoleConfigDTO;
import com.ecomer.usermanagement.service.PlatformRbacService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/platform-rbac")
@RequiredArgsConstructor
@Slf4j
public class PlatformRbacController {

    private final PlatformRbacService platformRbacService;

    @GetMapping
    public ResponseEntity<List<PlatformRoleConfigDTO>> getAllPlatformRoles() {
        return ResponseEntity.ok(platformRbacService.getAllRoles());
    }

    @PostMapping
    public ResponseEntity<PlatformRoleConfigDTO> savePlatformRole(@RequestBody PlatformRoleConfigDTO dto) {
        return ResponseEntity.ok(platformRbacService.saveOrUpdateRole(dto));
    }

    @DeleteMapping("/{roleCode}")
    public ResponseEntity<Void> deletePlatformRole(@PathVariable String roleCode) {
        platformRbacService.deleteRole(roleCode);
        return ResponseEntity.noContent().build();
    }
}
