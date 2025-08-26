package com.karate.tests;

import com.intuit.karate.junit5.Karate;

/**
 * Test runner for integration tests
 */
public class IntegrationTestRunner {
    
    @Karate.Test
    Karate testApiDatabaseIntegration() {
        return Karate.run("classpath:com/karate/tests/integration/ApiDatabaseIntegrationTest.feature").relativeTo(getClass());
    }
}
