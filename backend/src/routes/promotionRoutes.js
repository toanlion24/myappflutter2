const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const {
  getPromotions,
  getPromotionByCode,
  validatePromotionCode,
  validateVoucherCode,
  createPromotion,
  updatePromotion,
} = require('../controllers/promotionController');

const router = express.Router();

// Validation rules
const validatePromotionCodeValidation = [
  body('code').trim().notEmpty().withMessage('Promotion code is required'),
  body('cartTotal').optional().isFloat({ min: 0 }).withMessage('Cart total must be non-negative'),
  body('cartItems').optional().isArray().withMessage('Cart items must be an array'),
];

const validateVoucherCodeValidation = [
  body('code').trim().notEmpty().withMessage('Voucher code is required'),
  body('cartTotal').optional().isFloat({ min: 0 }).withMessage('Cart total must be non-negative'),
];

const createPromotionValidation = [
  body('code').trim().notEmpty().withMessage('Promotion code is required'),
  body('name').trim().notEmpty().withMessage('Promotion name is required'),
  body('type').isIn(['percentage', 'fixed', 'free_shipping']).withMessage('Invalid promotion type'),
  body('value').isFloat({ min: 0 }).withMessage('Value must be non-negative'),
  body('minPurchase').optional().isFloat({ min: 0 }),
  body('maxDiscount').optional().isFloat({ min: 0 }),
  body('startDate').isISO8601().withMessage('Valid start date is required'),
  body('endDate').isISO8601().withMessage('Valid end date is required'),
  body('usageLimit').optional().isInt({ min: 0 }),
];

const updatePromotionValidation = [
  body('name').optional().trim().notEmpty(),
  body('type').optional().isIn(['percentage', 'fixed', 'free_shipping']),
  body('value').optional().isFloat({ min: 0 }),
  body('minPurchase').optional().isFloat({ min: 0 }),
  body('maxDiscount').optional().isFloat({ min: 0 }),
  body('startDate').optional().isISO8601(),
  body('endDate').optional().isISO8601(),
  body('usageLimit').optional().isInt({ min: 0 }),
  body('isActive').optional().isBoolean(),
];

// Public routes
router.get('/', getPromotions);
router.get('/code/:code', getPromotionByCode);
router.post('/validate', validatePromotionCodeValidation, validateRequest, validatePromotionCode);

// Protected routes
router.post(
  '/voucher/validate',
  authenticate,
  validateVoucherCodeValidation,
  validateRequest,
  validateVoucherCode
);

// Admin routes
router.post(
  '/',
  authenticate,
  requireRole('admin'),
  createPromotionValidation,
  validateRequest,
  createPromotion
);

router.put(
  '/:id',
  authenticate,
  requireRole('admin'),
  updatePromotionValidation,
  validateRequest,
  updatePromotion
);

module.exports = router;
