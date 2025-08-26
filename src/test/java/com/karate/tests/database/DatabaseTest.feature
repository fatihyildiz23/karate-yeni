Feature: Database Tests
  Background:
    * def DatabaseHelper = Java.type('com.karate.utils.DatabaseHelper')
    * def dbHelper = new DatabaseHelper('h2')
    * def dbConfig = dbConfig.h2

  Scenario: Connect to H2 database
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    * def isConnected = dbHelper.isConnected()
    Then assert isConnected == true

  Scenario: Create and query test table
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    """
    * def createResult = dbHelper.executeUpdate(createTableSql)
    Then assert createResult >= 0

    # Insert test data
    * def insertSql = "INSERT INTO users (name, email) VALUES (?, ?)"
    * def insertResult = dbHelper.executeUpdate(insertSql, 'Test User', 'test@example.com')
    Then assert insertResult == 1

    # Query test data
    * def querySql = "SELECT * FROM users WHERE email = ?"
    * def results = dbHelper.executeQuery(querySql, 'test@example.com')
    Then assert results.length == 1
    And assert results[0].name == 'Test User'
    And assert results[0].email == 'test@example.com'

    # Get row count
    * def rowCount = dbHelper.getRowCount('users')
    Then assert rowCount > 0

    # Check if table exists
    * def tableExists = dbHelper.tableExists('users')
    Then assert tableExists == true

    # Clean up
    * def dropTableSql = "DROP TABLE IF EXISTS users"
    * def dropResult = dbHelper.executeUpdate(dropTableSql)
    Then assert dropResult >= 0

    # Close connection
    * dbHelper.close()

  Scenario: Test database operations with multiple records
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS products (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        category VARCHAR(50),
        stock INT DEFAULT 0
    )
    """
    * dbHelper.executeUpdate(createTableSql)

    # Insert multiple records
    * def insertSql = "INSERT INTO products (name, price, category, stock) VALUES (?, ?, ?, ?)"
    * def insert1 = dbHelper.executeUpdate(insertSql, 'Laptop', 999.99, 'Electronics', 10)
    * def insert2 = dbHelper.executeUpdate(insertSql, 'Mouse', 29.99, 'Electronics', 50)
    * def insert3 = dbHelper.executeUpdate(insertSql, 'Book', 19.99, 'Books', 100)
    Then assert insert1 == 1
    And assert insert2 == 1
    And assert insert3 == 1

    # Query all records
    * def allProducts = dbHelper.executeQuery("SELECT * FROM products")
    Then assert allProducts.length == 3

    # Query by category
    * def electronics = dbHelper.executeQuery("SELECT * FROM products WHERE category = ?", 'Electronics')
    Then assert electronics.length == 2

    # Update record
    * def updateSql = "UPDATE products SET price = ? WHERE name = ?"
    * def updateResult = dbHelper.executeUpdate(updateSql, 899.99, 'Laptop')
    Then assert updateResult == 1

    # Verify update
    * def updatedProduct = dbHelper.executeQuery("SELECT * FROM products WHERE name = ?", 'Laptop')
    Then assert updatedProduct[0].price == 899.99

    # Delete record
    * def deleteResult = dbHelper.executeUpdate("DELETE FROM products WHERE name = ?", 'Mouse')
    Then assert deleteResult == 1

    # Verify deletion
    * def remainingProducts = dbHelper.executeQuery("SELECT * FROM products")
    Then assert remainingProducts.length == 2

    # Clean up
    * dbHelper.executeUpdate("DROP TABLE IF EXISTS products")
    * dbHelper.close()

  Scenario: Test database connection error handling
    * def invalidDbHelper = new DatabaseHelper('invalid')
    * def invalidConfig = { url: 'jdbc:invalid://localhost:9999/test', username: 'invalid', password: 'invalid', driver: 'invalid.Driver' }
    
    # This should throw an exception
    * def connectionResult = 
    """
    try {
        invalidDbHelper.connect(invalidConfig.url, invalidConfig.username, invalidConfig.password, invalidConfig.driver)
        return 'success'
    } catch (e) {
        return 'error: ' + e.getMessage()
    }
    """
    Then assert connectionResult.contains('error')
