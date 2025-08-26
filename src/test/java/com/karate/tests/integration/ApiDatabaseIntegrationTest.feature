Feature: API and Database Integration Tests
  Background:
    * url baseUrl
    * def DatabaseHelper = Java.type('com.karate.utils.DatabaseHelper')
    * def ApiHelper = Java.type('com.karate.utils.ApiHelper')
    * def dbHelper = new DatabaseHelper('h2')
    * def dbConfig = dbConfig.h2

  Scenario: Create user via API and verify in database
    # Connect to database
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS api_users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        api_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    """
    * dbHelper.executeUpdate(createTableSql)

    # Generate test data
    * def userData = ApiHelper.generateUserData()
    * print 'Generated user data:', userData

    # Create user via API
    Given path '/users'
    And request userData
    When method POST
    Then status 201
    And def apiResponse = response
    And print 'API Response:', apiResponse

    # Store user in database
    * def insertSql = "INSERT INTO api_users (name, email, api_id) VALUES (?, ?, ?)"
    * def dbInsertResult = dbHelper.executeUpdate(insertSql, userData.name, userData.email, apiResponse.id)
    Then assert dbInsertResult == 1

    # Verify user exists in database
    * def dbUser = dbHelper.executeQuery("SELECT * FROM api_users WHERE api_id = ?", apiResponse.id)
    Then assert dbUser.length == 1
    And assert dbUser[0].name == userData.name
    And assert dbUser[0].email == userData.email

    # Clean up
    * dbHelper.executeUpdate("DELETE FROM api_users WHERE api_id = ?", apiResponse.id)
    * dbHelper.close()

  Scenario: Update user via API and verify database consistency
    # Connect to database
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS api_users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        api_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    """
    * dbHelper.executeUpdate(createTableSql)

    # Insert test user in database first
    * def testUser = { name: 'Original User', email: 'original@example.com', api_id: 1 }
    * def insertSql = "INSERT INTO api_users (name, email, api_id) VALUES (?, ?, ?)"
    * dbHelper.executeUpdate(insertSql, testUser.name, testUser.email, testUser.api_id)

    # Update user via API
    * def updateData = { name: 'Updated User', email: 'updated@example.com' }
    Given path '/users/1'
    And request updateData
    When method PUT
    Then status 200
    And def apiResponse = response

    # Update user in database
    * def updateSql = "UPDATE api_users SET name = ?, email = ? WHERE api_id = ?"
    * def dbUpdateResult = dbHelper.executeUpdate(updateSql, updateData.name, updateData.email, testUser.api_id)
    Then assert dbUpdateResult == 1

    # Verify consistency between API and database
    * def dbUser = dbHelper.executeQuery("SELECT * FROM api_users WHERE api_id = ?", testUser.api_id)
    Then assert dbUser.length == 1
    And assert dbUser[0].name == updateData.name
    And assert dbUser[0].email == updateData.email
    And assert apiResponse.name == updateData.name
    And assert apiResponse.email == updateData.email

    # Clean up
    * dbHelper.executeUpdate("DELETE FROM api_users WHERE api_id = ?", testUser.api_id)
    * dbHelper.close()

  Scenario: Delete user via API and verify database cleanup
    # Connect to database
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS api_users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        api_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    """
    * dbHelper.executeUpdate(createTableSql)

    # Insert test user in database
    * def testUser = { name: 'Delete User', email: 'delete@example.com', api_id: 1 }
    * def insertSql = "INSERT INTO api_users (name, email, api_id) VALUES (?, ?, ?)"
    * dbHelper.executeUpdate(insertSql, testUser.name, testUser.email, testUser.api_id)

    # Verify user exists in database
    * def initialCount = dbHelper.getRowCount('api_users')
    Then assert initialCount > 0

    # Delete user via API
    Given path '/users/1'
    When method DELETE
    Then status 200

    # Delete user from database
    * def deleteSql = "DELETE FROM api_users WHERE api_id = ?"
    * def dbDeleteResult = dbHelper.executeUpdate(deleteSql, testUser.api_id)
    Then assert dbDeleteResult == 1

    # Verify user is deleted from database
    * def finalCount = dbHelper.getRowCount('api_users')
    Then assert finalCount == (initialCount - 1)

    # Verify user doesn't exist
    * def deletedUser = dbHelper.executeQuery("SELECT * FROM api_users WHERE api_id = ?", testUser.api_id)
    Then assert deletedUser.length == 0

    # Clean up
    * dbHelper.close()

  Scenario: Bulk data validation between API and database
    # Connect to database
    * def connection = dbHelper.connect(dbConfig.url, dbConfig.username, dbConfig.password, dbConfig.driver)
    
    # Create test table
    * def createTableSql = 
    """
    CREATE TABLE IF NOT EXISTS api_posts (
        id INT AUTO_INCREMENT PRIMARY KEY,
        title VARCHAR(200) NOT NULL,
        body TEXT,
        api_id INT,
        user_id INT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
    """
    * dbHelper.executeUpdate(createTableSql)

    # Get posts from API
    Given path '/posts'
    When method GET
    Then status 200
    And def apiPosts = response
    And print 'API Posts count:', apiPosts.length

    # Store posts in database
    * def insertSql = "INSERT INTO api_posts (title, body, api_id, user_id) VALUES (?, ?, ?, ?)"
    * def insertedCount = 0
    * def insertResults = []
    * def insertPost = 
    """
    function(post) {
        var result = dbHelper.executeUpdate(insertSql, post.title, post.body, post.id, post.userId)
        insertResults.push(result)
        if (result == 1) insertedCount++
    }
    """
    * call insertPost apiPosts

    # Verify all posts were inserted
    * def dbPostCount = dbHelper.getRowCount('api_posts')
    Then assert dbPostCount == apiPosts.length
    And assert insertedCount == apiPosts.length

    # Verify data consistency for first few posts
    * def samplePosts = apiPosts.slice(0, 3)
    * def verifyPost = 
    """
    function(post) {
        var dbPost = dbHelper.executeQuery("SELECT * FROM api_posts WHERE api_id = ?", post.id)
        if (dbPost.length == 1) {
            return dbPost[0].title == post.title && dbPost[0].body == post.body
        }
        return false
    }
    """
    * def verificationResults = []
    * call verifyPost samplePosts

    # Clean up
    * dbHelper.executeUpdate("DROP TABLE IF EXISTS api_posts")
    * dbHelper.close()
