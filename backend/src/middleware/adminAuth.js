const authenticate = require('./auth');
const { sendError } = require('../utils/response');

/**
 * Admin authentication middleware
 * Requires user to be authenticated AND be an admin
 */
const adminAuth = (req, res, next) => {
  authenticate(req, res, () => {
    if (!req.user || !req.user.isAdmin) {
      return sendError(res, 'Admin access required', 'FORBIDDEN', 403);
    }
    next();
  });
};

module.exports = adminAuth;
