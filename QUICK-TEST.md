# Quick API Test Commands

## ✅ Your Application is Running!

Server: http://localhost:8080
Database: PostgreSQL (postgres-dev container)

---

## 🧪 Test Commands (Copy & Paste)

### 1. Health Check
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/health"
```

### 2. Create a User
```powershell
$user = @{
    email = "john@example.com"
    name = "John Doe"
    age = 30
    active = $true
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users" -Method Post -Body $user -ContentType "application/json"
```

### 3. Get All Users
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users"
```

### 4. Get User by ID (replace 1 with actual ID)
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/1"
```

### 5. Update User
```powershell
$update = @{
    name = "John Updated"
    age = 31
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/1" -Method Put -Body $update -ContentType "application/json"
```

### 6. Delete User
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/1" -Method Delete
```

### 7. Check Metrics
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/metrics"
```

---

## 🔍 Database Access

### Connect to PostgreSQL
```powershell
docker exec -it postgres-dev psql -U postgres -d userdb
```

### Useful SQL Commands
```sql
-- List all users
SELECT * FROM users;

-- Count users
SELECT COUNT(*) FROM users;

-- Delete all users
DELETE FROM users;

-- Exit
\q
```

---

## 🛑 Stop & Cleanup

### Stop Application
Press `Ctrl+C` in the terminal running `go run cmd/api/main.go`

### Stop PostgreSQL
```powershell
docker stop postgres-dev
docker rm postgres-dev
```

### Or Stop All Docker Containers
```powershell
docker-compose down
```

---

## 🔄 Restart Everything

```powershell
# Start PostgreSQL
docker start postgres-dev

# Start Application
go run cmd/api/main.go
```

---

## 📊 What's Running?

- **API Server**: http://localhost:8080
- **PostgreSQL**: localhost:5432
- **Database**: userdb
- **User**: postgres
- **Password**: postgres

---

## 🎯 Next Steps

1. ✅ Test all API endpoints (use commands above)
2. ✅ Check database with SQL queries
3. ✅ View application logs in terminal
4. ✅ Modify code and restart to see changes
5. ✅ Write unit tests
6. ✅ Deploy to AWS (see DEPLOYMENT.md)

---

## 💡 Pro Tips

- Use **Postman** or **Insomnia** for easier API testing
- Check logs in the terminal for debugging
- Database changes persist until you remove the container
- Use `docker logs postgres-dev` to see database logs
