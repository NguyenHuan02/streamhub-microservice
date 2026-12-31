package com.ecomer.finderservice.controller;

import com.ecomer.finderservice.dto.FinderItemDTO;
import com.ecomer.finderservice.dto.FinderRequests.*;
import com.ecomer.finderservice.service.FinderService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/finder")
@RequiredArgsConstructor
@CrossOrigin(origins = "*", allowedHeaders = "*")
@Slf4j
public class FinderController {

    private final FinderService finderService;

    @GetMapping("/items")
    public ResponseEntity<List<FinderItemDTO>> listItems(@RequestParam(required = false, defaultValue = "/") String path) {
        return ResponseEntity.ok(finderService.listItems(path));
    }

    @GetMapping("/search")
    public ResponseEntity<List<FinderItemDTO>> searchItems(
            @RequestParam String q,
            @RequestParam(required = false, defaultValue = "/") String path,
            @RequestParam(required = false, defaultValue = "false") boolean includeContent) {
        return ResponseEntity.ok(finderService.searchItems(q, path, includeContent));
    }

    @GetMapping("/file-content")
    public ResponseEntity<Map<String, Object>> getFileContent(@RequestParam String path) {
        try {
            return ResponseEntity.ok(finderService.getFileContent(path));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/tail")
    public ResponseEntity<Map<String, Object>> tailLogFile(
            @RequestParam String path,
            @RequestParam(required = false, defaultValue = "400") int lines) {
        try {
            return ResponseEntity.ok(finderService.tailLogFile(path, lines));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        } catch (Exception e) {
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/raw")
    public ResponseEntity<Resource> streamRawFile(@RequestParam String path) {
        try {
            Resource res = finderService.loadFileAsResource(path);
            String ct = finderService.probeContentType(path);
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(ct))
                    .body(res);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @GetMapping("/download")
    public ResponseEntity<Resource> downloadFile(@RequestParam String path) {
        try {
            Resource res = finderService.loadFileAsResource(path);
            String ct = finderService.probeContentType(path);
            String filename = res.getFilename() != null ? res.getFilename() : "download";
            String encoded = URLEncoder.encode(filename, StandardCharsets.UTF_8).replace("+", "%20");
            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename*=UTF-8''" + encoded)
                    .contentType(MediaType.parseMediaType(ct))
                    .body(res);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @PostMapping("/save-file")
    public ResponseEntity<?> saveFile(@RequestBody SaveFileRequest req) {
        try {
            return ResponseEntity.ok(finderService.saveFile(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadFile(
            @RequestParam(required = false, defaultValue = "/uploads") String targetDir,
            @RequestParam("file") MultipartFile file) {
        try {
            return ResponseEntity.ok(finderService.uploadFile(targetDir, file));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/mkdir")
    public ResponseEntity<?> createDirectory(@RequestBody MkdirRequest req) {
        try {
            return ResponseEntity.ok(finderService.createDirectory(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/rotate-log")
    public ResponseEntity<?> rotateLogChunk(@RequestBody RotateLogRequest req) {
        return ResponseEntity.ok(finderService.rotateLogChunk(req));
    }

    @PostMapping("/append-log")
    public ResponseEntity<Map<String, Object>> appendLog(@RequestBody AppendLogRequest req) {
        try {
            return ResponseEntity.ok(finderService.appendLog(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PostMapping("/truncate")
    public ResponseEntity<?> truncateFile(@RequestBody TruncateRequest req) {
        try {
            return ResponseEntity.ok(finderService.truncateFile(req.getPath()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @DeleteMapping("/delete")
    public ResponseEntity<Map<String, Object>> deleteItem(@RequestParam String path) {
        try {
            return ResponseEntity.ok(finderService.deleteItem(path));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/rename")
    public ResponseEntity<?> renameItem(@RequestBody RenameRequest req) {
        try {
            return ResponseEntity.ok(finderService.renameItem(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/move")
    public ResponseEntity<?> moveItem(@RequestBody PathTransferRequest req) {
        try {
            return ResponseEntity.ok(finderService.moveItem(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/copy")
    public ResponseEntity<?> copyItem(@RequestBody PathTransferRequest req) {
        try {
            return ResponseEntity.ok(finderService.copyItem(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/compress")
    public ResponseEntity<?> compressItems(@RequestBody CompressRequest req) {
        try {
            return ResponseEntity.ok(finderService.compressItems(req));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("message", e.getMessage()));
        }
    }

    @PostMapping("/cleanup-temp")
    public ResponseEntity<Map<String, Object>> cleanupTempDir() {
        return ResponseEntity.ok(finderService.cleanupTempDir());
    }

    @GetMapping("/system-stats")
    public ResponseEntity<Map<String, Object>> getSystemStats() {
        return ResponseEntity.ok(finderService.getSystemStats());
    }

    @GetMapping("/services-health")
    public ResponseEntity<Map<String, Object>> getServicesLiveHealth() {
        return ResponseEntity.ok(finderService.getServicesLiveHealth());
    }
}
