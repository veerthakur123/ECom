package com.ecom.crud.repository;

import com.ecom.crud.model.Address;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AddressRepository extends JpaRepository<Address, Long> {
    
    List<Address> findByUserId(Long userId);
    
    Page<Address> findByUserId(Long userId, Pageable pageable);
    
    Optional<Address> findByUserIdAndIsDefaultShipping(Long userId, boolean isDefault);
    
    Optional<Address> findByUserIdAndIsDefaultBilling(Long userId, boolean isDefault);
}
