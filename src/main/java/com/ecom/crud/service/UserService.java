package com.ecom.crud.service;

import com.ecom.crud.model.Order;
import com.ecom.crud.model.Role;
import com.ecom.crud.model.User;
import com.ecom.crud.model.UserActivity;
import com.ecom.crud.model.Address;
import com.ecom.crud.repository.AddressRepository;
import com.ecom.crud.repository.OrderRepository;
import com.ecom.crud.repository.RoleRepository;
import com.ecom.crud.repository.UserActivityRepository;
import com.ecom.crud.repository.UserRepository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final OrderRepository orderRepository;
    private final AddressRepository addressRepository;
    private final UserActivityRepository userActivityRepository;

    public UserService(
            UserRepository userRepository, 
            RoleRepository roleRepository, 
            PasswordEncoder passwordEncoder, 
            OrderRepository orderRepository,
            AddressRepository addressRepository,
            UserActivityRepository userActivityRepository) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
        this.orderRepository = orderRepository;
        this.addressRepository = addressRepository;
        this.userActivityRepository = userActivityRepository;
    }

    public List<User> findAllUsers() {
        return userRepository.findAll();
    }

    public Optional<User> findUserById(Long id) {
        return userRepository.findById(id);
    }

    public Optional<User> findUserByUsername(String username) {
        return userRepository.findByUsername(username);
    }

    public Optional<User> findUserByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    @Transactional
    public User registerUser(User user, boolean isAdmin) {
        // Encode password
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        
        // Add USER role by default
        Role userRole = roleRepository.findByName("ROLE_USER")
                .orElseGet(() -> {
                    Role newRole = new Role("ROLE_USER");
                    return roleRepository.save(newRole);
                });
        user.addRole(userRole);
        
        // Add ADMIN role if needed
        if (isAdmin) {
            Role adminRole = roleRepository.findByName("ROLE_ADMIN")
                    .orElseGet(() -> {
                        Role newRole = new Role("ROLE_ADMIN");
                        return roleRepository.save(newRole);
                    });
            user.addRole(adminRole);
        }
        
        return userRepository.save(user);
    }

    public boolean existsByUsername(String username) {
        return userRepository.existsByUsername(username);
    }

    public boolean existsByEmail(String email) {
        return userRepository.existsByEmail(email);
    }
    
    @Transactional
    public User saveUser(User user) {
        return userRepository.save(user);
    }
    
    @Transactional
    public User registerUserWithRoles(User user, String[] roleNames) {
        // Encode password
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        
        // Add specified roles
        for (String roleName : roleNames) {
            roleRepository.findByName(roleName)
                    .ifPresent(user::addRole);
        }
        
        // Ensure user has at least ROLE_USER
        if (user.getRoles().isEmpty()) {
            roleRepository.findByName("ROLE_USER")
                    .ifPresent(user::addRole);
        }
        
        return userRepository.save(user);
    }
    
    public boolean existsById(Long id) {
        return userRepository.existsById(id);
    }
    
    @Transactional
    public void deleteUser(Long id) {
        userRepository.deleteById(id);
    }
    
    public Page<User> findAllUsers(Pageable pageable) {
        return userRepository.findAll(pageable);
    }
    
    public Page<User> findUsersByNameOrEmail(String query, Pageable pageable) {
        return userRepository.findByFirstNameContainingOrLastNameContainingOrEmailContainingIgnoreCase(query, query, query, pageable);
    }
    
    public Page<User> findUsersByRole(String roleName, Pageable pageable) {
        return userRepository.findByRolesName(roleName, pageable);
    }
    
    public Page<User> findUsersByStatus(boolean enabled, Pageable pageable) {
        return userRepository.findByEnabled(enabled, pageable);
    }
    
    public Page<User> findUsersByRoleAndStatus(String roleName, boolean enabled, Pageable pageable) {
        return userRepository.findByRolesNameAndEnabled(roleName, enabled, pageable);
    }
    
    public List<Order> getUserOrders(Long userId) {
        Optional<User> user = userRepository.findById(userId);
        if (user.isPresent() && user.get().getOrders() != null) {
            return new ArrayList<>(user.get().getOrders());
        }
        return Collections.emptyList();
    }
    
    public Page<Order> getUserOrders(Long userId, Pageable pageable) {
        return orderRepository.findByUserId(userId, pageable);
    }
    
    public Address getUserDefaultAddress(Long userId) {
        return addressRepository.findByUserIdAndIsDefaultShipping(userId, true).orElse(null);
    }
    
    public Address getUserDefaultBillingAddress(Long userId) {
        return addressRepository.findByUserIdAndIsDefaultBilling(userId, true).orElse(null);
    }
    
    public List<UserActivity> getUserActivity(Long userId) {
        return userActivityRepository.findByUserId(userId);
    }
}
