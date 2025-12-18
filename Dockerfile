# Multi-stage build for Go application
FROM golang:1.24-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git ca-certificates tzdata

# Set working directory
WORKDIR /app

# Copy go mod files
COPY go.mod go.sum ./

# Download dependencies
RUN go mod download

# Copy source code
COPY . .

# Build the application
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -a -installsuffix cgo \
    -ldflags='-w -s -extldflags "-static"' \
    -o /app/bin/api ./cmd/api

# Stage 2: Runtime
FROM scratch

# Copy CA certificates for HTTPS
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

# Copy timezone data
COPY --from=builder /usr/share/zoneinfo /usr/share/zoneinfo

# Copy the binary
COPY --from=builder /app/bin/api /api

# Expose port
EXPOSE 8080

# Set environment variables
ENV SERVER_PORT=8080 \
    ENVIRONMENT=production \
    LOG_FORMAT=json \
    LOG_LEVEL=info

# Run the application
ENTRYPOINT ["/api"]
