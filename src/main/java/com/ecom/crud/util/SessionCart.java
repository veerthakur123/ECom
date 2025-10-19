package com.ecom.crud.util;

import com.ecom.crud.model.Cart;
import com.ecom.crud.service.CartService;
import org.springframework.stereotype.Component;
import org.springframework.web.context.annotation.SessionScope;

import jakarta.annotation.PostConstruct;
import jakarta.servlet.http.HttpSession;
import java.io.Serializable;

@Component
@SessionScope
public class SessionCart implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    private final CartService cartService;
    private final HttpSession session;
    private Cart cart;
    
    public SessionCart(CartService cartService, HttpSession session) {
        this.cartService = cartService;
        this.session = session;
    }
    
    @PostConstruct
    public void init() {
        this.cart = cartService.getOrCreateCart(session.getId());
    }
    
    public Cart getCart() {
        return cart;
    }
    
    public void refreshCart() {
        this.cart = cartService.getCart(session.getId());
    }
}
