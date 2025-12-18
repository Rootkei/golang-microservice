.PHONY: help build run test docker-build docker-run clean deps lint

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

deps: ## Install dependencies
	go mod download
	go mod tidy

build: ## Build the application
	go build -o bin/api cmd/api/main.go

run: ## Run the application locally
	go run cmd/api/main.go

test: ## Run tests
	go test -v -race -coverprofile=coverage.out ./...
	go tool cover -html=coverage.out -o coverage.html

lint: ## Run linter
	golangci-lint run

docker-build: ## Build Docker image
	docker build -t user-service:latest .

docker-run: ## Run with Docker Compose
	docker-compose up -d

docker-stop: ## Stop Docker Compose
	docker-compose down

docker-logs: ## View Docker logs
	docker-compose logs -f api

clean: ## Clean build artifacts
	rm -rf bin/
	rm -f coverage.out coverage.html
	docker-compose down -v

dev: ## Run in development mode with hot reload
	air

.DEFAULT_GOAL := help
