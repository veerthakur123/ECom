package com.ecom.crud.controller;

import com.ecom.crud.model.Cart;
import com.ecom.crud.service.CartService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import jakarta.servlet.http.HttpSession;

@Controller
@RequestMapping("/cart")
public class CartController {
    
    private final CartService cartService;
    
    public CartController(CartService cartService) {
        this.cartService = cartService;
    }
    
    @GetMapping
    public String viewCart(HttpSession session, Model model) {
        String sessionId = session.getId();
        Cart cart = cartService.getCart(sessionId);
        
        model.addAttribute("cart", cart);
        model.addAttribute("title", "Your Shopping Cart");
        return "cart";
    }
    
    @PostMapping("/add/{productId}")
    public String addToCart(
            @PathVariable Long productId,
            @RequestParam(defaultValue = "1") int quantity,
            HttpSession session) {
        
        String sessionId = session.getId();
        cartService.addItemToCart(sessionId, productId, quantity);
        
        return "redirect:/cart";
    }
    
    @PostMapping("/update/{itemId}")
    public String updateCartItem(
            @PathVariable Long itemId,
            @RequestParam int quantity,
            HttpSession session) {
        
        String sessionId = session.getId();
        cartService.updateItemQuantity(sessionId, itemId, quantity);
        
        return "redirect:/cart";
    }
    
    @PostMapping("/remove/{itemId}")
    public String removeFromCart(
            @PathVariable Long itemId,
            HttpSession session) {
        
        String sessionId = session.getId();
        cartService.removeItemFromCart(sessionId, itemId);
        
        return "redirect:/cart";
    }
    
    @PostMapping("/clear")
    public String clearCart(HttpSession session) {
        String sessionId = session.getId();
        cartService.clearCart(sessionId);
        
        return "redirect:/cart";
    }
}
