# 📡 API Documentation

## Base URL
```
Development: http://localhost:3000/api
Production: https://your-domain.com/api
```

## Authentication
Most endpoints require JWT token in the Authorization header:
```
Authorization: Bearer {token}
```

---

## Authentication Endpoints

### Register User
**POST** `/auth/register`

Create a new user account.

**Request Body:**
```json
{
  "username": "string (3-50 chars)",
  "email": "string (valid email)",
  "password": "string (min 6 chars)"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Registration successful",
  "token": "jwt_token_here",
  "user": {
    "id": "uuid",
    "username": "testuser",
    "email": "test@example.com",
    "role": "student"
  }
}
```

**Error (400):**
```json
{
  "success": false,
  "message": "Username or email already exists"
}
```

---

### Login
**POST** `/auth/login`

Authenticate user and get JWT token.

**Request Body:**
```json
{
  "identifier": "string (email or username)",
  "password": "string"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "token": "jwt_token_here",
  "user": {
    "id": "uuid",
    "username": "testuser",
    "email": "test@example.com",
    "role": "student",
    "avatar_url": null,
    "bio": null
  }
}
```

**Error (401):**
```json
{
  "success": false,
  "message": "Invalid credentials"
}
```

---

### Check Authentication
**GET** `/auth/check`

Verify current authentication status.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "user": {
    "id": "uuid",
    "username": "testuser",
    "email": "test@example.com",
    "role": "student",
    "avatar_url": null,
    "bio": null
  }
}
```

---

### Logout
**POST** `/auth/logout`

Logout user (client-side operation - delete token from localStorage).

**Response (200):**
```json
{
  "success": true,
  "message": "Logout successful"
}
```

---

### Get Profile
**GET** `/auth/profile`

Get current user's profile.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "user": {
    "id": "uuid",
    "username": "testuser",
    "email": "test@example.com",
    "role": "student",
    "avatar_url": "http://...",
    "bio": "User bio",
    "created_at": "2024-01-15T10:30:00Z",
    "last_login": "2024-01-20T14:22:00Z"
  }
}
```

---

### Update Profile
**PUT** `/auth/profile`

Update user profile information.

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "username": "newusername",
  "bio": "Updated bio",
  "avatar_url": "http://..."
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Profile updated",
  "user": { ... }
}
```

---

### Change Password
**POST** `/auth/change-password`

Change user password.

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "oldPassword": "current_password",
  "newPassword": "new_password",
  "confirmPassword": "new_password"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Password changed successfully"
}
```

---

## Resource Endpoints

### List Resources
**GET** `/resources`

Get paginated list of resources with filters.

**Query Parameters:**
```
?subject=et|sft|ict
?category=past|note|model|guide|tutorial
?year=2024
?search=search_term
?page=1
?perPage=12
```

**Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "title": "Electronics 2024 Past Paper",
      "description": "Complete past paper...",
      "subject": "et",
      "category": "past",
      "year": "2024",
      "pages": 45,
      "file_size": "2.5 MB",
      "upload_by": "uuid",
      "uploader_name": "admin",
      "download_count": 123,
      "view_count": 456,
      "is_favorite": false,
      "created_at": "2024-01-15T10:30:00Z"
    }
  ],
  "pagination": {
    "currentPage": 1,
    "perPage": 12,
    "total": 45,
    "totalPages": 4
  }
}
```

---

### Get Single Resource
**GET** `/resources/:id`

Get detailed information about a specific resource.

**Response (200):**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "title": "Electronics 2024 Past Paper",
    "description": "Complete past paper...",
    "subject": "et",
    "category": "past",
    "year": "2024",
    "pages": 45,
    "file_size": "2.5 MB",
    "file_path": "uploads/123-filename.pdf",
    "uploaded_by": "uuid",
    "uploader_name": "admin",
    "uploader_email": "admin@example.com",
    "download_count": 124,
    "view_count": 457,
    "is_favorite": false,
    "tags": ["electronics", "past-paper", "2024"],
    "created_at": "2024-01-15T10:30:00Z",
    "updated_at": "2024-01-15T10:30:00Z"
  }
}
```

---

### Create Resource
**POST** `/resources`

Upload a new resource.

**Headers:**
```
Authorization: Bearer {token}
Content-Type: multipart/form-data
```

**Request Body (multipart):**
```
title: "string (required)"
description: "string (optional)"
subject: "et|sft|ict (required)"
category: "past|note|model|guide|tutorial (required)"
year: "YYYY (required)"
pages: "number (optional)"
fileSize: "string (optional)"
file: File object (optional)
```

**Response (201):**
```json
{
  "success": true,
  "message": "Resource created successfully",
  "data": { ... }
}
```

---

### Update Resource
**PUT** `/resources/:id`

Update a resource (owner or admin only).

**Headers:**
```
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "title": "Updated title",
  "description": "Updated description",
  "category": "note",
  "year": "2024",
  "pages": 50,
  "tags": ["tag1", "tag2"]
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Resource updated successfully",
  "data": { ... }
}
```

---

### Delete Resource
**DELETE** `/resources/:id`

Delete a resource (owner or admin only).

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Resource deleted successfully"
}
```

---

### Get Featured Resources
**GET** `/resources/featured`

Get featured resources.

**Response (200):**
```json
{
  "success": true,
  "data": [
    { ... resource objects ... }
  ]
}
```

---

### Get Statistics
**GET** `/resources/stats`

Get overall platform statistics.

**Response (200):**
```json
{
  "success": true,
  "data": {
    "total_resources": 450,
    "total_users": 1200,
    "total_downloads": 5600,
    "total_views": 12500
  }
}
```

---

## Favorites Endpoints

### Add to Favorites
**POST** `/resources/:id/favorite`

Add a resource to user's favorites.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Added to favorites"
}
```

---

### Remove from Favorites
**DELETE** `/resources/:id/favorite`

Remove a resource from user's favorites.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Removed from favorites"
}
```

---

### Get User Favorites
**GET** `/resources/user/favorites`

Get all user's favorite resources.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "data": [
    { ... resource objects ... }
  ]
}
```

---

## Download Tracking

### Download Resource
**POST** `/resources/:id/download`

Track a resource download.

**Headers:**
```
Authorization: Bearer {token}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Download initiated",
  "file_url": "uploads/123-filename.pdf"
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "success": false,
  "message": "Validation failed",
  "errors": [
    {
      "field": "username",
      "message": "Username must be at least 3 characters"
    }
  ]
}
```

### 401 Unauthorized
```json
{
  "success": false,
  "message": "No authorization header"
}
```

### 403 Forbidden
```json
{
  "success": false,
  "message": "Not authorized to perform this action"
}
```

### 404 Not Found
```json
{
  "success": false,
  "message": "Resource not found"
}
```

### 500 Internal Server Error
```json
{
  "success": false,
  "message": "Internal Server Error"
}
```

---

## Rate Limiting

API endpoints are rate-limited to prevent abuse:
- **Window**: 15 minutes
- **Max Requests**: 100 per IP
- **Header**: `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`

---

## Testing with cURL

### Register
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "testuser",
    "password": "password123"
  }'
```

### Get Resources
```bash
curl http://localhost:3000/api/resources?subject=et&category=past
```

### Get Protected Route (with token)
```bash
curl http://localhost:3000/api/auth/check \
  -H "Authorization: Bearer YOUR_JWT_TOKEN_HERE"
```

---

## Postman Collection

Import this to Postman for easy API testing:

```json
{
  "info": {
    "name": "TechStream Portal API",
    "description": "API endpoints for TechStream Portal",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Authentication",
      "item": [
        {
          "name": "Register",
          "request": {
            "method": "POST",
            "url": "{{baseUrl}}/auth/register",
            "body": {
              "mode": "raw",
              "raw": "{\"username\": \"testuser\", \"email\": \"test@example.com\", \"password\": \"password123\"}"
            }
          }
        }
      ]
    }
  ]
}
```

---

*Last Updated: May 12, 2026*  
*API Version: 1.0.0*
