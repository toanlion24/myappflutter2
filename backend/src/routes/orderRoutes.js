const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const {
  getOrders,
  getOrderById,
  createOrder,
  updateOrderStatus,
  cancelOrder,
  getOrdersByShop,
  payOrder,
  cancelOrderWithRefund,
} = require('../controllers/orderController');

const router = express.Router();

// Validation rules
const createOrderValidation = [
  body('items')
    .isArray({ min: 1 })
    .withMessage('Order items are required'),
  body('items.*.productId')
    .isMongoId()
    .withMessage('Invalid product ID'),
  body('items.*.quantity')
    .isInt({ min: 1 })
    .withMessage('Quantity must be at least 1'),
  body('shippingAddressId')
    .isMongoId()
    .withMessage('Valid shipping address is required'),
  body('shippingFee').optional().isFloat({ min: 0 }).withMessage('Shipping fee must be non-negative'),
  body('tax').optional().isFloat({ min: 0 }).withMessage('Tax must be non-negative'),
  body('paymentMethod')
    .optional()
    .isIn(['cash', 'credit_card', 'bank_transfer', 'e_wallet'])
    .withMessage('Invalid payment method'),
  body('notes').optional().trim(),
];

const updateStatusValidation = [
  body('status')
    .isIn(['pending', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded'])
    .withMessage('Invalid order status'),
];

// Routes (all require authentication)
router.use(authenticate);

router.get('/', getOrders);
router.get('/shop/:shopId', getOrdersByShop);
router.get('/:id', getOrderById);
router.post('/', createOrderValidation, validateRequest, createOrder);
router.put('/:id/status', requireRole(['admin', 'seller']), updateStatusValidation, validateRequest, updateOrderStatus);
router.post('/:id/pay', payOrder);
router.post('/:id/cancel', cancelOrderWithRefund);
router.delete('/:id', cancelOrder);

module.exports = router;
