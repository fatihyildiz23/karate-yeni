Feature: Post API Tests
  Background:
    * url 'https://jsonplaceholder.typicode.com'
    * def postData = 
    """
    {
      "title": "Test Post Title",
      "body": "This is a test post body content",
      "userId": 1
    }
    """

  Scenario: Get all posts
    Given path '/posts'
    When method GET
    Then status 200
    And match response[*] contains { id: '#number', title: '#string', body: '#string', userId: '#number' }

  Scenario: Get post by ID
    Given path '/posts/1'
    When method GET
    Then status 200
    And match response contains { id: 1, title: '#string', body: '#string', userId: '#number' }

  Scenario: Create new post
    Given path '/posts'
    And request postData
    When method POST
    Then status 201
    And match response contains { id: '#number', title: '#string', body: '#string', userId: '#number' }

  Scenario: Update post
    Given path '/posts/1'
    And request 
    """
    {
      "title": "Updated Post Title",
      "body": "Updated post body content",
      "userId": 1
    }
    """
    When method PUT
    Then status 200
    And match response contains { id: 1, title: 'Updated Post Title', body: 'Updated post body content', userId: 1 }

  Scenario: Delete post
    Given path '/posts/1'
    When method DELETE
    Then status 200

  Scenario: Get post comments
    Given path '/posts/1/comments'
    When method GET
    Then status 200
    And match response[*] contains { postId: 1, name: '#string', email: '#string', body: '#string' }

  Scenario: Filter posts by user ID
    Given path '/posts'
    And param userId = 1
    When method GET
    Then status 200
    And match response[*] contains { userId: 1 }

  Scenario: Search posts by title
    Given path '/posts'
    And param title = 'qui est esse'
    When method GET
    Then status 200
    And match response[*] contains { title: '#string' }
