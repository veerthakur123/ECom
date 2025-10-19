package com.ecom.crud.repository;

import com.ecom.crud.model.Product;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    Page<Product> findByStockQuantityLessThan(int quantity, Pageable pageable);
    List<Product> findByStockQuantityLessThan(int quantity);
}
