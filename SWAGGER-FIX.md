# Quick Fix - Test Swagger

Bạn đang gặp lỗi 404 với Swagger. Hãy thử các bước sau:

## 1. Kiểm tra URL chính xác

Thử các URL sau:
```
http://localhost:8080/swagger/
http://localhost:8080/swagger/index.html
```

## 2. Test JSON endpoint
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/swagger/doc.json"
```

## 3. Nếu vẫn lỗi, restart lại app

```powershell
# Stop app (Ctrl+C)
# Chạy lại
go run cmd/api/main.go
```

## 4. Kiểm tra logs

Xem terminal đang chạy `go run` để xem có lỗi gì không.

## 5. Alternative: Access docs trực tiếp

Mở file này trong browser:
```
file:///c:/Mine/test/golang-microservice/docs/swagger.yaml
```

Hoặc xem JSON:
```
file:///c:/Mine/test/golang-microservice/docs/swagger.json
```

Sau đó paste vào https://editor.swagger.io để xem UI.
