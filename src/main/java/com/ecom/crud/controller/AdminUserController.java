package com.ecom.crud.controller;

import com.ecom.crud.model.Role;
import com.ecom.crud.model.User;
import com.ecom.crud.service.RoleService;
import com.ecom.crud.service.UserService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.*;

@Controller
@RequestMapping("/admin/users")
public class AdminUserController {

    private final UserService userService;
    private final RoleService roleService;
    private final PasswordEncoder passwordEncoder;

    public AdminUserController(UserService userService, RoleService roleService, PasswordEncoder passwordEncoder) {
        this.userService = userService;
        this.roleService = roleService;
        this.passwordEncoder = passwordEncoder;
    }

    @GetMapping
    public String listUsers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String role,
            @RequestParam(required = false) String status,
            Model model) {
        
        Pageable pageable = PageRequest.of(page, size, Sort.by("id").descending());
        
        Page<User> usersPage;
        if (query != null && !query.isEmpty()) {
            usersPage = userService.findUsersByNameOrEmail(query, pageable);
        } else if (role != null && !role.isEmpty() && status != null && !status.isEmpty()) {
            boolean isEnabled = Boolean.parseBoolean(status);
            usersPage = userService.findUsersByRoleAndStatus(role, isEnabled, pageable);
        } else if (role != null && !role.isEmpty()) {
            usersPage = userService.findUsersByRole(role, pageable);
        } else if (status != null && !status.isEmpty()) {
            boolean isEnabled = Boolean.parseBoolean(status);
            usersPage = userService.findUsersByStatus(isEnabled, pageable);
        } else {
            usersPage = userService.findAllUsers(pageable);
        }
        
        // Get current logged in user ID
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String currentUsername = auth.getName();
        Optional<User> currentUserOpt = userService.findUserByEmail(currentUsername);
        Long currentUserId = currentUserOpt.map(User::getId).orElse(null);
        
        model.addAttribute("users", usersPage.getContent());
        model.addAttribute("currentPage", usersPage.getNumber());
        model.addAttribute("totalPages", usersPage.getTotalPages());
        model.addAttribute("size", size);
        model.addAttribute("currentUserId", currentUserId);
        
        return "admin/users";
    }
    
    @GetMapping("/{id}")
    public String viewUserDetails(@PathVariable Long id, Model model) {
        User user = userService.findUserById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        model.addAttribute("user", user);
        model.addAttribute("userOrders", userService.getUserOrders(id));
        model.addAttribute("userAddress", userService.getUserDefaultAddress(id));
        model.addAttribute("userBillingAddress", userService.getUserDefaultBillingAddress(id));
        model.addAttribute("userActivity", userService.getUserActivity(id));
        
        return "admin/user-detail";
    }
    
    @GetMapping("/{id}/orders")
    public String viewUserOrders(
            @PathVariable Long id, 
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            Model model) {
        
        User user = userService.findUserById(id)
                .orElseThrow(() -> new RuntimeException("User not found"));
        
        Pageable pageable = PageRequest.of(page, size, Sort.by("orderDate").descending());
        model.addAttribute("user", user);
        model.addAttribute("orders", userService.getUserOrders(id, pageable));
        model.addAttribute("currentPage", page);
        model.addAttribute("totalPages", Math.ceil((double) user.getOrders().size() / size));
        model.addAttribute("size", size);
        
        return "admin/user-orders";
    }
    
    @PostMapping("/add")
    public String addUser(
            @RequestParam String firstName,
            @RequestParam String lastName,
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam(required = false) String phoneNumber,
            @RequestParam(required = false) String[] roles,
            @RequestParam(defaultValue = "true") boolean enabled,
            RedirectAttributes redirectAttributes) {
        
        try {
            // Check if email already exists
            if (userService.existsByEmail(email)) {
                redirectAttributes.addFlashAttribute("errorMessage", "Email already exists");
                return "redirect:/admin/users";
            }
            
            User newUser = new User();
            newUser.setFirstName(firstName);
            newUser.setLastName(lastName);
            newUser.setEmail(email);
            newUser.setPassword(passwordEncoder.encode(password));
            newUser.setPhoneNumber(phoneNumber);
            newUser.setEnabled(enabled);
            newUser.setCreatedAt(new Date());
            
            Set<Role> userRoles = new HashSet<>();
            if (roles != null && roles.length > 0) {
                for (String roleName : roles) {
                    roleService.findByName(roleName)
                        .ifPresent(userRoles::add);
                }
            }
            // Ensure user has at least ROLE_USER
            if (userRoles.isEmpty()) {
                roleService.findByName("ROLE_USER")
                    .ifPresent(userRoles::add);
            }
            newUser.setRoles(userRoles);
            
            userService.saveUser(newUser);
            redirectAttributes.addFlashAttribute("successMessage", "User added successfully");
            
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Error adding user: " + e.getMessage());
        }
        
        return "redirect:/admin/users";
    }
    
    @PostMapping("/{id}/update")
    public String updateUser(
            @PathVariable Long id,
            @RequestParam String firstName,
            @RequestParam String lastName,
            @RequestParam(required = false) String phoneNumber,
            @RequestParam(required = false) String newPassword,
            @RequestParam(required = false) String[] roles,
            @RequestParam(defaultValue = "true") boolean enabled,
            RedirectAttributes redirectAttributes) {
        
        try {
            User user = userService.findUserById(id)
                    .orElseThrow(() -> new RuntimeException("User not found"));
            
            user.setFirstName(firstName);
            user.setLastName(lastName);
            user.setPhoneNumber(phoneNumber);
            user.setEnabled(enabled);
            user.setUpdatedAt(new Date());
            
            // Update password if provided
            if (newPassword != null && !newPassword.trim().isEmpty()) {
                user.setPassword(passwordEncoder.encode(newPassword));
            }
            
            // Update roles
            Set<Role> userRoles = new HashSet<>();
            if (roles != null && roles.length > 0) {
                for (String roleName : roles) {
                    roleService.findByName(roleName)
                        .ifPresent(userRoles::add);
                }
                user.setRoles(userRoles);
            } else {
                // Ensure user has at least ROLE_USER
                roleService.findByName("ROLE_USER")
                    .ifPresent(role -> {
                        userRoles.add(role);
                        user.setRoles(userRoles);
                    });
            }
            
            userService.saveUser(user);
            redirectAttributes.addFlashAttribute("successMessage", "User updated successfully");
            
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Error updating user: " + e.getMessage());
        }
        
        return "redirect:/admin/users/" + id;
    }
    
    @PostMapping("/{id}/delete")
    public String deleteUser(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            // Check if user exists
            if (!userService.existsById(id)) {
                redirectAttributes.addFlashAttribute("errorMessage", "User not found");
                return "redirect:/admin/users";
            }
            
            // Check if user is trying to delete themselves
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            String currentUsername = auth.getName();
            Optional<User> currentUserOpt = userService.findUserByEmail(currentUsername);
            
            if (currentUserOpt.isPresent() && currentUserOpt.get().getId().equals(id)) {
                redirectAttributes.addFlashAttribute("errorMessage", "You cannot delete your own account");
                return "redirect:/admin/users";
            }
            
            userService.deleteUser(id);
            redirectAttributes.addFlashAttribute("successMessage", "User deleted successfully");
            
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", "Error deleting user: " + e.getMessage());
        }
        
        return "redirect:/admin/users";
    }
}
