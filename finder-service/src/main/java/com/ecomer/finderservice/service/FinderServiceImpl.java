package com.ecomer.finderservice.service;

import com.ecomer.finderservice.dto.FinderItemDTO;
import com.ecomer.finderservice.dto.FinderRequests.*;
import jakarta.annotation.PostConstruct;
import jakarta.annotation.PreDestroy;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;

import java.io.*;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.nio.file.attribute.BasicFileAttributes;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

@Service
@Slf4j
public class FinderServiceImpl implements FinderService {

    private static final long BYTES_PER_MB = 1024L * 1024L;
    private static final Pattern LOG_FILE_PATTERN = Pattern.compile("^(\\d{4}-\\d{2}-\\d{2})_(?:(\\d{2}-\\d{2}-\\d{2})_)?(\\d{1,4})(?:_(\\d{2}-\\d{2}-\\d{2}))?\\.log$");

    private static final Set<String> IMAGE_EXTS = Set.of("png", "jpg", "jpeg", "webp", "gif", "svg", "bmp", "ico");
    private static final Set<String> VIDEO_EXTS = Set.of("mp4", "mov", "webm", "avi", "mkv");
    private static final Set<String> CONFIG_EXTS = Set.of("yml", "yaml", "conf", "properties", "env", "ini", "xml", "sh");
    private static final Set<String> ARCHIVE_EXTS = Set.of("zip", "gz", "tar", "tgz", "7z", "rar");
    private static final Set<String> TEXT_LINE_COUNT_EXTS = Set.of("log", "yml", "yaml", "json", "txt", "md", "conf", "properties", "sh", "sql", "csv", "xml");

    @Value("${app.finder.base-dir:/Users/huannguyen/Documents/stay-manager-microservice/finder}")
    private String finderBaseDir;

    @Value("${app.finder.max-log-lines:10000}")
    private int maxLogLinesThreshold;

    private final RestTemplate probeRestTemplate;
    private final ExecutorService probeExecutor;

    public FinderServiceImpl() {
        SimpleClientHttpRequestFactory rf = new SimpleClientHttpRequestFactory();
        rf.setConnectTimeout(600);
        rf.setReadTimeout(900);
        this.probeRestTemplate = new RestTemplate(rf);
        this.probeExecutor = Executors.newFixedThreadPool(4, r -> {
            Thread t = new Thread(r, "FinderHealthProbe-");
            t.setDaemon(true);
            return t;
        });
    }

    @PreDestroy
    public void shutdown() {
        probeExecutor.shutdownNow();
    }

    private Path getRootPath() {
        Path root = Paths.get(finderBaseDir).toAbsolutePath().normalize();
        if (!Files.exists(root)) {
            try {
                Files.createDirectories(root);
            } catch (IOException e) {
                log.error("Failed to create finder base dir: {}", root, e);
            }
        }
        return root;
    }

    private Path resolveSafePath(String relativePath) {
        Path root = getRootPath();
        if (relativePath == null || relativePath.trim().isEmpty() || relativePath.equals("/")) {
            return root;
        }
        String clean = relativePath.startsWith("/") ? relativePath.substring(1) : relativePath;
        Path resolved = root.resolve(clean).normalize();
        if (!resolved.startsWith(root)) {
            throw new IllegalArgumentException("Invalid path traversal attempted: " + relativePath);
        }
        // Symlink containment check: prevent escaping finderBaseDir via symbolic links
        try {
            Path realRoot = root.toRealPath();
            if (Files.exists(resolved)) {
                Path realTarget = resolved.toRealPath();
                if (!realTarget.startsWith(realRoot)) {
                    throw new IllegalArgumentException("Symlink path escape attempted: " + relativePath);
                }
            } else if (resolved.getParent() != null && Files.exists(resolved.getParent())) {
                Path realParent = resolved.getParent().toRealPath();
                if (!realParent.startsWith(realRoot)) {
                    throw new IllegalArgumentException("Symlink parent escape attempted: " + relativePath);
                }
            }
        } catch (IllegalArgumentException ex) {
            throw ex;
        } catch (IOException ex) {
            throw new IllegalArgumentException("Cannot resolve safe real path: " + relativePath);
        }
        return resolved;
    }

    @PostConstruct
    public void initDefaultStructure() {
        List<String> baseDirs = List.of("/logs", "/uploads", "/backups", "/configs", "/temp", "/job-storage", "/invoices", "/documents", "/reports");
        for (String d : baseDirs) {
            try {
                Files.createDirectories(resolveSafePath(d));
            } catch (Exception ignored) {}
        }

        String today = LocalDate.now().toString();
        List<String> defaultServices = List.of(
                "frontend-app",
                "api-gateway",
                "user-management-service",
                "product-management-service",
                "notification-service",
                "payment-service",
                "job-service",
                "finder-service",
                "location-service",
                "ai-service"
        );

        for (String svc : defaultServices) {
            try {
                Path serviceDateDir = resolveSafePath(String.format("/logs/%s/%s", svc, today));
                boolean hasLogs = false;
                if (Files.exists(serviceDateDir) && Files.isDirectory(serviceDateDir)) {
                    try (Stream<Path> stream = Files.list(serviceDateDir)) {
                        hasLogs = stream.anyMatch(p -> p.getFileName().toString().endsWith(".log"));
                    }
                }
                if (!hasLogs) {
                    RotateLogRequest req = new RotateLogRequest();
                    req.setServiceKey(svc);
                    req.setDate(today);
                    FinderItemDTO chunk = rotateLogChunk(req);
                    if (chunk != null) {
                        if ("frontend-app".equals(svc)) {
                            appendInitialFrontendLogs(chunk.getPath());
                        } else {
                            appendInitialServiceLogs(svc, chunk.getPath());
                        }
                    }
                }
            } catch (Exception e) {
                log.warn("Could not auto-seed log for service: {}", svc, e);
            }
        }
    }

    private void appendInitialFrontendLogs(String logPath) {
        Path file = resolveSafePath(logPath);
        String now = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS").withZone(ZoneId.systemDefault()).format(Instant.now());
        String logs = String.format(
                "%s [INFO ] [main] [AngularPlatformCore] : Application Bootstrap initialized successfully.\n" +
                "%s [INFO ] [main] [AdminFinderComponent] : Super Admin Finder initialized. Mounting system storage volume at /logs.\n",
                now, now
        );
        try {
            Files.writeString(file, logs, StandardCharsets.UTF_8, StandardOpenOption.APPEND);
        } catch (IOException ignored) {}
    }

    private void appendInitialServiceLogs(String serviceKey, String logPath) {
        Path file = resolveSafePath(logPath);
        String now = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS").withZone(ZoneId.systemDefault()).format(Instant.now());
        String logs = String.format(
                "%s [INFO ] [main] com.smartstay.%s.Application : Centralized log volume ready for %s.\n",
                now, serviceKey.replace("-", ""), serviceKey
        );
        try {
            Files.writeString(file, logs, StandardCharsets.UTF_8, StandardOpenOption.APPEND);
        } catch (IOException ignored) {}
    }

    private String toRelativePath(Path fullPath) {
        Path root = getRootPath();
        if (fullPath.equals(root)) return "/";
        String rel = root.relativize(fullPath).toString().replace('\\', '/');
        return "/" + rel;
    }

    private String toParentRelativePath(Path fullPath) {
        Path root = getRootPath();
        Path parent = fullPath.getParent();
        if (parent == null || parent.equals(root) || !parent.startsWith(root)) return "/";
        String rel = root.relativize(parent).toString().replace('\\', '/');
        return "/" + rel;
    }

    @Override
    public List<FinderItemDTO> listItems(String path) {
        Path dirPath = resolveSafePath(path);
        if (!Files.exists(dirPath) || !Files.isDirectory(dirPath)) {
            return Collections.emptyList();
        }
        List<FinderItemDTO> result = new ArrayList<>();
        try (Stream<Path> stream = Files.list(dirPath)) {
            List<Path> paths = stream
                    .filter(p -> !".DS_Store".equals(p.getFileName().toString()))
                    .collect(Collectors.toList());
            for (Path p : paths) {
                result.add(mapPathToItem(p));
            }
        } catch (IOException e) {
            log.error("Error listing directory: {}", dirPath, e);
        }
        return result;
    }

    @Override
    public Map<String, Object> getFileContent(String path) {
        Path filePath = resolveSafePath(path);
        if (!Files.exists(filePath) || Files.isDirectory(filePath)) {
            throw new IllegalArgumentException("File not found: " + path);
        }
        try {
            long size = Files.size(filePath);
            if (size > 5 * 1024 * 1024) {
                // For large files (>5MB), automatically return the last 1000 lines cleanly instead of failing
                return tailLogFile(path, 1000);
            }
            byte[] bytes = Files.readAllBytes(filePath);
            String content = new String(bytes, StandardCharsets.UTF_8);
            int lineCount = content.isEmpty() ? 0 : content.split("\n").length;

            Map<String, Object> res = new LinkedHashMap<>();
            res.put("path", toRelativePath(filePath));
            res.put("name", filePath.getFileName().toString());
            res.put("sizeBytes", size);
            res.put("lineCount", lineCount);
            res.put("maxLinesThreshold", maxLogLinesThreshold);
            res.put("isThresholdReached", lineCount >= maxLogLinesThreshold);
            res.put("truncated", false);
            res.put("content", content);
            res.put("lastModified", Files.getLastModifiedTime(filePath).toInstant().toString());
            return res;
        } catch (IOException e) {
            log.error("Error reading file: {}", filePath, e);
            throw new RuntimeException("Error reading file content", e);
        }
    }

    @Override
    public Map<String, Object> tailLogFile(String path, int maxLines) {
        Path filePath = resolveSafePath(path);
        if (!Files.exists(filePath) || Files.isDirectory(filePath)) {
            throw new IllegalArgumentException("File not found: " + path);
        }
        int safeLines = Math.max(20, Math.min(maxLines <= 0 ? 400 : maxLines, 3000));
        Deque<String> ring = new ArrayDeque<>(safeLines + 1);
        int totalLines = 0;
        try (BufferedReader br = Files.newBufferedReader(filePath, StandardCharsets.UTF_8)) {
            String line;
            while ((line = br.readLine()) != null) {
                totalLines++;
                if (ring.size() >= safeLines) {
                    ring.pollFirst();
                }
                ring.addLast(line);
            }
            long size = Files.size(filePath);
            Map<String, Object> res = new LinkedHashMap<>();
            res.put("path", toRelativePath(filePath));
            res.put("name", filePath.getFileName().toString());
            res.put("sizeBytes", size);
            res.put("lineCount", totalLines);
            res.put("returnedLines", ring.size());
            res.put("truncated", totalLines > ring.size());
            res.put("maxLinesThreshold", maxLogLinesThreshold);
            res.put("isThresholdReached", totalLines >= maxLogLinesThreshold);
            res.put("content", String.join("\n", ring));
            res.put("lastModified", Files.getLastModifiedTime(filePath).toInstant().toString());
            return res;
        } catch (IOException e) {
            log.error("Error tailing file: {}", filePath, e);
            throw new RuntimeException("Error tailing log file", e);
        }
    }

    @Override
    public FinderItemDTO saveFile(SaveFileRequest req) {
        Path target;
        if (req.getPath() != null && !req.getPath().isBlank()) {
            target = resolveSafePath(req.getPath());
        } else {
            String parent = req.getParentPath() != null && !req.getParentPath().isBlank() ? req.getParentPath() : "/";
            String fileName = req.getFileName() != null ? req.getFileName().trim() : "";
            if (fileName.isEmpty() || fileName.contains("/") || fileName.contains("\\") || fileName.contains("..")) {
                throw new IllegalArgumentException("Tên tệp không hợp lệ.");
            }
            target = resolveSafePath(parent).resolve(fileName).normalize();
            if (!target.startsWith(getRootPath())) {
                throw new IllegalArgumentException("Đường dẫn không hợp lệ.");
            }
        }
        try {
            if (target.getParent() != null) {
                Files.createDirectories(target.getParent());
            }
            String content = req.getContent() != null ? req.getContent() : "";
            Files.writeString(target, content, StandardCharsets.UTF_8, StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
            return mapPathToItem(target);
        } catch (IOException e) {
            throw new RuntimeException("Không thể lưu tệp tin: " + e.getMessage(), e);
        }
    }

    @Override
    public FinderItemDTO uploadFile(String targetDir, MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Tệp tải lên đang rỗng.");
        }
        String origName = file.getOriginalFilename() != null ? Paths.get(file.getOriginalFilename()).getFileName().toString() : ("upload_" + System.currentTimeMillis());
        String cleanName = origName.replaceAll("[\\\\/]+", "_").trim();
        if (cleanName.isEmpty()) cleanName = "file_" + System.currentTimeMillis();

        Path dir = resolveSafePath(targetDir != null && !targetDir.isBlank() ? targetDir : "/uploads");
        try {
            Files.createDirectories(dir);
            Path dest = dir.resolve(cleanName).normalize();
            if (!dest.startsWith(getRootPath())) {
                throw new IllegalArgumentException("Đường dẫn đích không hợp lệ.");
            }
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, dest, StandardCopyOption.REPLACE_EXISTING);
            }
            return mapPathToItem(dest);
        } catch (IOException e) {
            throw new RuntimeException("Không thể tải tệp lên đĩa: " + e.getMessage(), e);
        }
    }

    @Override
    public Resource loadFileAsResource(String path) {
        Path filePath = resolveSafePath(path);
        if (!Files.exists(filePath) || Files.isDirectory(filePath)) {
            throw new IllegalArgumentException("Không tìm thấy tệp tin: " + path);
        }
        try {
            return new UrlResource(filePath.toUri());
        } catch (Exception e) {
            throw new RuntimeException("Không thể đọc tệp tin", e);
        }
    }

    @Override
    public String probeContentType(String path) {
        Path filePath = resolveSafePath(path);
        try {
            String probed = Files.probeContentType(filePath);
            if (probed != null) return probed;
        } catch (Exception ignored) {}
        String lower = filePath.getFileName().toString().toLowerCase();
        if (lower.endsWith(".png")) return "image/png";
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) return "image/jpeg";
        if (lower.endsWith(".webp")) return "image/webp";
        if (lower.endsWith(".gif")) return "image/gif";
        if (lower.endsWith(".svg")) return "image/svg+xml";
        if (lower.endsWith(".mp4")) return "video/mp4";
        if (lower.endsWith(".pdf")) return "application/pdf";
        if (lower.endsWith(".json")) return "application/json";
        if (lower.endsWith(".zip")) return "application/zip";
        return "text/plain;charset=UTF-8";
    }

    @Override
    public List<FinderItemDTO> searchItems(String query, String basePath, boolean includeContent) {
        String q = query != null ? query.trim().toLowerCase() : "";
        if (q.isEmpty()) return Collections.emptyList();

        Path startDir = resolveSafePath(basePath != null && !basePath.isBlank() ? basePath : "/");
        if (!Files.exists(startDir)) return Collections.emptyList();

        List<FinderItemDTO> matches = new ArrayList<>();
        try (Stream<Path> walk = Files.walk(startDir, 8)) {
            Iterator<Path> it = walk.iterator();
            while (it.hasNext() && matches.size() < 150) {
                Path p = it.next();
                if (p.equals(startDir) || ".DS_Store".equals(p.getFileName().toString())) continue;
                String nameLower = p.getFileName().toString().toLowerCase();
                String relLower = toRelativePath(p).toLowerCase();
                boolean matched = nameLower.contains(q) || relLower.contains(q);

                if (!matched && includeContent && Files.isRegularFile(p)) {
                    try {
                        long size = Files.size(p);
                        String ext = getExtension(nameLower);
                        if (size > 0 && size <= 2 * 1024 * 1024 && TEXT_LINE_COUNT_EXTS.contains(ext)) {
                            String txt = Files.readString(p, StandardCharsets.UTF_8);
                            if (txt.toLowerCase().contains(q)) {
                                matched = true;
                            }
                        }
                    } catch (Exception ignored) {}
                }

                if (matched) {
                    matches.add(mapPathToItem(p));
                }
            }
        } catch (IOException e) {
            log.warn("Search walk error: {}", e.getMessage());
        }
        return matches;
    }

    @Override
    public FinderItemDTO createDirectory(MkdirRequest req) {
        String parent = req.getParentPath() != null ? req.getParentPath() : "/";
        String name = req.getName() != null ? req.getName().trim() : "";
        if (name.isEmpty()) throw new IllegalArgumentException("Tên thư mục không được để trống.");
        Path parentPath = resolveSafePath(parent);
        Path newDir = parentPath.resolve(name).normalize();
        if (!newDir.startsWith(getRootPath())) throw new IllegalArgumentException("Đường dẫn không hợp lệ.");
        try {
            if (Files.exists(newDir)) throw new IllegalArgumentException("Thư mục đã tồn tại: " + name);
            Files.createDirectories(newDir);
            return mapPathToItem(newDir);
        } catch (IOException e) {
            throw new RuntimeException("Failed to create directory", e);
        }
    }

    @Override
    public FinderItemDTO rotateLogChunk(RotateLogRequest req) {
        String serviceKey = req.getServiceKey() != null ? req.getServiceKey().trim() : "general-service";
        String dateStr = req.getDate() != null && !req.getDate().trim().isEmpty() ? req.getDate().trim() : LocalDate.now().toString();
        Path dateFolder = resolveSafePath(String.format("/logs/%s/%s", serviceKey, dateStr));
        try {
            Files.createDirectories(dateFolder);
            int nextChunk = 1;
            try (Stream<Path> stream = Files.list(dateFolder)) {
                nextChunk = (int) stream.filter(p -> Files.isRegularFile(p) && p.getFileName().toString().endsWith(".log")).count() + 1;
            }
            String chunkPad = String.format("%03d", nextChunk);
            String cutTime = LocalTime.now().format(DateTimeFormatter.ofPattern("HH-mm-ss"));
            String fileName = String.format("%s_%s_%s.log", dateStr, cutTime, chunkPad);
            Path newLogFile = dateFolder.resolve(fileName);

            String readableCutTime = cutTime.replace('-', ':');
            String initialHeader = String.format(
                    "========================================================================================\n" +
                    "[SMARTSTAY CENTRALIZED LOGGING - SERVICE: %s]\n" +
                    "[LOG DATE FOLDER: %s | THỜI ĐIỂM BẮT ĐẦU CẮT LOG: %s]\n" +
                    "[CHUNK INDEX: #%s | GIỚI HẠN TỐI ĐA (LIMIT): %d DÒNG / LOG FILE]\n" +
                    "========================================================================================\n" +
                    "%s %s.000 [INFO ] [main] com.smartstay.%s.Application : [LOG-CHUNK-#%s] Khởi tạo phân đoạn log mới tại %s\n",
                    serviceKey.toUpperCase(), dateStr, readableCutTime, chunkPad, maxLogLinesThreshold,
                    dateStr, readableCutTime, serviceKey, chunkPad, readableCutTime
            );
            Files.writeString(newLogFile, initialHeader, StandardCharsets.UTF_8, StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
            return mapPathToItem(newLogFile);
        } catch (IOException e) {
            throw new RuntimeException("Failed to rotate log file", e);
        }
    }

    @Override
    public Map<String, Object> appendLog(AppendLogRequest req) {
        Path file;
        if (req.getPath() != null && !req.getPath().trim().isEmpty()) {
            file = resolveSafePath(req.getPath());
        } else if (req.getServiceKey() != null && !req.getServiceKey().trim().isEmpty()) {
            String svc = req.getServiceKey().trim();
            String today = LocalDate.now().toString();
            Path dateDir = resolveSafePath(String.format("/logs/%s/%s", svc, today));
            Path latestLog = null;
            if (Files.exists(dateDir) && Files.isDirectory(dateDir)) {
                try (Stream<Path> stream = Files.list(dateDir)) {
                    latestLog = stream.filter(p -> p.getFileName().toString().endsWith(".log"))
                            .max(Comparator.comparing(Path::getFileName)).orElse(null);
                } catch (Exception ignored) {}
            }
            if (latestLog == null) {
                RotateLogRequest rotateReq = new RotateLogRequest();
                rotateReq.setServiceKey(svc);
                rotateReq.setDate(today);
                FinderItemDTO newChunk = rotateLogChunk(rotateReq);
                latestLog = resolveSafePath(newChunk.getPath());
            }
            file = latestLog;
        } else {
            throw new IllegalArgumentException("Either path or serviceKey is required");
        }

        if (!Files.exists(file)) throw new IllegalArgumentException("Target log file not found: " + file);

        int currentLineCount = 0;
        try (Stream<String> lines = Files.lines(file)) {
            currentLineCount = (int) lines.count();
        } catch (Exception ignored) {}

        String now = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS").withZone(ZoneId.systemDefault()).format(Instant.now());
        String level = req.getLevel() != null ? req.getLevel() : "INFO";
        String thread = req.getThread() != null ? req.getThread() : "[worker-stream-1]";
        String logger = req.getLogger() != null ? req.getLogger() : "com.smartstay.telemetry";
        String message = req.getMessage() != null ? req.getMessage() : "System event logged.";
        String line = String.format("%s [%-5s] %s %s : %s\n", now, level, thread, logger, message);

        try {
            Files.writeString(file, line, StandardCharsets.UTF_8, StandardOpenOption.APPEND);
            return Map.of("success", true, "rotated", false, "lineCount", currentLineCount + 1, "line", line.trim());
        } catch (IOException e) {
            throw new RuntimeException("Failed to append log", e);
        }
    }

    @Override
    public Map<String, Object> truncateFile(String path) {
        Path file = resolveSafePath(path);
        if (!Files.exists(file) || Files.isDirectory(file)) {
            throw new IllegalArgumentException("Không tìm thấy tệp log: " + path);
        }
        try {
            long prevSize = Files.size(file);
            String now = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS").withZone(ZoneId.systemDefault()).format(Instant.now());
            String banner = String.format("%s [INFO ] [finder-admin] FinderService : Log file truncated by Super Admin (freed %d bytes).\n", now, prevSize);
            Files.writeString(file, banner, StandardCharsets.UTF_8, StandardOpenOption.TRUNCATE_EXISTING);
            return Map.of("success", true, "path", toRelativePath(file), "freedBytes", prevSize);
        } catch (IOException e) {
            throw new RuntimeException("Không thể làm sạch tệp log: " + e.getMessage(), e);
        }
    }

    @Override
    public Map<String, Object> deleteItem(String path) {
        Path target = resolveSafePath(path);
        if (target.equals(getRootPath())) throw new IllegalArgumentException("Không thể xóa thư mục gốc hệ thống.");
        if (!Files.exists(target)) throw new IllegalArgumentException("Mục không tồn tại: " + path);
        try {
            if (Files.isDirectory(target)) {
                try (Stream<Path> walk = Files.walk(target)) {
                    walk.sorted(Comparator.reverseOrder()).map(Path::toFile).forEach(File::delete);
                }
            } else {
                Files.delete(target);
            }
            return Map.of("success", true, "deletedPath", path);
        } catch (IOException e) {
            throw new RuntimeException("Failed to delete item: " + path, e);
        }
    }

    @Override
    public FinderItemDTO renameItem(RenameRequest req) {
        if (req.getPath() == null || req.getNewName() == null || req.getNewName().trim().isEmpty()) {
            throw new IllegalArgumentException("Path and newName are required");
        }
        Path target = resolveSafePath(req.getPath());
        if (target.equals(getRootPath()) || !Files.exists(target)) {
            throw new IllegalArgumentException("Invalid target path to rename");
        }
        Path newPath = target.getParent().resolve(req.getNewName().trim()).normalize();
        if (!newPath.startsWith(getRootPath())) throw new IllegalArgumentException("Invalid destination path");
        try {
            Files.move(target, newPath);
            return mapPathToItem(newPath);
        } catch (IOException e) {
            throw new RuntimeException("Failed to rename item", e);
        }
    }

    @Override
    public FinderItemDTO moveItem(PathTransferRequest req) {
        Path src = resolveSafePath(req.getSourcePath());
        Path dstDir = resolveSafePath(req.getTargetDir());
        if (!Files.exists(src) || src.equals(getRootPath())) {
            throw new IllegalArgumentException("Nguồn di chuyển không hợp lệ.");
        }
        try {
            Files.createDirectories(dstDir);
            String finalName = (req.getNewName() != null && !req.getNewName().isBlank())
                    ? req.getNewName().trim() : src.getFileName().toString();
            Path dst = dstDir.resolve(finalName).normalize();
            if (!dst.startsWith(getRootPath()) || dst.startsWith(src)) {
                throw new IllegalArgumentException("Đích di chuyển không hợp lệ.");
            }
            Files.move(src, dst, StandardCopyOption.REPLACE_EXISTING);
            return mapPathToItem(dst);
        } catch (IOException e) {
            throw new RuntimeException("Không thể di chuyển mục: " + e.getMessage(), e);
        }
    }

    @Override
    public FinderItemDTO copyItem(PathTransferRequest req) {
        Path src = resolveSafePath(req.getSourcePath());
        Path dstDir = resolveSafePath(req.getTargetDir());
        if (!Files.exists(src) || src.equals(getRootPath())) {
            throw new IllegalArgumentException("Nguồn sao chép không hợp lệ.");
        }
        try {
            Files.createDirectories(dstDir);
            String baseName = (req.getNewName() != null && !req.getNewName().isBlank())
                    ? req.getNewName().trim() : src.getFileName().toString();
            Path dst = dstDir.resolve(baseName).normalize();
            if (dst.equals(src)) {
                dst = dstDir.resolve("copy_" + System.currentTimeMillis() + "_" + baseName).normalize();
            }
            if (!dst.startsWith(getRootPath())) {
                throw new IllegalArgumentException("Đích sao chép không hợp lệ.");
            }
            if (Files.isDirectory(src)) {
                Path finalDst = dst;
                Files.walkFileTree(src, new SimpleFileVisitor<>() {
                    @Override
                    public FileVisitResult preVisitDirectory(Path dir, BasicFileAttributes attrs) throws IOException {
                        Files.createDirectories(finalDst.resolve(src.relativize(dir)));
                        return FileVisitResult.CONTINUE;
                    }
                    @Override
                    public FileVisitResult visitFile(Path file, BasicFileAttributes attrs) throws IOException {
                        Files.copy(file, finalDst.resolve(src.relativize(file)), StandardCopyOption.REPLACE_EXISTING);
                        return FileVisitResult.CONTINUE;
                    }
                });
            } else {
                Files.copy(src, dst, StandardCopyOption.REPLACE_EXISTING);
            }
            return mapPathToItem(dst);
        } catch (IOException e) {
            throw new RuntimeException("Không thể sao chép mục: " + e.getMessage(), e);
        }
    }

    @Override
    public FinderItemDTO compressItems(CompressRequest req) {
        if (req.getPaths() == null || req.getPaths().isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn ít nhất 1 tệp hoặc thư mục để nén.");
        }
        String targetDirStr = (req.getTargetDir() != null && !req.getTargetDir().isBlank()) ? req.getTargetDir() : "/backups";
        Path targetDir = resolveSafePath(targetDirStr);
        String name = (req.getArchiveName() != null && !req.getArchiveName().isBlank())
                ? req.getArchiveName().trim()
                : ("backup_" + LocalDate.now() + "_" + LocalTime.now().format(DateTimeFormatter.ofPattern("HH-mm-ss")) + ".zip");
        if (!name.toLowerCase().endsWith(".zip")) name += ".zip";

        try {
            Files.createDirectories(targetDir);
            Path zipPath = targetDir.resolve(name).normalize();
            if (!zipPath.startsWith(getRootPath())) throw new IllegalArgumentException("Đường dẫn nén không hợp lệ.");

            try (ZipOutputStream zos = new ZipOutputStream(Files.newOutputStream(zipPath))) {
                for (String rel : req.getPaths()) {
                    Path src = resolveSafePath(rel);
                    if (!Files.exists(src)) continue;
                    if (Files.isDirectory(src)) {
                        Path baseParent = src.getParent() != null ? src.getParent() : getRootPath();
                        try (Stream<Path> walk = Files.walk(src)) {
                            for (Path p : walk.filter(Files::isRegularFile).toList()) {
                                String entryName = baseParent.relativize(p).toString().replace('\\', '/');
                                zos.putNextEntry(new ZipEntry(entryName));
                                Files.copy(p, zos);
                                zos.closeEntry();
                            }
                        }
                    } else {
                        zos.putNextEntry(new ZipEntry(src.getFileName().toString()));
                        Files.copy(src, zos);
                        zos.closeEntry();
                    }
                }
            }
            return mapPathToItem(zipPath);
        } catch (IOException e) {
            throw new RuntimeException("Không thể nén tệp ZIP: " + e.getMessage(), e);
        }
    }

    @Override
    public Map<String, Object> cleanupTempDir() {
        Path tempDir = resolveSafePath("/temp");
        long deletedFiles = 0;
        long freedBytes = 0;
        if (Files.exists(tempDir) && Files.isDirectory(tempDir)) {
            try (Stream<Path> walk = Files.walk(tempDir)) {
                List<Path> entries = walk.filter(p -> !p.equals(tempDir))
                        .sorted(Comparator.reverseOrder())
                        .toList();
                for (Path p : entries) {
                    try {
                        if (Files.isRegularFile(p)) {
                            freedBytes += Files.size(p);
                            deletedFiles++;
                        }
                        Files.deleteIfExists(p);
                    } catch (Exception ignored) {}
                }
            } catch (IOException e) {
                throw new RuntimeException("Lỗi dọn thư mục /temp: " + e.getMessage(), e);
            }
        }
        return Map.of(
                "success", true,
                "deletedFiles", deletedFiles,
                "freedBytes", freedBytes,
                "message", String.format("Đã dọn sạch thư mục /temp: xóa %d tệp, giải phóng %.2f MB.", deletedFiles, freedBytes / (double) BYTES_PER_MB)
        );
    }

    @Override
    public Map<String, Object> getSystemStats() {
        Path root = getRootPath();
        File rootFile = root.toFile();
        long totalSpace = rootFile.getTotalSpace();
        long usableSpace = rootFile.getUsableSpace();
        long usedSpace = totalSpace - usableSpace;
        int diskUsagePercent = totalSpace > 0 ? (int) Math.round(((double) usedSpace / totalSpace) * 100) : 15;

        long totalFiles = 0, totalFolders = 0, totalLogs = 0, totalImages = 0, totalSizeBytes = 0;
        try (Stream<Path> walk = Files.walk(root)) {
            for (Path p : walk.collect(Collectors.toList())) {
                if (p.equals(root) || ".DS_Store".equals(p.getFileName().toString())) continue;
                if (Files.isDirectory(p)) {
                    totalFolders++;
                } else {
                    totalFiles++;
                    long s = Files.size(p);
                    totalSizeBytes += s;
                    String ext = getExtension(p.getFileName().toString().toLowerCase());
                    if ("log".equals(ext)) totalLogs++;
                    if (IMAGE_EXTS.contains(ext)) totalImages++;
                }
            }
        } catch (IOException e) {
            log.error("Error computing system stats", e);
        }

        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalFiles", totalFiles);
        stats.put("totalFolders", totalFolders);
        stats.put("totalLogs", totalLogs);
        stats.put("totalImages", totalImages);
        stats.put("totalBytes", totalSizeBytes);
        stats.put("totalDiskSpaceBytes", totalSpace);
        stats.put("usableDiskSpaceBytes", usableSpace);
        stats.put("usedDiskSpaceBytes", usedSpace);
        stats.put("diskUsagePercent", diskUsagePercent);
        stats.put("maxLinesThreshold", maxLogLinesThreshold);
        stats.put("baseDir", root.toString());
        return stats;
    }

    @Override
    public Map<String, Object> getServicesLiveHealth() {
        record SvcDef(String key, String name, int port, String ctx, String icon, String color, String swaggerUrl, String desc) {}
        List<SvcDef> defs = List.of(
                new SvcDef("api-gateway", "API Gateway (Spring Cloud)", 8080, "", "fa-network-wired", "#3b82f6", "http://localhost:8080/swagger-ui.html", "Định tuyến HTTP, CORS & RBAC Filter toàn hệ thống"),
                new SvcDef("user-management-service", "User & RBAC Service", 8081, "/api/v1", "fa-shield-halved", "#10b981", "http://localhost:8080/swagger-ui.html", "Auth JWT, RBAC Matrix, Accounts, OTP Reset & Audit Logs"),
                new SvcDef("product-management-service", "Stay & Product Core", 8082, "/api/v1", "fa-hotel", "#8b5cf6", "http://localhost:8080/swagger-ui.html", "Properties, Rooms, Bookings, Vouchers, Reviews & CMS"),
                new SvcDef("notification-service", "Notification & SSE", 8083, "/api/v1", "fa-bell", "#06b6d4", "http://localhost:8080/swagger-ui.html", "SSE Push Realtime, Cảnh báo lễ tân & Super Admin"),
                new SvcDef("payment-service", "Payment & Finance", 8084, "", "fa-credit-card", "#ec4899", "http://localhost:8084/actuator/health", "Reactive WebFlux Payments, Hoa hồng & Quyết toán"),
                new SvcDef("job-service", "Job & Resource Engine", 8085, "/api/v1", "fa-gears", "#f59e0b", "http://localhost:8085/api/v1/actuator/health", "Auto-Jobs, Excel Batch & Fleet RAM/CPU Governor"),
                new SvcDef("finder-service", "System Finder & Logs", 8086, "/api/v1", "fa-folder-tree", "#22d3ee", "http://localhost:8086/api/v1/actuator/health", "Quản lý File Volume, Live Log Tail & Backup ZIP"),
                new SvcDef("location-service", "Location & Postal Code", 8087, "/api/v1", "fa-map-location-dot", "#6366f1", "http://localhost:8080/swagger-ui.html", "Địa giới hành chính Việt Nam & Mã bưu chính"),
                new SvcDef("ai-service", "AI Concierge & LLM Engine", 8088, "/api/v1", "fa-robot", "#0ea5e9", "http://localhost:8088/api/v1/actuator/health", "Trợ lý đặt phòng AI, RAG kho phòng & Ollama/Gemini Engine")
        );

        List<CompletableFuture<Map<String, Object>>> futures = defs.stream().map(def -> CompletableFuture.supplyAsync(() -> {
            long t0 = System.currentTimeMillis();
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("key", def.key());
            item.put("name", def.name());
            item.put("port", def.port());
            item.put("icon", def.icon());
            item.put("color", def.color());
            item.put("swaggerUrl", def.swaggerUrl());
            item.put("description", def.desc());

            // Check if a live runtime log exists at /logs/{key}.log
            Path liveLog = resolveSafePath("/logs/" + def.key() + ".log");
            item.put("liveLogPath", Files.isRegularFile(liveLog) ? ("/logs/" + def.key() + ".log") : ("/logs/" + def.key()));
            item.put("hasLiveLogFile", Files.isRegularFile(liveLog));
            if (Files.isRegularFile(liveLog)) {
                try { item.put("liveLogSizeBytes", Files.size(liveLog)); } catch (Exception ignored) {}
            }

            boolean tcpOpen = isTcpPortOpen("127.0.0.1", def.port(), 400);
            item.put("online", tcpOpen);
            item.put("status", tcpOpen ? "UP" : "DOWN");

            if (tcpOpen) {
                String baseUrl = "http://127.0.0.1:" + def.port() + def.ctx();
                Double used = fetchMetric(baseUrl + "/actuator/metrics/jvm.memory.used?tag=area:heap");
                Double max = fetchMetric(baseUrl + "/actuator/metrics/jvm.memory.max?tag=area:heap");
                Double cpu = fetchMetric(baseUrl + "/actuator/metrics/process.cpu.usage");
                Double threads = fetchMetric(baseUrl + "/actuator/metrics/jvm.threads.live");
                item.put("usedHeapMb", used != null ? Math.max(1L, Math.round(used / BYTES_PER_MB)) : 0L);
                item.put("maxHeapMb", (max != null && max > 0) ? Math.round(max / BYTES_PER_MB) : 0L);
                item.put("cpuPercent", (cpu != null && cpu >= 0) ? Math.round(cpu * 1000.0) / 10.0 : 0.0);
                item.put("liveThreads", threads != null ? threads.intValue() : 0);
            } else {
                item.put("usedHeapMb", 0L);
                item.put("maxHeapMb", 0L);
                item.put("cpuPercent", 0.0);
                item.put("liveThreads", 0);
            }
            item.put("latencyMs", System.currentTimeMillis() - t0);
            return item;
        }, probeExecutor)).toList();

        List<Map<String, Object>> services = futures.stream().map(CompletableFuture::join).toList();
        long onlineCount = services.stream().filter(s -> Boolean.TRUE.equals(s.get("online"))).count();
        long totalUsedMb = services.stream().mapToLong(s -> ((Number) s.getOrDefault("usedHeapMb", 0L)).longValue()).sum();
        long totalMaxMb = services.stream().mapToLong(s -> ((Number) s.getOrDefault("maxHeapMb", 0L)).longValue()).sum();

        Map<String, Object> infra = new LinkedHashMap<>();
        infra.put("postgresOnline", isTcpPortOpen("127.0.0.1", 5432, 300));
        infra.put("redisOnline", isTcpPortOpen("127.0.0.1", 6379, 200));
        infra.put("rabbitmqOnline", isTcpPortOpen("127.0.0.1", 5672, 200));
        infra.put("frontendOnline", isTcpPortOpen("127.0.0.1", 4200, 300));

        Map<String, Object> res = new LinkedHashMap<>();
        res.put("services", services);
        res.put("onlineCount", onlineCount);
        res.put("totalCount", services.size());
        res.put("totalUsedHeapMb", totalUsedMb);
        res.put("totalMaxHeapMb", totalMaxMb);
        res.put("infra", infra);
        res.put("checkedAt", Instant.now().toString());
        return res;
    }

    private boolean isTcpPortOpen(String host, int port, int timeoutMs) {
        try (Socket socket = new Socket()) {
            socket.connect(new InetSocketAddress(host, port), timeoutMs);
            return true;
        } catch (IOException e) {
            return false;
        }
    }

    @SuppressWarnings("unchecked")
    private Double fetchMetric(String url) {
        try {
            Map<String, Object> resp = probeRestTemplate.getForObject(url, Map.class);
            if (resp != null && resp.get("measurements") instanceof List<?> list && !list.isEmpty()) {
                Object first = list.get(0);
                if (first instanceof Map<?, ?> m && m.get("value") instanceof Number n) {
                    return n.doubleValue();
                }
            }
        } catch (Exception ignored) {}
        return null;
    }

    private String getExtension(String lowerName) {
        int dotIdx = lowerName.lastIndexOf('.');
        return (dotIdx > 0 && dotIdx < lowerName.length() - 1) ? lowerName.substring(dotIdx + 1) : "";
    }

    private FinderItemDTO mapPathToItem(Path p) {
        boolean isDir = Files.isDirectory(p);
        String name = p.getFileName().toString();
        String relPath = toRelativePath(p);
        String parentRel = toParentRelativePath(p);
        long size = 0;
        int lineCount = 0;
        String ext = "";

        if (!isDir) {
            try {
                size = Files.size(p);
                ext = getExtension(name.toLowerCase());
                if (size <= 5 * 1024 * 1024 && TEXT_LINE_COUNT_EXTS.contains(ext)) {
                    try (Stream<String> lines = Files.lines(p, StandardCharsets.UTF_8)) {
                        lineCount = (int) lines.count();
                    } catch (Exception ignored) {}
                }
            } catch (IOException ignored) {}
        }

        String itemType = "file";
        if (isDir) {
            itemType = "folder";
        } else if ("log".equals(ext)) {
            itemType = "log";
        } else if (IMAGE_EXTS.contains(ext)) {
            itemType = "image";
        } else if (VIDEO_EXTS.contains(ext)) {
            itemType = "video";
        } else if (CONFIG_EXTS.contains(ext)) {
            itemType = "config";
        } else if (ARCHIVE_EXTS.contains(ext)) {
            itemType = "archive";
        } else if ("json".equals(ext)) {
            itemType = "json";
        }

        String lastModified = Instant.now().toString();
        try {
            lastModified = Files.getLastModifiedTime(p).toInstant().toString();
        } catch (IOException ignored) {}

        String serviceKey = null, logDate = null, cutTime = null;
        Integer chunkIndex = null;

        if ("log".equals(itemType) || parentRel.startsWith("/logs")) {
            String[] segments = relPath.split("/");
            if (segments.length >= 3 && "logs".equals(segments[1])) {
                serviceKey = segments[2].replace(".log", "");
            }
            if (segments.length >= 4 && !isDir) {
                logDate = segments[3];
            }
            Matcher matcher = LOG_FILE_PATTERN.matcher(name);
            if (matcher.matches()) {
                if (logDate == null) logDate = matcher.group(1);
                if (matcher.group(2) != null) {
                    cutTime = matcher.group(2).replace('-', ':');
                    try { chunkIndex = Integer.parseInt(matcher.group(3)); } catch (Exception ignored) {}
                } else {
                    try { chunkIndex = Integer.parseInt(matcher.group(3)); } catch (Exception ignored) {}
                    if (matcher.group(4) != null) cutTime = matcher.group(4).replace('-', ':');
                }
            }
            if (cutTime == null && !isDir) {
                try {
                    cutTime = DateTimeFormatter.ofPattern("HH:mm:ss").withZone(ZoneId.systemDefault()).format(Instant.parse(lastModified));
                } catch (Exception ignored) {}
            }
        }

        return FinderItemDTO.builder()
                .id("fi_" + Math.abs(relPath.hashCode()))
                .name(name)
                .path(relPath)
                .parentPath(parentRel)
                .type(itemType)
                .sizeBytes(size)
                .lineCount(lineCount)
                .maxLinesThreshold(maxLogLinesThreshold)
                .isThresholdReached(lineCount >= maxLogLinesThreshold)
                .lastModified(lastModified)
                .extension(ext)
                .isSystem(parentRel.equals("/") && isDir)
                .serviceKey(serviceKey)
                .logDate(logDate)
                .chunkIndex(chunkIndex)
                .cutTimestamp(cutTime)
                .build();
    }
}
