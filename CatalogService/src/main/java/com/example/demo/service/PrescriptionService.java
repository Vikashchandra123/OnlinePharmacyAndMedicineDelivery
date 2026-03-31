package com.example.demo.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.example.demo.dto.PrescriptionResponseDTO;
import com.example.demo.entitty.Prescription;
import com.example.demo.enums.PrescriptionStatus;
import com.example.demo.repository.PrescriptionRepository;

import java.io.IOException;
import java.nio.file.*;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class PrescriptionService {

    @Autowired
    private PrescriptionRepository prescriptionRepository;

    @Value("${file.upload-dir}")
    private String uploadDir;

    public PrescriptionResponseDTO uploadPrescription(MultipartFile file,
                                                       Long userId) throws IOException {
        // Validate file type
        String contentType = file.getContentType();
        if (contentType == null ||
            (!contentType.equals("image/jpeg") &&
             !contentType.equals("image/png") &&
             !contentType.equals("application/pdf"))) {
            throw new RuntimeException("Only JPG, PNG, and PDF files are allowed");
        }

        // Create upload directory if not exists
        Path uploadPath = Paths.get(uploadDir);
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }

        // Save file with unique name
        String uniqueFileName = UUID.randomUUID() + "_" + file.getOriginalFilename();
        Path filePath = uploadPath.resolve(uniqueFileName);
        Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

        // Create prescription — no builder, use new + setters
        Prescription prescription = new Prescription();
        prescription.setUserId(userId);
        prescription.setFileUrl(filePath.toString());
        prescription.setFileName(file.getOriginalFilename());
        prescription.setFileType(contentType);
        prescription.setStatus(PrescriptionStatus.PENDING);

        return mapToDTO(prescriptionRepository.save(prescription));
    }

    public PrescriptionResponseDTO getPrescriptionById(Long id) {
        Prescription p = prescriptionRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Prescription not found: " + id));
        return mapToDTO(p);
    }

    public PrescriptionResponseDTO getPrescriptionByOrderId(Long orderId) {
        Prescription prescription = prescriptionRepository.findByOrderId(orderId)
            .orElseThrow(() -> new RuntimeException(
                "Prescription not found for order: " + orderId));
        return mapToDTO(prescription);
    }

    public PrescriptionResponseDTO assignOrder(Long prescriptionId, Long orderId) {
        Prescription prescription = prescriptionRepository.findById(prescriptionId)
            .orElseThrow(() -> new RuntimeException(
                "Prescription not found: " + prescriptionId));

        prescription.setOrderId(orderId);
        return mapToDTO(prescriptionRepository.save(prescription));
    }

    public List<PrescriptionResponseDTO> getMyPrescriptions(Long userId) {
        return prescriptionRepository.findByUserId(userId)
                .stream().map(this::mapToDTO).collect(Collectors.toList());
    }

    private PrescriptionResponseDTO mapToDTO(Prescription p) {
        // No builder — use new + setters
        PrescriptionResponseDTO dto = new PrescriptionResponseDTO();
        dto.setId(p.getId());
        dto.setUserId(p.getUserId());
        dto.setOrderId(p.getOrderId());
        dto.setFileName(p.getFileName());
        dto.setFileUrl(p.getFileUrl());
        dto.setFileType(p.getFileType());
        dto.setStatus(p.getStatus());
        dto.setUploadedAt(p.getUploadedAt());
        dto.setReviewedAt(p.getReviewedAt());
        dto.setReviewNote(p.getReviewNote());
        return dto;
    }
}
