const { sendError } = require('../utils/response');

/**
 * Centralized error handling middleware
 */
const errorHandler = (err, req, res, next) => {
  console.error('Error:', err);

  // Mongoose validation error
  if (err.name === 'ValidationError') {
    const errors = Object.values(err.errors).map((e) => ({
      field: e.path,
      message: e.message,
    }));
    return sendError(res, 'Validation failed', 'VALIDATION_ERROR', 400, errors);
  }

  // Mongoose duplicate key error
  if (err.code === 11000) {
    const field = Object.keys(err.keyPattern)[0];
    return sendError(res, `${field} already exists`, 'DUPLICATE_ERROR', 409);
  }

  // Mongoose cast error (invalid ObjectId)
  if (err.name === 'CastError') {
    return sendError(res, 'Invalid ID format', 'NOT_FOUND', 404);
  }

  // JWT errors
  if (err.name === 'JsonWebTokenError') {
    return sendError(res, 'Invalid token', 'UNAUTHORIZED', 401);
  }

  if (err.name === 'TokenExpiredError') {
    return sendError(res, 'Token expired', 'UNAUTHORIZED', 401);
  }

  // Default error
  const message = err.message || 'Internal server error';
  const statusCode = err.statusCode || 500;
  const code = err.code || 'SERVER_ERROR';

  sendError(res, message, code, statusCode);
};

module.exports = errorHandler;
