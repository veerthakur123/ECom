# E-Commerce Shop Application

A Spring Boot monolithic application for an e-commerce shop with Thymeleaf templates.

## Features

- **Home/Menu Page**: Displays all available products
- **Product Detail Page**: Shows product details, image, price, description, and "Add to Cart" functionality
- **Shopping Cart**: Lists all items added to the cart with options to update quantities, remove items, or proceed to checkout
- **Checkout Page**: Collects shipping information
- **Payment Page**: Mock payment processing (no real payment gateway)
- **Order Confirmation**: Shows order details after successful payment

## Technology Stack

- **Framework**: Spring Boot 2.7.18
- **Java Version**: Java 8
- **Database**: H2 (in-memory database)
- **Frontend**: Thymeleaf, Bootstrap 5
- **Build Tool**: Maven

## Getting Started

1. Clone the repository
2. Run the application using Maven: `mvn spring-boot:run`
3. Access the application at: `http://localhost:8080`

## Testing

Run the tests using Maven: `mvn test`

## H2 Console

The H2 database console is available at: `http://localhost:8080/h2-console`

- JDBC URL: `jdbc:h2:mem:ecomdb`
- Username: `sa`
- Password: (leave empty)