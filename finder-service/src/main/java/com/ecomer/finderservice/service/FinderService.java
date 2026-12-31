package com.ecomer.finderservice.service;

import com.ecomer.finderservice.dto.FinderItemDTO;
import com.ecomer.finderservice.dto.FinderRequests.*;
import org.springframework.core.io.Resource;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

public interface FinderService {
    List<FinderItemDTO> listItems(String path);
    Map<String, Object> getFileContent(String path);
    Map<String, Object> tailLogFile(String path, int maxLines);
    FinderItemDTO saveFile(SaveFileRequest req);
    FinderItemDTO uploadFile(String targetDir, MultipartFile file);
    Resource loadFileAsResource(String path);
    String probeContentType(String path);
    List<FinderItemDTO> searchItems(String query, String basePath, boolean includeContent);
    FinderItemDTO createDirectory(MkdirRequest req);
    FinderItemDTO rotateLogChunk(RotateLogRequest req);
    Map<String, Object> appendLog(AppendLogRequest req);
    Map<String, Object> truncateFile(String path);
    Map<String, Object> deleteItem(String path);
    FinderItemDTO renameItem(RenameRequest req);
    FinderItemDTO moveItem(PathTransferRequest req);
    FinderItemDTO copyItem(PathTransferRequest req);
    FinderItemDTO compressItems(CompressRequest req);
    Map<String, Object> cleanupTempDir();
    Map<String, Object> getSystemStats();
    Map<String, Object> getServicesLiveHealth();
}
