package com.ecom.crud.service;

import com.ecom.crud.model.Cart;
import com.ecom.crud.model.CartItem;
import com.ecom.crud.model.Product;
import com.ecom.crud.repository.CartRepository;
import com.ecom.crud.repository.CartItemRepository;
import com.ecom.crud.repository.ProductRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@Service
public class CartService {
    
    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    
    public CartService(CartRepository cartRepository, 
                      CartItemRepository cartItemRepository,
                      ProductRepository productRepository) {
        this.cartRepository = cartRepository;
        this.cartItemRepository = cartItemRepository;
        this.productRepository = productRepository;
    }
    
    public Cart getOrCreateCart(String sessionId) {
        final String finalSessionId;
        if (sessionId == null || sessionId.isEmpty()) {
            finalSessionId = UUID.randomUUID().toString();
        } else {
            finalSessionId = sessionId;
        }
        
        return cartRepository.findBySessionId(finalSessionId)
                .orElseGet(() -> {
                    Cart newCart = new Cart();
                    newCart.setSessionId(finalSessionId);
                    return cartRepository.save(newCart);
                });
    }
    
    @Transactional
    public Cart addItemToCart(String sessionId, Long productId, int quantity) {
        Cart cart = getOrCreateCart(sessionId);
        
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new RuntimeException("Product not found"));
        
        Optional<CartItem> existingItem = cartItemRepository.findByCartIdAndProductId(cart.getId(), productId);
        
        if (existingItem.isPresent()) {
            CartItem item = existingItem.get();
            item.setQuantity(item.getQuantity() + quantity);
            item.calculateTotalPrice();
            cartItemRepository.save(item);
        } else {
            CartItem newItem = new CartItem();
            newItem.setCart(cart);
            newItem.setProduct(product);
            newItem.setQuantity(quantity);
            newItem.calculateTotalPrice();
            cart.addItem(newItem);
            cartItemRepository.save(newItem);
        }
        
        cart.calculateTotalAmount();
        return cartRepository.save(cart);
    }
    
    @Transactional
    public Cart removeItemFromCart(String sessionId, Long cartItemId) {
        Cart cart = getOrCreateCart(sessionId);
        
        CartItem item = cartItemRepository.findById(cartItemId)
                .orElseThrow(() -> new RuntimeException("Cart item not found"));
        
        if (item.getCart().getId().equals(cart.getId())) {
            cart.removeItem(item);
            cartItemRepository.delete(item);
            cart.calculateTotalAmount();
            return cartRepository.save(cart);
        } else {
            throw new RuntimeException("Item does not belong to this cart");
        }
    }
    
    @Transactional
    public Cart updateItemQuantity(String sessionId, Long cartItemId, int quantity) {
        Cart cart = getOrCreateCart(sessionId);
        
        CartItem item = cartItemRepository.findById(cartItemId)
                .orElseThrow(() -> new RuntimeException("Cart item not found"));
        
        if (item.getCart().getId().equals(cart.getId())) {
            if (quantity <= 0) {
                return removeItemFromCart(sessionId, cartItemId);
            } else {
                item.setQuantity(quantity);
                item.calculateTotalPrice();
                cartItemRepository.save(item);
                cart.calculateTotalAmount();
                return cartRepository.save(cart);
            }
        } else {
            throw new RuntimeException("Item does not belong to this cart");
        }
    }
    
    public Cart getCart(String sessionId) {
        return cartRepository.findBySessionId(sessionId)
                .orElse(new Cart());
    }
    
    @Transactional
    public void clearCart(String sessionId) {
        Cart cart = getOrCreateCart(sessionId);
        cart.getItems().clear();
        cart.calculateTotalAmount();
        cartRepository.save(cart);
    }
}
