package com.ecom.crud.config;

import com.ecom.crud.model.Product;
import com.ecom.crud.model.Role;
import com.ecom.crud.model.User;
import com.ecom.crud.repository.ProductRepository;
import com.ecom.crud.repository.RoleRepository;
import com.ecom.crud.service.UserService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.math.BigDecimal;
import java.util.Arrays;

@Configuration
public class DataInitializer {

    @Bean
    public CommandLineRunner loadData(
            ProductRepository productRepository, 
            UserService userService,
            RoleRepository roleRepository,
            PasswordEncoder passwordEncoder) {
        return args -> {
            // Create roles if they don't exist
            createRoleIfNotFound(roleRepository, "ROLE_ADMIN");
            createRoleIfNotFound(roleRepository, "ROLE_USER");
            createRoleIfNotFound(roleRepository, "ROLE_MANAGER");
            
            // Initialize sample products if database is empty
            if (productRepository.count() == 0) {
                // Sample products
                Product laptop = new Product();
                laptop.setName("Premium Laptop");
                laptop.setPrice(new BigDecimal("999.99"));
                laptop.setImageUrl("/img/laptop.jpg");
                laptop.setDescription("High-performance laptop with 16GB RAM, 512GB SSD, and dedicated graphics card. Perfect for professionals and gamers alike.");
                laptop.setStockQuantity(10);

                Product smartphone = new Product();
                smartphone.setName("Smartphone Pro");
                smartphone.setPrice(new BigDecimal("799.99"));
                smartphone.setImageUrl("/img/smartphone.jpg");
                smartphone.setDescription("Latest model smartphone with advanced camera system, long battery life, and beautiful display. Stay connected in style.");
                smartphone.setStockQuantity(15);

                Product headphones = new Product();
                headphones.setName("Wireless Headphones");
                headphones.setPrice(new BigDecimal("149.99"));
                headphones.setImageUrl("/img/headphones.jpg");
                headphones.setDescription("Premium noise-cancelling wireless headphones with high-fidelity sound. Comfortable for all-day wear with 30+ hour battery life.");
                headphones.setStockQuantity(25);

                Product tablet = new Product();
                tablet.setName("Ultra Tablet");
                tablet.setPrice(new BigDecimal("349.99"));
                tablet.setImageUrl("/img/tablet.jpg");
                tablet.setDescription("Sleek and powerful tablet with vibrant display. Great for entertainment, work, and creative projects on the go.");
                tablet.setStockQuantity(12);

                Product smartwatch = new Product();
                smartwatch.setName("SmartWatch Elite");
                smartwatch.setPrice(new BigDecimal("249.99"));
                smartwatch.setImageUrl("/img/smartwatch.jpg");
                smartwatch.setDescription("Feature-rich smartwatch with health monitoring, notifications, and long battery life. Your perfect fitness and productivity companion.");
                smartwatch.setStockQuantity(20);

                // Save all products
                productRepository.saveAll(Arrays.asList(laptop, smartphone, headphones, tablet, smartwatch));
                
                System.out.println("Sample product data initialized!");
            }
            
            // Create admin user if not exists
            if (!userService.existsByEmail("admin@example.com")) {
                User adminUser = new User();
                adminUser.setUsername("admin");
                adminUser.setFirstName("Admin");
                adminUser.setLastName("User");
                adminUser.setEmail("admin@example.com");
                adminUser.setPassword("admin123");
                userService.registerUser(adminUser, true);
                System.out.println("Admin user created!");
            }
            
            // Create regular user if not exists
            if (!userService.existsByEmail("user@example.com")) {
                User regularUser = new User();
                regularUser.setUsername("user");
                regularUser.setFirstName("Regular");
                regularUser.setLastName("User");
                regularUser.setEmail("user@example.com");
                regularUser.setPassword("user123");
                userService.registerUser(regularUser, false);
                System.out.println("Regular user created!");
            }
            
            // Create manager user if not exists
            if (!userService.existsByEmail("manager@example.com")) {
                User managerUser = new User();
                managerUser.setUsername("manager");
                managerUser.setFirstName("Store");
                managerUser.setLastName("Manager");
                managerUser.setEmail("manager@example.com");
                managerUser.setPassword("manager123");
                
                // Register the manager with manager and user roles
                userService.registerUserWithRoles(managerUser, new String[]{"ROLE_MANAGER", "ROLE_USER"});
                System.out.println("Manager user created!");
            }
        };
    }
    
    private Role createRoleIfNotFound(RoleRepository roleRepository, String name) {
        return roleRepository.findByName(name).orElseGet(() -> {
            Role role = new Role();
            role.setName(name);
            return roleRepository.save(role);
        });
    }
}
