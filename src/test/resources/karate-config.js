// Karate Configuration File
function fn() {
    var env = karate.env || 'dev'; // get system property 'karate.env'
    karate.log('karate.env system property was:', env);

    var config = {
        // Base URL for API testing
        baseUrl: 'https://jsonplaceholder.typicode.com',
        
        // Database configurations
        dbConfig: {
            mysql: {
                url: 'jdbc:mysql://localhost:3306/testdb',
                username: 'root',
                password: 'password',
                driver: 'com.mysql.cj.jdbc.Driver'
            },
            postgresql: {
                url: 'jdbc:postgresql://localhost:5432/testdb',
                username: 'postgres',
                password: 'password',
                driver: 'org.postgresql.Driver'
            },
            h2: {
                url: 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1',
                username: 'sa',
                password: '',
                driver: 'org.h2.Driver'
            }
        },
        
        // Common headers
        headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json'
        },
        
        // Timeout configurations
        connectTimeout: 10000,
        readTimeout: 10000
    };

    // Environment specific configurations
    if (env === 'dev') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
    } else if (env === 'test') {
        config.baseUrl = 'https://api.test.example.com';
    } else if (env === 'prod') {
        config.baseUrl = 'https://api.prod.example.com';
    }

    // Don't waste time waiting for a connection or if no free connection is available
    karate.configure('connectTimeout', config.connectTimeout);
    karate.configure('readTimeout', config.readTimeout);

    return config;
}
