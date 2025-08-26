Feature: User API Tests
  Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def userData = 
    """
    {
      "name": "Test User",
      "email": "test@example.com",
      "phone": "+905551234567",
      "username": "testuser",
      "password": "Test123!"
    }
    """

  Scenario: Get all users
    Given path '/users'
    When method GET
    Then status 200
    And match response[*] contains { id: '#number', name: '#string', email: '#string' }

  Scenario: Get user by ID
    Given path '/users/1'
    When method GET
    Then status 200
    And match response contains { id: 1, name: '#string', email: '#string' }

  Scenario: Create new user
    Given path '/users'
    And request userData
    When method POST
    Then status 201
    And match response contains { id: '#number', name: '#string', email: '#string' }

  Scenario: Update user
    Given path '/users/1'
    And request 
    """
    {
      "name": "Updated User",
      "email": "updated@example.com"
    }
    """
    When method PUT
    Then status 200
    And match response contains { id: 1, name: 'Updated User', email: 'updated@example.com' }

  Scenario: Delete user
    Given path '/users/1'
    When method DELETE
    Then status 200

  Scenario: Get user posts
    Given path '/users/1/posts'
    When method GET
    Then status 200
    And match response[*] contains { userId: 1, title: '#string', body: '#string' }

  Scenario: Get user albums
    Given path '/users/1/albums'
    When method GET
    Then status 200
    And match response[*] contains { userId: 1, title: '#string' }

  Scenario: Get user todos
    Given path '/users/1/todos'
    When method GET
    Then status 200
    And match response[*] contains { userId: 1, title: '#string', completed: '#boolean' }
