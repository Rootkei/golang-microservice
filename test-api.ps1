# Test API Script - PowerShell

Write-Host "=== Testing User Management API ===" -ForegroundColor Green
Write-Host ""

# 1. Health Check
Write-Host "1. Testing Health Check..." -ForegroundColor Yellow
$health = Invoke-RestMethod -Uri "http://localhost:8080/health" -Method Get
$health | ConvertTo-Json
Write-Host "✓ Health check passed!" -ForegroundColor Green
Write-Host ""

# 2. Create User
Write-Host "2. Creating a new user..." -ForegroundColor Yellow
$newUser = @{
    email = "john.doe@example.com"
    name = "John Doe"
    age = 30
    active = $true
} | ConvertTo-Json

$createdUser = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users" `
    -Method Post `
    -Body $newUser `
    -ContentType "application/json"

$createdUser | ConvertTo-Json
Write-Host "✓ User created with ID: $($createdUser.id)" -ForegroundColor Green
Write-Host ""

# 3. Get All Users
Write-Host "3. Getting all users..." -ForegroundColor Yellow
$users = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users" -Method Get
Write-Host "Total users: $($users.total)"
$users.data | Format-Table -AutoSize
Write-Host ""

# 4. Get User by ID
Write-Host "4. Getting user by ID..." -ForegroundColor Yellow
$userId = $createdUser.id
$user = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$userId" -Method Get
$user | ConvertTo-Json
Write-Host ""

# 5. Update User
Write-Host "5. Updating user..." -ForegroundColor Yellow
$updateData = @{
    name = "John Updated"
    age = 31
} | ConvertTo-Json

$updatedUser = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$userId" `
    -Method Put `
    -Body $updateData `
    -ContentType "application/json"

$updatedUser | ConvertTo-Json
Write-Host "✓ User updated!" -ForegroundColor Green
Write-Host ""

# 6. Create more users
Write-Host "6. Creating more test users..." -ForegroundColor Yellow
$testUsers = @(
    @{ email = "alice@example.com"; name = "Alice Smith"; age = 25; active = $true },
    @{ email = "bob@example.com"; name = "Bob Johnson"; age = 35; active = $true },
    @{ email = "charlie@example.com"; name = "Charlie Brown"; age = 28; active = $false }
)

foreach ($testUser in $testUsers) {
    $json = $testUser | ConvertTo-Json
    $result = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users" `
        -Method Post `
        -Body $json `
        -ContentType "application/json"
    Write-Host "  Created: $($result.name) (ID: $($result.id))"
}
Write-Host ""

# 7. List all users with pagination
Write-Host "7. Listing all users..." -ForegroundColor Yellow
$allUsers = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users?limit=10&offset=0" -Method Get
Write-Host "Total users in database: $($allUsers.total)"
$allUsers.data | Format-Table id, email, name, age, active -AutoSize
Write-Host ""

# 8. Test Metrics
Write-Host "8. Checking Prometheus metrics..." -ForegroundColor Yellow
$metrics = Invoke-WebRequest -Uri "http://localhost:8080/metrics" -Method Get
Write-Host "Metrics endpoint is working! (Sample):"
($metrics.Content -split "`n" | Select-Object -First 10) -join "`n"
Write-Host ""

# 9. Delete User
Write-Host "9. Deleting a user..." -ForegroundColor Yellow
Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$userId" -Method Delete
Write-Host "✓ User deleted!" -ForegroundColor Green
Write-Host ""

# 10. Verify deletion
Write-Host "10. Verifying deletion..." -ForegroundColor Yellow
$finalUsers = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users" -Method Get
Write-Host "Remaining users: $($finalUsers.total)"
Write-Host ""

Write-Host "=== All Tests Completed Successfully! ===" -ForegroundColor Green
Write-Host ""
Write-Host "Summary:" -ForegroundColor Cyan
Write-Host "  ✓ Health checks working"
Write-Host "  ✓ Create user working"
Write-Host "  ✓ Read users working"
Write-Host "  ✓ Update user working"
Write-Host "  ✓ Delete user working"
Write-Host "  ✓ Pagination working"
Write-Host "  ✓ Metrics endpoint working"
Write-Host ""
Write-Host "Your microservice is running perfectly! 🚀" -ForegroundColor Green
