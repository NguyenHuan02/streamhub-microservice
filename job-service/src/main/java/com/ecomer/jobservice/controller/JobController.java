package com.ecomer.jobservice.controller;

import com.ecomer.jobservice.dto.JobResponseDTO;
import com.ecomer.jobservice.enums.JobType;
import com.ecomer.jobservice.service.JobManagerService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/jobs")
@RequiredArgsConstructor
@Slf4j
@CrossOrigin(origins = "*")
public class JobController {

    private final JobManagerService jobManagerService;

    /**
     * Submit a Room Excel Import Batch Job (Multi-threaded & Asynchronous with Rollback)
     */
    @PostMapping(value = "/import/rooms", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<JobResponseDTO> submitRoomImportJob(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "propertyId", defaultValue = "1") Long propertyId,
            @RequestParam(value = "agentUsername", required = false, defaultValue = "host") String agentUsername,
            @RequestParam(value = "rollbackOnError", required = false, defaultValue = "true") Boolean rollbackOnError
    ) throws Exception {
        log.info("Received Room Import Job submission from Agent [{}] for Property [{}] - File: [{}]",
                agentUsername, propertyId, file.getOriginalFilename());

        JobResponseDTO response = jobManagerService.createAndSubmitJob(
                JobType.ROOM_IMPORT_EXCEL,
                agentUsername,
                propertyId,
                file,
                rollbackOnError
        );

        return ResponseEntity.accepted().body(response);
    }

    /**
     * Generic Job submission endpoint for future job types
     */
    @PostMapping(value = "/submit", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<JobResponseDTO> submitGenericJob(
            @RequestParam("jobType") JobType jobType,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "propertyId", defaultValue = "1") Long propertyId,
            @RequestParam(value = "agentUsername", required = false, defaultValue = "host") String agentUsername,
            @RequestParam(value = "rollbackOnError", required = false, defaultValue = "true") Boolean rollbackOnError
    ) throws Exception {
        JobResponseDTO response = jobManagerService.createAndSubmitJob(
                jobType,
                agentUsername,
                propertyId,
                file,
                rollbackOnError
        );

        return ResponseEntity.accepted().body(response);
    }

    /**
     * Poll real-time status and progress of a Job
     */
    @GetMapping("/{jobCode}")
    public ResponseEntity<JobResponseDTO> getJobStatus(@PathVariable String jobCode) {
        JobResponseDTO response = jobManagerService.getJobByCode(jobCode);
        return ResponseEntity.ok(response);
    }

    /**
     * Download Excel template for Room Import
     */
    @GetMapping("/template/rooms")
    public ResponseEntity<byte[]> downloadRoomTemplate() throws Exception {
        byte[] excelBytes = jobManagerService.getTemplateForJobType(JobType.ROOM_IMPORT_EXCEL);

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=SmartStay_Room_Import_Template.xlsx")
                .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(excelBytes);
    }

    /**
     * Query Job history for an Agent / Property
     */
    @GetMapping("/history")
    public ResponseEntity<List<JobResponseDTO>> getJobHistory(
            @RequestParam(value = "agentUsername", required = false) String agentUsername,
            @RequestParam(value = "propertyId", required = false) Long propertyId,
            @RequestParam(value = "jobType", required = false) String jobType,
            @RequestParam(value = "status", required = false) String status,
            @RequestParam(value = "dateFrom", required = false) String dateFrom,
            @RequestParam(value = "dateTo", required = false) String dateTo
    ) {
        List<JobResponseDTO> history = jobManagerService.getJobHistory(agentUsername, propertyId, jobType, status, dateFrom, dateTo);
        return ResponseEntity.ok(history);
    }
}
