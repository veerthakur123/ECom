package com.ecom.crud.controller;

import com.ecom.crud.model.Order;
import com.ecom.crud.model.Product;
import com.ecom.crud.service.OrderService;
import com.ecom.crud.service.ProductService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
@RequestMapping("/manager")
public class ManagerController {

    private final OrderService orderService;
    private final ProductService productService;

    public ManagerController(OrderService orderService, ProductService productService) {
        this.orderService = orderService;
        this.productService = productService;
    }

    @GetMapping
    public String managerDashboard(Model model) {
        // Get recent orders and stats for manager dashboard
        long totalOrderCount = orderService.getTotalOrderCount();
        long pendingOrderCount = orderService.getOrderCountByStatus(Order.OrderStatus.CREATED);
        long paidOrderCount = orderService.getOrderCountByStatus(Order.OrderStatus.PAID);
        long shippedOrderCount = orderService.getOrderCountByStatus(Order.OrderStatus.SHIPPED);
        
        model.addAttribute("totalOrders", totalOrderCount);
        model.addAttribute("pendingOrders", pendingOrderCount);
        model.addAttribute("paidOrders", paidOrderCount);
        model.addAttribute("shippedOrders", shippedOrderCount);
        
        // Get recent orders
        Pageable pageable = PageRequest.of(0, 5, Sort.by("orderDate").descending());
        Page<Order> recentOrders = orderService.getAllOrders(pageable);
        model.addAttribute("recentOrders", recentOrders.getContent());
        
        // Low stock products
        Page<Product> lowStockProducts = productService.getProductsByStockLessThan(5, PageRequest.of(0, 5));
        model.addAttribute("lowStockProducts", lowStockProducts.getContent());
        
        return "manager/dashboard";
    }
    
    @GetMapping("/orders")
    public String listOrders(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String status,
            Model model) {
        
        Pageable pageable = PageRequest.of(page, size, Sort.by("orderDate").descending());
        
        Page<Order> ordersPage;
        if (status != null && !status.isEmpty()) {
            try {
                Order.OrderStatus orderStatus = Order.OrderStatus.valueOf(status.toUpperCase());
                ordersPage = orderService.getOrdersByStatus(orderStatus, pageable);
            } catch (IllegalArgumentException e) {
                ordersPage = orderService.getAllOrders(pageable);
            }
        } else {
            ordersPage = orderService.getAllOrders(pageable);
        }
        
        model.addAttribute("orders", ordersPage.getContent());
        model.addAttribute("currentPage", ordersPage.getNumber());
        model.addAttribute("totalPages", ordersPage.getTotalPages());
        model.addAttribute("size", size);
        model.addAttribute("status", status);
        model.addAttribute("orderStatuses", Order.OrderStatus.values());
        
        return "manager/orders";
    }
    
    @GetMapping("/orders/{id}")
    public String orderDetails(@PathVariable Long id, Model model) {
        Order order = orderService.getOrderById(id)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        
        model.addAttribute("order", order);
        model.addAttribute("orderStatuses", Order.OrderStatus.values());
        
        return "manager/order-detail";
    }
    
    @GetMapping("/inventory")
    public String inventoryManagement(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sort,
            @RequestParam(defaultValue = "asc") String direction,
            Model model) {
        
        Sort.Direction sortDirection = Sort.Direction.ASC;
        if (direction.equalsIgnoreCase("desc")) {
            sortDirection = Sort.Direction.DESC;
        }
        
        Pageable pageable = PageRequest.of(page, size, Sort.by(sortDirection, sort));
        Page<Product> productsPage = productService.getAllProducts(pageable);
        
        model.addAttribute("products", productsPage.getContent());
        model.addAttribute("currentPage", productsPage.getNumber());
        model.addAttribute("totalPages", productsPage.getTotalPages());
        model.addAttribute("size", size);
        model.addAttribute("sort", sort);
        model.addAttribute("direction", direction);
        
        return "manager/inventory";
    }
}
