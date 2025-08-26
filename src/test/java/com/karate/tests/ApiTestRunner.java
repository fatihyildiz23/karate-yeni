package com.karate.tests;

import com.intuit.karate.junit5.Karate;

/**
 * Test runner for API tests
 */
public class ApiTestRunner {
    
    @Karate.Test
    Karate testUserApi() {
        return Karate.run("classpath:com/karate/tests/api/UserApiTest.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testPostApi() {
        return Karate.run("classpath:com/karate/tests/api/PostApiTest.feature").relativeTo(getClass());
    }
    
    @Karate.Test
    Karate testAllApi() {
        return Karate.run("classpath:com/karate/tests/api").relativeTo(getClass());
    }
}
