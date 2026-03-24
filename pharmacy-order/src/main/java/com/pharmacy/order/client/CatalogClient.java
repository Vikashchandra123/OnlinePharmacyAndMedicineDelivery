package com.pharmacy.order.client;

import com.pharmacy.order.dto.MedicineInfoDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "catalog-service", url = "http://localhost:8082")
public interface CatalogClient {

    @GetMapping("/api/catalog/medicines/{id}")
    MedicineInfoDTO getMedicineById(@PathVariable("id") Long id);
}
