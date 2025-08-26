package com.karate.utils;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import java.util.HashMap;

/**
 * API helper class for Karate tests
 * Provides utility methods for API testing
 */
public class ApiHelper {
    
    private static final ObjectMapper objectMapper = new ObjectMapper();
    
    /**
     * Generate random email
     */
    public static String generateRandomEmail() {
        return "test" + System.currentTimeMillis() + "@example.com";
    }
    
    /**
     * Generate random string
     */
    public static String generateRandomString(int length) {
        String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < length; i++) {
            int index = (int) (Math.random() * chars.length());
            sb.append(chars.charAt(index));
        }
        return sb.toString();
    }
    
    /**
     * Generate random number between min and max
     */
    public static int generateRandomNumber(int min, int max) {
        return (int) (Math.random() * (max - min + 1)) + min;
    }
    
    /**
     * Convert object to JSON string
     */
    public static String toJson(Object obj) {
        try {
            return objectMapper.writeValueAsString(obj);
        } catch (Exception e) {
            throw new RuntimeException("Error converting object to JSON", e);
        }
    }
    
    /**
     * Convert JSON string to Map
     */
    public static Map<String, Object> fromJson(String json) {
        try {
            return objectMapper.readValue(json, Map.class);
        } catch (Exception e) {
            throw new RuntimeException("Error parsing JSON", e);
        }
    }
    
    /**
     * Validate email format
     */
    public static boolean isValidEmail(String email) {
        String emailRegex = "^[a-zA-Z0-9_+&*-]+(?:\\.[a-zA-Z0-9_+&*-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$";
        return email != null && email.matches(emailRegex);
    }
    
    /**
     * Validate phone number format (basic validation)
     */
    public static boolean isValidPhoneNumber(String phone) {
        String phoneRegex = "^[+]?[0-9]{10,15}$";
        return phone != null && phone.replaceAll("[\\s\\-\\(\\)]", "").matches(phoneRegex);
    }
    
    /**
     * Get current timestamp
     */
    public static long getCurrentTimestamp() {
        return System.currentTimeMillis();
    }
    
    /**
     * Sleep for specified milliseconds
     */
    public static void sleep(long milliseconds) {
        try {
            Thread.sleep(milliseconds);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
    
    /**
     * Generate test data for user
     */
    public static Map<String, Object> generateUserData() {
        Map<String, Object> userData = new HashMap<>();
        userData.put("name", "Test User " + generateRandomString(5));
        userData.put("email", generateRandomEmail());
        userData.put("phone", "+90" + generateRandomNumber(500000000, 599999999));
        userData.put("username", "user" + generateRandomString(8));
        userData.put("password", "Test123!" + generateRandomString(4));
        return userData;
    }
    
    /**
     * Generate test data for product
     */
    public static Map<String, Object> generateProductData() {
        Map<String, Object> productData = new HashMap<>();
        productData.put("name", "Test Product " + generateRandomString(5));
        productData.put("description", "Test product description");
        productData.put("price", generateRandomNumber(10, 1000));
        productData.put("category", "electronics");
        productData.put("stock", generateRandomNumber(1, 100));
        return productData;
    }
}
