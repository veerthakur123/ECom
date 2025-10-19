package com.ecom.crud.controller;

import com.ecom.crud.model.Product;
import com.ecom.crud.model.User;
import com.ecom.crud.service.OrderService;
import com.ecom.crud.service.ProductService;
import com.ecom.crud.service.UserService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import jakarta.validation.Valid;
import java.util.List;

@Controller
@RequestMapping("/admin")
public class AdminController {

    private final ProductService productService;
    private final UserService userService;
    private final OrderService orderService;

    public AdminController(ProductService productService, UserService userService, OrderService orderService) {
        this.productService = productService;
        this.userService = userService;
        this.orderService = orderService;
    }

    @GetMapping
    public String adminDashboard(Model model) {
        List<Product> products = productService.getAllProducts();
        List<User> users = userService.findAllUsers();
        
        model.addAttribute("productCount", products.size());
        model.addAttribute("userCount", users.size());
        model.addAttribute("title", "Admin Dashboard");
        
        return "admin/dashboard";
    }

    // Product Management
    @GetMapping("/products")
    public String listProducts(Model model) {
        List<Product> products = productService.getAllProducts();
        model.addAttribute("products", products);
        model.addAttribute("title", "Product Management");
        return "admin/products/list";
    }

    @GetMapping("/products/add")
    public String showAddProductForm(Model model) {
        model.addAttribute("product", new Product());
        model.addAttribute("title", "Add Product");
        return "admin/products/form";
    }

    @PostMapping("/products/save")
    public String saveProduct(@Valid @ModelAttribute("product") Product product,
                              BindingResult result, RedirectAttributes attributes) {
        if (result.hasErrors()) {
            return "admin/products/form";
        }

        productService.saveProduct(product);
        attributes.addFlashAttribute("success", "Product saved successfully!");
        return "redirect:/admin/products";
    }

    @GetMapping("/products/edit/{id}")
    public String showEditProductForm(@PathVariable Long id, Model model) {
        Product product = productService.getProductById(id)
                .orElseThrow(() -> new IllegalArgumentException("Invalid product ID: " + id));
        
        model.addAttribute("product", product);
        model.addAttribute("title", "Edit Product");
        return "admin/products/form";
    }

    @GetMapping("/products/delete/{id}")
    public String deleteProduct(@PathVariable Long id, RedirectAttributes attributes) {
        productService.deleteProduct(id);
        attributes.addFlashAttribute("success", "Product deleted successfully!");
        return "redirect:/admin/products";
    }

    // User Management - this is now handled by AdminUserController
    // Method removed to avoid URL mapping conflict
}
