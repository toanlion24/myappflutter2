const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole, requireShopOwner, requireShopAccess } = require('../middleware/permissions');
const {
  getShops,
  getShopById,
  createShop,
  updateShop,
  deleteShop,
  getShopAnalytics,
} = require('../controllers/shopController');

const router = express.Router();

// Validation rules
const createShopValidation = [
  body('name').trim().notEmpty().withMessage('Shop name is required'),
  body('description').optional().trim(),
  body('logoUrl').optional().isURL().withMessage('Invalid logo URL'),
  body('settings').optional().isObject().withMessage('Settings must be an object'),
];

const updateShopValidation = [
  body('name').optional().trim().notEmpty().withMessage('Shop name cannot be empty'),
  body('description').optional().trim(),
  body('logoUrl').optional().isURL().withMessage('Invalid logo URL'),
  body('isActive').optional().isBoolean().withMessage('isActive must be a boolean'),
  body('settings').optional().isObject().withMessage('Settings must be an object'),
];

// Public routes
router.get('/', getShops);
router.get('/:id', getShopById);

// Protected routes - require authentication
router.post(
  '/',
  authenticate,
  requireRole('seller'),
  createShopValidation,
  validateRequest,
  createShop
);

router.put(
  '/:id',
  authenticate,
  requireShopAccess('id'),
  updateShopValidation,
  validateRequest,
  updateShop
);

router.delete('/:id', authenticate, requireShopAccess('id'), deleteShop);

router.get('/:id/analytics', authenticate, requireShopAccess('id'), getShopAnalytics);

module.exports = router;
