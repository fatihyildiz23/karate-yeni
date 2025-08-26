package com.karate.tests;

import com.intuit.karate.junit5.Karate;

/**
 * Test runner for database tests
 */
public class DatabaseTestRunner {
    
    @Karate.Test
    Karate testDatabase() {
        return Karate.run("classpath:com/karate/tests/database/DatabaseTest.feature").relativeTo(getClass());
    }
}
