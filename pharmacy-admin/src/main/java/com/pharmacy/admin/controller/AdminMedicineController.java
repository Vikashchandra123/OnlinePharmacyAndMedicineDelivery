package com.pharmacy.admin.controller;

import com.pharmacy.admin.dto.BatchRequest;
import com.pharmacy.admin.dto.MedicineRequest;
import com.pharmacy.admin.entity.*;
import com.pharmacy.admin.service.AdminMedicineService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/medicines")
@PreAuthorize("hasRole('ADMIN')")
public class AdminMedicineController {

    @Autowired
    private AdminMedicineService adminMedicineService;

    @GetMapping
    public ResponseEntity<List<Medicine>> getAllMedicines() {
        return ResponseEntity.ok(adminMedicineService.getAllMedicines());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Medicine> getMedicineById(@PathVariable Long id) {
        return ResponseEntity.ok(adminMedicineService.getMedicineById(id));
    }

    @PostMapping
    public ResponseEntity<Medicine> createMedicine(
            @RequestBody MedicineRequest request) {
        return ResponseEntity.ok(adminMedicineService.createMedicine(request));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Medicine> updateMedicine(
            @PathVariable Long id,
            @RequestBody MedicineRequest request) {
        return ResponseEntity.ok(
            adminMedicineService.updateMedicine(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<String> deleteMedicine(@PathVariable Long id) {
        adminMedicineService.deleteMedicine(id);
        return ResponseEntity.ok("Medicine deactivated");
    }

    @PostMapping("/{id}/batches")
    public ResponseEntity<InventoryBatch> addBatch(
            @PathVariable Long id,
            @RequestBody BatchRequest request) {
        return ResponseEntity.ok(
            adminMedicineService.addBatch(id, request));
    }

    @GetMapping("/{id}/batches")
    public ResponseEntity<List<InventoryBatch>> getBatches(
            @PathVariable Long id) {
        return ResponseEntity.ok(adminMedicineService.getBatches(id));
    }
}