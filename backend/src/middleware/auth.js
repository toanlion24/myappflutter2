const { verifyToken } = require('../utils/jwt');
const User = require('../models/User');
const { sendError } = require('../utils/response');

/**
 * Authentication middleware
 * Verifies JWT token and attaches user to request
 */
const authenticate = async (req, res, next) => {
  try {
    // Get token from header
    const authHeader = req.headers.authorization;
    
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return sendError(res, 'No token provided', 'UNAUTHORIZED', 401);
    }

    const token = authHeader.substring(7); // Remove 'Bearer ' prefix

    // Verify token
    const decoded = verifyToken(token);

    // Get user from database
    const user = await User.findById(decoded.id).select('-password');
    
    if (!user) {
      return sendError(res, 'User not found', 'UNAUTHORIZED', 401);
    }

    // Attach user to request
    req.user = user;
    next();
  } catch (error) {
    return sendError(res, 'Invalid or expired token', 'UNAUTHORIZED', 401);
  }
};

module.exports = authenticate;
