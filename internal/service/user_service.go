package service

import (
	"context"

	"github.com/yourusername/golang-microservice/internal/models"
	"github.com/yourusername/golang-microservice/internal/repository"
	"go.uber.org/zap"
)

// UserService defines the interface for user business logic
type UserService interface {
	CreateUser(ctx context.Context, req *models.CreateUserRequest) (*models.UserResponse, error)
	GetUser(ctx context.Context, id uint) (*models.UserResponse, error)
	ListUsers(ctx context.Context, limit, offset int) ([]*models.UserResponse, int64, error)
	UpdateUser(ctx context.Context, id uint, req *models.UpdateUserRequest) (*models.UserResponse, error)
	DeleteUser(ctx context.Context, id uint) error
}

// userService implements UserService
type userService struct {
	repo   repository.UserRepository
	logger *zap.Logger
}

// NewUserService creates a new user service
func NewUserService(repo repository.UserRepository, logger *zap.Logger) UserService {
	return &userService{
		repo:   repo,
		logger: logger,
	}
}

// CreateUser creates a new user
func (s *userService) CreateUser(ctx context.Context, req *models.CreateUserRequest) (*models.UserResponse, error) {
	s.logger.Info("Creating user", zap.String("email", req.Email))

	user := &models.User{
		Email:  req.Email,
		Name:   req.Name,
		Age:    req.Age,
		Active: true,
	}

	if req.Active != nil {
		user.Active = *req.Active
	}

	if err := s.repo.Create(ctx, user); err != nil {
		s.logger.Error("Failed to create user", zap.Error(err), zap.String("email", req.Email))
		return nil, err
	}

	s.logger.Info("User created successfully", zap.Uint("user_id", user.ID))
	return user.ToResponse(), nil
}

// GetUser retrieves a user by ID
func (s *userService) GetUser(ctx context.Context, id uint) (*models.UserResponse, error) {
	s.logger.Debug("Getting user", zap.Uint("user_id", id))

	user, err := s.repo.GetByID(ctx, id)
	if err != nil {
		s.logger.Error("Failed to get user", zap.Error(err), zap.Uint("user_id", id))
		return nil, err
	}

	return user.ToResponse(), nil
}

// ListUsers retrieves a list of users
func (s *userService) ListUsers(ctx context.Context, limit, offset int) ([]*models.UserResponse, int64, error) {
	s.logger.Debug("Listing users", zap.Int("limit", limit), zap.Int("offset", offset))

	users, total, err := s.repo.List(ctx, limit, offset)
	if err != nil {
		s.logger.Error("Failed to list users", zap.Error(err))
		return nil, 0, err
	}

	responses := make([]*models.UserResponse, len(users))
	for i, user := range users {
		responses[i] = user.ToResponse()
	}

	return responses, total, nil
}

// UpdateUser updates a user
func (s *userService) UpdateUser(ctx context.Context, id uint, req *models.UpdateUserRequest) (*models.UserResponse, error) {
	s.logger.Info("Updating user", zap.Uint("user_id", id))

	user, err := s.repo.GetByID(ctx, id)
	if err != nil {
		s.logger.Error("Failed to get user for update", zap.Error(err), zap.Uint("user_id", id))
		return nil, err
	}

	// Update fields if provided
	if req.Email != "" {
		user.Email = req.Email
	}
	if req.Name != "" {
		user.Name = req.Name
	}
	if req.Age != nil {
		user.Age = *req.Age
	}
	if req.Active != nil {
		user.Active = *req.Active
	}

	if err := s.repo.Update(ctx, user); err != nil {
		s.logger.Error("Failed to update user", zap.Error(err), zap.Uint("user_id", id))
		return nil, err
	}

	s.logger.Info("User updated successfully", zap.Uint("user_id", id))
	return user.ToResponse(), nil
}

// DeleteUser deletes a user
func (s *userService) DeleteUser(ctx context.Context, id uint) error {
	s.logger.Info("Deleting user", zap.Uint("user_id", id))

	if err := s.repo.Delete(ctx, id); err != nil {
		s.logger.Error("Failed to delete user", zap.Error(err), zap.Uint("user_id", id))
		return err
	}

	s.logger.Info("User deleted successfully", zap.Uint("user_id", id))
	return nil
}
