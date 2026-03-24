package com.pharmacy.admin.controller;

import com.pharmacy.admin.entity.Category;
import com.pharmacy.admin.service.AdminMedicineService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/categories")
@PreAuthorize("hasRole('ADMIN')")
public class AdminCategoryController {

    @Autowired
    private AdminMedicineService adminMedicineService;

    @GetMapping
    public ResponseEntity<List<Category>> getAllCategories() {
        return ResponseEntity.ok(adminMedicineService.getAllCategories());
    }

    @PostMapping
    public ResponseEntity<Category> createCategory(
            @RequestBody Category request) {
        return ResponseEntity.ok(
            adminMedicineService.createCategory(request));
    }
}