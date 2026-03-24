package com.pharmacy.admin.repository;

import com.pharmacy.admin.entity.InventoryBatch;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.util.List;

@Repository
public interface InventoryBatchRepository
        extends JpaRepository<InventoryBatch, Long> {

    List<InventoryBatch> findByMedicineId(Long medicineId);

    // Find batches expiring within 30 days
    List<InventoryBatch> findByExpiryDateBefore(LocalDate date);
}