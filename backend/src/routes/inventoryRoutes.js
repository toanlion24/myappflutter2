const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const {
  getVariantStock,
  getVariantTransactions,
  restockVariant,
  adjustVariantStock,
} = require('../controllers/inventoryController');

const router = express.Router();

// Validation rules
const restockValidation = [
  body('quantity').isInt({ min: 1 }).withMessage('Quantity must be a positive integer'),
  body('notes').optional().trim(),
];

const adjustStockValidation = [
  body('quantity').isInt().withMessage('Quantity must be an integer'),
  body('reason').optional().trim(),
];

// Routes (all require authentication)
router.use(authenticate);

// Get variant stock info
router.get('/variants/:variantId', getVariantStock);

// Get variant transactions
router.get('/variants/:variantId/transactions', getVariantTransactions);

// Restock variant (require seller or admin)
router.post(
  '/variants/:variantId/restock',
  requireRole(['admin', 'seller']),
  restockValidation,
  validateRequest,
  restockVariant
);

// Adjust variant stock (require seller or admin)
router.post(
  '/variants/:variantId/adjust',
  requireRole(['admin', 'seller']),
  adjustStockValidation,
  validateRequest,
  adjustVariantStock
);

module.exports = router;
