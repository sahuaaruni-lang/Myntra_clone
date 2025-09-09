package com.example.myntra.controllers;

import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class ApiController {

    @GetMapping("/banners")
    public List<Map<String, Object>> banners() {
        return List.of(
            Map.of("id", 1, "title", "Big Fashion Festival"),
            Map.of("id", 2, "title", "End of Season Sale"),
            Map.of("id", 3, "title", "New Arrivals")
        );
    }

    @GetMapping("/categories")
    public List<Map<String, Object>> categories() {
        return List.of(
            Map.of("id", 1, "name", "Men"),
            Map.of("id", 2, "name", "Women"),
            Map.of("id", 3, "name", "Kids"),
            Map.of("id", 4, "name", "Beauty"),
            Map.of("id", 5, "name", "Home")
        );
    }

    @GetMapping("/products")
    public List<Map<String, Object>> products() {
        return List.of(
            Map.of("id", 1, "name", "Round Neck T-Shirt", "price", 499, "discount", 30),
            Map.of("id", 2, "name", "Slim Fit Jeans", "price", 1499, "discount", 40),
            Map.of("id", 3, "name", "Sneakers", "price", 1999, "discount", 25),
            Map.of("id", 4, "name", "Kurta Set", "price", 1299, "discount", 35)
        );
    }
}
