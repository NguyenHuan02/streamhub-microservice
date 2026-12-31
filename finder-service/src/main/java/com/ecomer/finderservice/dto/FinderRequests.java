package com.ecomer.finderservice.dto;

import lombok.Data;
import java.util.List;

public class FinderRequests {

    @Data
    public static class MkdirRequest {
        private String parentPath;
        private String name;
    }

    @Data
    public static class RotateLogRequest {
        private String serviceKey;
        private String date;
    }

    @Data
    public static class AppendLogRequest {
        private String path;
        private String serviceKey;
        private String level;
        private String thread;
        private String logger;
        private String message;
    }

    @Data
    public static class RenameRequest {
        private String path;
        private String newName;
    }

    @Data
    public static class SaveFileRequest {
        private String path;
        private String parentPath;
        private String fileName;
        private String content;
    }

    @Data
    public static class PathTransferRequest {
        private String sourcePath;
        private String targetDir;
        private String newName;
    }

    @Data
    public static class CompressRequest {
        private List<String> paths;
        private String archiveName;
        private String targetDir;
    }

    @Data
    public static class TruncateRequest {
        private String path;
    }
}
