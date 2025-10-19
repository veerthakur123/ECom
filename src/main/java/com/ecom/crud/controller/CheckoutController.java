package com.ecom.crud.controller;

import com.ecom.crud.model.Cart;
import com.ecom.crud.model.Order;
import com.ecom.crud.service.CartService;
import com.ecom.crud.service.OrderService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/checkout")
public class CheckoutController {
    
    private final CartService cartService;
    private final OrderService orderService;
    
    public CheckoutController(CartService cartService, OrderService orderService) {
        this.cartService = cartService;
        this.orderService = orderService;
    }
    
    @GetMapping
    public String checkout(HttpSession session, Model model) {
        String sessionId = session.getId();
        Cart cart = cartService.getCart(sessionId);
        
        if (cart.getItems().isEmpty()) {
            return "redirect:/cart";
        }
        
        model.addAttribute("cart", cart);
        model.addAttribute("title", "Checkout");
        return "checkout";
    }
    
    @PostMapping("/place-order")
    public String placeOrder(
            @RequestParam String customerName,
            @RequestParam String customerEmail,
            @RequestParam String shippingAddress,
            HttpSession session, 
            Model model) {
        
        String sessionId = session.getId();
        Order order = orderService.createOrderFromCart(
                sessionId, customerName, customerEmail, shippingAddress);
        
        return "redirect:/checkout/payment/" + order.getId();
    }
    
    @GetMapping("/payment/{orderId}")
    public String paymentPage(@PathVariable Long orderId, Model model) {
        Order order = orderService.getOrderById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        
        model.addAttribute("order", order);
        model.addAttribute("title", "Payment");
        return "payment";
    }
    
    @PostMapping("/process-payment/{orderId}")
    public String processPayment(@PathVariable Long orderId) {
        Order order = orderService.processPayment(orderId);
        return "redirect:/checkout/confirmation/" + order.getId();
    }
    
    @GetMapping("/confirmation/{orderId}")
    public String confirmation(@PathVariable Long orderId, Model model) {
        Order order = orderService.getOrderById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));
        
        model.addAttribute("order", order);
        model.addAttribute("title", "Order Confirmation");
        return "confirmation";
    }
}
