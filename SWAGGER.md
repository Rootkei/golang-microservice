# Swagger API Documentation

## 🎯 Overview

Swagger/OpenAPI documentation has been added to the microservice for interactive API documentation and testing.

## 📍 Access Swagger UI

**URL**: http://localhost:8080/swagger/index.html

## 🔄 Regenerate Documentation

After making changes to API annotations, regenerate the docs:

```bash
swag init -g cmd/api/main.go -o docs
```

## 📝 Swagger Annotations

All API endpoints have been documented with Swagger annotations:

### General API Information
- **Title**: User Management Microservice API
- **Version**: 1.0
- **Base Path**: /api/v1
- **Host**: localhost:8080

### Documented Endpoints

#### Users
- `POST /api/v1/users` - Create a new user
- `GET /api/v1/users` - List all users (with pagination)
- `GET /api/v1/users/{id}` - Get user by ID
- `PUT /api/v1/users/{id}` - Update user
- `DELETE /api/v1/users/{id}` - Delete user

## 🧪 Testing with Swagger UI

1. **Open Swagger UI**
   ```
   http://localhost:8080/swagger/index.html
   ```

2. **Try Out Endpoints**
   - Click on any endpoint
   - Click "Try it out"
   - Fill in parameters/body
   - Click "Execute"
   - View response

3. **Example: Create User**
   - Expand `POST /api/v1/users`
   - Click "Try it out"
   - Modify the request body:
   ```json
   {
     "email": "swagger@example.com",
     "name": "Swagger Test",
     "age": 25,
     "active": true
   }
   ```
   - Click "Execute"
   - See the response with created user

## 📦 Generated Files

```
docs/
├── docs.go          # Go documentation
├── swagger.json     # OpenAPI JSON spec
└── swagger.yaml     # OpenAPI YAML spec
```

## 🔧 Customization

### Update API Information

Edit annotations in `cmd/api/main.go`:

```go
// @title User Management Microservice API
// @version 1.0
// @description Production-ready microservice for user management
// @host localhost:8080
// @BasePath /api/v1
```

### Add Endpoint Documentation

Add annotations above handler functions:

```go
// @Summary Create a new user
// @Description Create a new user with the provided information
// @Tags users
// @Accept json
// @Produce json
// @Param user body models.CreateUserRequest true "User creation request"
// @Success 201 {object} models.UserResponse
// @Failure 400 {object} ErrorResponse
// @Router /users [post]
func (h *UserHandler) CreateUser(c *gin.Context) {
    // ...
}
```

## 🌐 Export API Specification

### JSON Format
```bash
# Access at:
http://localhost:8080/swagger/doc.json
```

### YAML Format
```bash
# File location:
docs/swagger.yaml
```

## 🚀 Production Deployment

### Disable Swagger in Production

Add environment check in `main.go`:

```go
// Only enable Swagger in development
if cfg.Server.Environment != "production" {
    router.GET("/swagger/*any", ginSwagger.WrapHandler(swaggerFiles.Handler))
}
```

### Or Use Basic Auth

```go
authorized := router.Group("/swagger", gin.BasicAuth(gin.Accounts{
    "admin": "secret-password",
}))
authorized.GET("/*any", ginSwagger.WrapHandler(swaggerFiles.Handler))
```

## 📚 Swagger Annotation Reference

### Common Annotations

| Annotation | Description | Example |
|------------|-------------|---------|
| `@Summary` | Short description | `@Summary Get user by ID` |
| `@Description` | Detailed description | `@Description Get detailed user info` |
| `@Tags` | Group endpoints | `@Tags users` |
| `@Accept` | Request content type | `@Accept json` |
| `@Produce` | Response content type | `@Produce json` |
| `@Param` | Parameter definition | `@Param id path int true "User ID"` |
| `@Success` | Success response | `@Success 200 {object} UserResponse` |
| `@Failure` | Error response | `@Failure 404 {object} ErrorResponse` |
| `@Router` | Route path | `@Router /users/{id} [get]` |

### Parameter Types

- `path` - URL path parameter
- `query` - Query string parameter
- `body` - Request body
- `header` - HTTP header
- `formData` - Form data

## 🎨 Swagger UI Features

- **Interactive Testing**: Test APIs directly from browser
- **Request/Response Examples**: See sample data
- **Schema Validation**: Validate request bodies
- **Authentication**: Test with auth tokens
- **Download Spec**: Export OpenAPI specification

## 🔗 Useful Links

- Swagger UI: http://localhost:8080/swagger/index.html
- JSON Spec: http://localhost:8080/swagger/doc.json
- [Swaggo Documentation](https://github.com/swaggo/swag)
- [OpenAPI Specification](https://swagger.io/specification/)

---

**Note**: Remember to regenerate docs after modifying API annotations!

```bash
swag init -g cmd/api/main.go -o docs
```
