package com.ecom.crud.controller;

import com.ecom.crud.model.Order;
import com.ecom.crud.service.OrderService;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/manager/orders")
public class OrderManagerController {

    private final OrderService orderService;

    public OrderManagerController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping("/{id}/status")
    public String updateOrderStatus(
            @PathVariable Long id,
            @RequestParam Order.OrderStatus status,
            RedirectAttributes redirectAttributes) {
        
        try {
            Order order = orderService.updateOrderStatus(id, status);
            redirectAttributes.addFlashAttribute("successMessage", 
                    "Order " + order.getOrderNumber() + " status updated to " + status);
        } catch (Exception e) {
            redirectAttributes.addFlashAttribute("errorMessage", 
                    "Error updating order status: " + e.getMessage());
        }
        
        return "redirect:/manager/orders/" + id;
    }
}
