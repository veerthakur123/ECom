package com.ecom.crud.repository;

import com.ecom.crud.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByUsername(String username);
    Optional<User> findByEmail(String email);
    boolean existsByUsername(String username);
    boolean existsByEmail(String email);
    
    // Additional methods for admin panel
    Page<User> findAll(Pageable pageable);
    Page<User> findByFirstNameContainingOrLastNameContainingOrEmailContainingIgnoreCase(
            String firstName, String lastName, String email, Pageable pageable);
    Page<User> findByEnabled(boolean enabled, Pageable pageable);
    Page<User> findByRolesName(String roleName, Pageable pageable);
    Page<User> findByRolesNameAndEnabled(String roleName, boolean enabled, Pageable pageable);
}
