const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const {
  createPayment,
  verifyPayment,
  refundPayment,
  getPayment,
} = require('../controllers/paymentController');

const router = express.Router();

// Validation rules
const createPaymentValidation = [
  body('orderId').isMongoId().withMessage('Valid order ID is required'),
  body('gateway')
    .isIn(['momo', 'vnpay', 'zalopay', 'stripe', 'cod'])
    .withMessage('Invalid payment gateway'),
];

const verifyPaymentValidation = [
  body('paymentId').isMongoId().withMessage('Valid payment ID is required'),
  body('gateway').optional().isIn(['momo', 'vnpay', 'zalopay', 'stripe', 'cod']),
];

const refundPaymentValidation = [
  body('amount').optional().isFloat({ min: 0 }).withMessage('Refund amount must be non-negative'),
];

// Routes (all require authentication)
router.use(authenticate);

// Create payment
router.post('/', createPaymentValidation, validateRequest, createPayment);

// Verify payment (webhook)
router.post('/verify', verifyPaymentValidation, validateRequest, verifyPayment);

// Get payment details
router.get('/:paymentId', getPayment);

// Refund payment (admin only)
router.post(
  '/:paymentId/refund',
  requireRole('admin'),
  refundPaymentValidation,
  validateRequest,
  refundPayment
);

module.exports = router;
