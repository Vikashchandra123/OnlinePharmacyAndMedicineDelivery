package com.example.demo.contoller;

import com.example.demo.dto.PrescriptionResponseDTO;
import com.example.demo.security.JwtUtil;
import com.example.demo.service.PrescriptionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/api/catalog/prescriptions")
public class PrescriptionController {

    @Autowired
    private PrescriptionService prescriptionService;

    @Autowired
    private JwtUtil jwtUtil;

    @PostMapping("/upload")
    public ResponseEntity<PrescriptionResponseDTO> uploadPrescription(
            @RequestParam("file") MultipartFile file,
            @RequestHeader("Authorization") String authHeader) throws IOException {

        String token = authHeader.substring(7);
        String email = jwtUtil.extractUsername(token);
        // Use email hashcode as unique userId
        Long userId = (long) Math.abs(email.hashCode());

        return ResponseEntity.ok(
            prescriptionService.uploadPrescription(file, userId));
    }

    @GetMapping("/{id}")
    public ResponseEntity<PrescriptionResponseDTO> getById(
            @PathVariable Long id) {
        return ResponseEntity.ok(
            prescriptionService.getPrescriptionById(id));
    }

    @GetMapping("/my")
    public ResponseEntity<List<PrescriptionResponseDTO>> getMyPrescriptions(
            @RequestHeader("Authorization") String authHeader) {
        String token = authHeader.substring(7);
        String email = jwtUtil.extractUsername(token);
        Long userId = (long) Math.abs(email.hashCode());
        return ResponseEntity.ok(
            prescriptionService.getMyPrescriptions(userId));
    }
}