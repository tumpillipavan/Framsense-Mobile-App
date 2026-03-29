# FarmSense - Backend API Integration Guide

This document describes the API endpoints and integration requirements for the Django backend to work with the Flutter mobile app.

## 📡 API Overview

**Base URL:** `http://your-django-backend.com/api`

**Authentication:** JWT Bearer Tokens

**Content-Type:** `application/json`

## 🔐 Authentication Endpoints

### Login
**Endpoint:** `POST /auth/login`

**Request:**
```json
{
  "email": "farmer@example.com",
  "password": "testpass123"
}
```

**Response (200 OK):**
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "email": "farmer@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "farm_name": "Green Farm",
    "phone_number": "+919876543210",
    "profile_image": "https://...",
    "created_at": "2025-01-15T10:30:00Z"
  }
}
```

### Register
**Endpoint:** `POST /auth/register`

**Request:**
```json
{
  "email": "farmer@example.com",
  "password": "testpass123",
  "first_name": "John",
  "last_name": "Doe",
  "farm_name": "Green Farm",
  "phone_number": "+919876543210"
}
```

**Response (201 Created):**
Same as login response

### Refresh Token
**Endpoint:** `POST /auth/refresh`

**Request:**
```json
{
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9..."
}
```

**Response (200 OK):**
```json
{
  "access_token": "new_access_token_here",
  "refresh_token": "new_refresh_token_here"
}
```

## 🐄 Livestock Management Endpoints

### Get All Livestock
**Endpoint:** `GET /livestock?page=1&page_size=20&search=COW`

**Headers:** `Authorization: Bearer {access_token}`

**Query Parameters:**
- `page` (optional): Page number, default 1
- `page_size` (optional): Items per page, default 20
- `search` (optional): Search by tag_id or breed

**Response (200 OK):**
```json
{
  "count": 42,
  "next": "http://api.example.com/livestock?page=2",
  "previous": null,
  "results": [
    {
      "id": 1,
      "tag_id": "COW-001",
      "breed": "Holstein",
      "age": 36,
      "weight": 550.5,
      "health_status": "healthy",
      "is_vaccinated": true,
      "date_of_birth": "2021-06-15",
      "last_checkup_date": "2025-02-08",
      "notes": "High milk production cow",
      "created_at": "2025-01-10T08:00:00Z",
      "updated_at": "2025-02-10T10:30:00Z"
    }
  ]
}
```

### Get Livestock by ID
**Endpoint:** `GET /livestock/{id}`

**Response:** Single livestock object (same as in list)

### Create Livestock
**Endpoint:** `POST /livestock`

**Request:**
```json
{
  "tag_id": "COW-101",
  "breed": "Jersey",
  "age": 24,
  "weight": 420.0,
  "health_status": "healthy",
  "is_vaccinated": true,
  "date_of_birth": "2022-06-20",
  "notes": "New acquisition"
}
```

**Response (201 Created):** Created livestock object

### Update Livestock
**Endpoint:** `PUT /livestock/{id}`

**Request:** Same as create

**Response (200 OK):** Updated livestock object

### Delete Livestock
**Endpoint:** `DELETE /livestock/{id}`

**Response (204 No Content):** Empty

## 🌾 Feed Management Endpoints

### Get Feed Records
**Endpoint:** `GET /feed?livestock_id=1&page=1&page_size=20`

**Response (200 OK):**
```json
{
  "count": 95,
  "next": "http://api.example.com/feed?page=2",
  "previous": null,
  "results": [
    {
      "id": 1,
      "livestock_id": 1,
      "feed_type": "Hay",
      "quantity": 25.5,
      "date": "2025-02-10",
      "notes": "Premium quality hay",
      "created_at": "2025-02-10T09:00:00Z"
    }
  ]
}
```

### Add Feed Record
**Endpoint:** `POST /feed`

**Request:**
```json
{
  "livestock_id": 1,
  "feed_type": "Grain",
  "quantity": 15.5,
  "date": "2025-02-10",
  "notes": "Afternoon feeding"
}
```

**Response (201 Created):** Created feed record

### Delete Feed Record
**Endpoint:** `DELETE /feed/{id}`

**Response (204 No Content):** Empty

## 🥛 Milk Yield Endpoints

### Get Yield Records
**Endpoint:** `GET /yield?livestock_id=1&page=1&page_size=20`

**Response (200 OK):**
```json
{
  "count": 120,
  "next": "...",
  "previous": null,
  "results": [
    {
      "id": 1,
      "livestock_id": 1,
      "quantity": 18.5,
      "date": "2025-02-10",
      "quality": "A",
      "notes": "Good quality milk",
      "created_at": "2025-02-10T06:00:00Z"
    }
  ]
}
```

### Get Yield Statistics
**Endpoint:** `GET /yield/stats/{livestock_id}`

**Response (200 OK):**
```json
{
  "average_yield": 18.2,
  "max_yield": 22.5,
  "min_yield": 14.3,
  "total_yield": 2186.4,
  "record_count": 120,
  "last_record_date": "2025-02-10T06:00:00Z"
}
```

### Add Yield Record
**Endpoint:** `POST /yield`

**Request:**
```json
{
  "livestock_id": 1,
  "quantity": 18.5,
  "date": "2025-02-10",
  "quality": "A",
  "notes": "Excellent quality"
}
```

**Response (201 Created):** Created yield record

### Delete Yield Record
**Endpoint:** `DELETE /yield/{id}`

**Response (204 No Content):** Empty

## 💊 Drug & AMU Endpoints

### Get Drug Records
**Endpoint:** `GET /drug?livestock_id=1&page=1&page_size=20`

**Response (200 OK):**
```json
{
  "count": 45,
  "next": "...",
  "previous": null,
  "results": [
    {
      "id": 1,
      "livestock_id": 1,
      "drug_name": "Amoxicillin",
      "dosage": 500.0,
      "frequency": "twice daily",
      "start_date": "2025-02-05",
      "end_date": null,
      "reason": "Respiratory infection",
      "notes": "Monitor closely",
      "created_at": "2025-02-05T10:00:00Z"
    }
  ]
}
```

### Get AMU Statistics
**Endpoint:** `GET /drug/amu-stats`

**Response (200 OK):**
```json
{
  "total_usage": 78.0,
  "percentage_of_threshold": 78.0,
  "is_above_threshold": true,
  "high_usage_drugs": ["Amoxicillin", "Tetracycline"],
  "last_usage_date": "2025-02-10T10:30:00Z"
}
```

### Add Drug Record
**Endpoint:** `POST /drug`

**Request:**
```json
{
  "livestock_id": 1,
  "drug_name": "Tetracycline",
  "dosage": 250.0,
  "frequency": "once daily",
  "start_date": "2025-02-08",
  "end_date": "2025-02-15",
  "reason": "Mastitis",
  "notes": "Daily monitoring required"
}
```

**Response (201 Created):** Created drug record

### Delete Drug Record
**Endpoint:** `DELETE /drug/{id}`

**Response (204 No Content):** Empty

## 🤖 AI Insights Endpoints

### Get Farm Summary
**Endpoint:** `GET /insights/summary`

**Response (200 OK):**
```json
{
  "total_livestock": 42,
  "healthy_count": 38,
  "sick_count": 2,
  "total_milk_yield": 245.8,
  "average_milk_yield": 18.2,
  "active_antibiotics": 5,
  "amu_percentage": 78.0,
  "critical_insights": [
    {
      "id": 1,
      "livestock_id": 1,
      "insight_type": "health",
      "title": "Low Milk Yield Detected",
      "description": "Cow #123 showing reduced yield for 5 days",
      "severity": "high",
      "recommendation": "Schedule veterinary checkup",
      "is_resolved": false,
      "created_at": "2025-02-08T10:00:00Z"
    }
  ],
  "last_updated": "2025-02-10T14:30:00Z"
}
```

### Get Dashboard Stats
**Endpoint:** `GET /insights/dashboard`

**Response (200 OK):**
```json
{
  "total_milk_today": 245.5,
  "total_active_treatments": 5,
  "pending_alerts": 3,
  "livestock_health_score": 92.5
}
```

### Get Critical Insights
**Endpoint:** `GET /insights/critical`

**Response (200 OK):**
```json
[
  {
    "id": 1,
    "livestock_id": 1,
    "insight_type": "health",
    "title": "Urgent: High Antibiotic Usage",
    "description": "Farm-wide usage at 78% of monthly threshold",
    "severity": "high",
    "recommendation": "Review and optimize treatment protocols",
    "is_resolved": false,
    "created_at": "2025-02-10T14:00:00Z"
  }
]
```

### Get Livestock Insights
**Endpoint:** `GET /insights?livestock_id=1&page=1&page_size=20`

**Response:** Paginated insights for specific livestock

## 📋 Health Status Enums

```
health_status values:
- "healthy"
- "sick"
- "recovering"
- "quarantine"
```

```
insight_type values:
- "health"
- "productivity"
- "nutrition"
- "management"
```

```
severity values:
- "low"
- "medium"
- "high"
```

```
quality values:
- "A"
- "B"
- "C"
```

## 🔄 Pagination

All list endpoints support pagination:

**Query Parameters:**
- `page` - Page number (1-indexed)
- `page_size` - Items per page

**Response Format:**
```json
{
  "count": <total_items>,
  "next": "<url_to_next_page>",
  "previous": "<url_to_previous_page>",
  "results": [...]
}
```

## 🛡️ Error Handling

### Standard Error Response

```json
{
  "error": "Unauthorized",
  "message": "Invalid credentials",
  "code": "INVALID_CREDENTIALS"
}
```

### HTTP Status Codes

- `200 OK` - Success
- `201 Created` - Resource created
- `204 No Content` - Delete success
- `400 Bad Request` - Invalid input
- `401 Unauthorized` - Missing/invalid token
- `403 Forbidden` - Permission denied
- `404 Not Found` - Resource not found
- `500 Internal Server Error` - Server error

## 📝 Request/Response Notes

1. **DateTime Format:** Always use ISO 8601 format (`YYYY-MM-DDTHH:MM:SSZ`)
2. **Dates:** Use `YYYY-MM-DD` format for date-only fields
3. **Decimal Numbers:** Always send as decimals (e.g., `550.5` not `"550.5"`)
4. **Authorization Header:** `Authorization: Bearer your_access_token_here`
5. **Content-Type:** Always `application/json`

## 🧪 Testing with Postman

1. Import endpoints into Postman
2. Set base URL as environment variable
3. For auth endpoints: Save tokens to environment after login
4. Use `{{access_token}}` in Authorization header for protected endpoints
5. Test all CRUD operations

## ✅ Implementation Checklist

- [ ] Implement JWT authentication
- [ ] Create livestock CRUD endpoints
- [ ] Create feed management endpoints
- [ ] Create milk yield tracking
- [ ] Create drug/AMU tracking
- [ ] Implement AI insights generation
- [ ] Set up error handling
- [ ] Implement pagination
- [ ] Add request validation
- [ ] Set up CORS for mobile app
- [ ] Add rate limiting
- [ ] Implement logging

## 🚀 Django Backend Setup (Quick Reference)

```bash
# Create virtualenv
python -m venv venv
venv\Scripts\activate

# Install dependencies
pip install django djangorestframework django-cors-headers pyjwt

# Create Django project
django-admin startproject farmsense_backend
cd farmsense_backend

# Create apps
python manage.py startapp auth
python manage.py startapp livestock
python manage.py startapp feed
python manage.py startapp yield
python manage.py startapp drugs
python manage.py startapp insights

# Run migrations
python manage.py makemigrations
python manage.py migrate

# Start server
python manage.py runserver 0.0.0.0:8000
```

---

**Last Updated:** February 2026

For more details on implementing specific endpoints, refer to Django REST Framework documentation.
