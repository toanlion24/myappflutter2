const { sendError } = require('../utils/response');
const Shop = require('../models/Shop');

/**
 * Require user to have one of the specified roles
 * @param {String|Array<String>} roles - Role(s) required
 */
const requireRole = (roles) => {
  const allowedRoles = Array.isArray(roles) ? roles : [roles];
  
  return (req, res, next) => {
    if (!req.user) {
      return sendError(res, 'Authentication required', 'UNAUTHORIZED', 401);
    }

    const userRole = req.user.role || 'buyer';
    const isAdmin = req.user.isAdmin || userRole === 'admin';

    // Admin has access to everything
    if (isAdmin) {
      return next();
    }

    // Check if user has required role
    if (!allowedRoles.includes(userRole)) {
      return sendError(
        res,
        `Access denied. Required role: ${allowedRoles.join(' or ')}`,
        'FORBIDDEN',
        403
      );
    }

    next();
  };
};

/**
 * Require user to have a specific permission
 * @param {String} permission - Permission required
 */
const requirePermission = (permission) => {
  return (req, res, next) => {
    if (!req.user) {
      return sendError(res, 'Authentication required', 'UNAUTHORIZED', 401);
    }

    if (!req.user.hasPermission(permission)) {
      return sendError(
        res,
        `Access denied. Required permission: ${permission}`,
        'FORBIDDEN',
        403
      );
    }

    next();
  };
};

/**
 * Require user to be a shop owner
 * Checks if user has a shopId
 */
const requireShopOwner = async (req, res, next) => {
  try {
    if (!req.user) {
      return sendError(res, 'Authentication required', 'UNAUTHORIZED', 401);
    }

    const isAdmin = req.user.isAdmin || req.user.role === 'admin';
    if (isAdmin) {
      return next();
    }

    if (req.user.role !== 'seller') {
      return sendError(res, 'Access denied. Seller role required', 'FORBIDDEN', 403);
    }

    if (!req.user.shopId) {
      return sendError(res, 'You do not have a shop. Please create one first', 'FORBIDDEN', 403);
    }

    next();
  } catch (error) {
    return sendError(res, 'Error checking shop ownership', 'SERVER_ERROR', 500);
  }
};

/**
 * Require user to have access to a specific shop
 * Can be shop owner or admin
 * @param {String} shopIdParam - Name of the parameter containing shopId (default: 'id')
 */
const requireShopAccess = (shopIdParam = 'id') => {
  return async (req, res, next) => {
    try {
      if (!req.user) {
        return sendError(res, 'Authentication required', 'UNAUTHORIZED', 401);
      }

      const shopId = req.params[shopIdParam] || req.body.shopId;
      
      if (!shopId) {
        return sendError(res, 'Shop ID is required', 'BAD_REQUEST', 400);
      }

      // Admin has access to all shops
      const isAdmin = req.user.isAdmin || req.user.role === 'admin';
      if (isAdmin) {
        return next();
      }

      // Check if user can manage this shop
      if (!req.user.canManageShop(shopId)) {
        return sendError(
          res,
          'Access denied. You do not have permission to manage this shop',
          'FORBIDDEN',
          403
        );
      }

      // Verify shop exists
      const shop = await Shop.findById(shopId);
      if (!shop) {
        return sendError(res, 'Shop not found', 'NOT_FOUND', 404);
      }

      // Attach shop to request for convenience
      req.shop = shop;
      next();
    } catch (error) {
      return sendError(res, 'Error checking shop access', 'SERVER_ERROR', 500);
    }
  };
};

module.exports = {
  requireRole,
  requirePermission,
  requireShopOwner,
  requireShopAccess,
};
