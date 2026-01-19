const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const {
  getShippingMethods,
  calculateShippingFee,
  createShipment,
  trackShipment,
  getShipmentByOrderId,
  cancelShipment,
} = require('../controllers/shippingController');

const router = express.Router();

// Validation rules
const calculateShippingFeeValidation = [
  body('shippingMethodId').isMongoId().withMessage('Valid shipping method ID is required'),
  body('fromAddress').isObject().withMessage('From address is required'),
  body('toAddress').isObject().withMessage('To address is required'),
  body('weight').isFloat({ min: 0.1 }).withMessage('Valid weight is required'),
  body('dimensions').optional().isObject(),
];

const createShipmentValidation = [
  body('orderId').isMongoId().withMessage('Valid order ID is required'),
  body('shippingMethodId').isMongoId().withMessage('Valid shipping method ID is required'),
  body('fromAddress').isObject().withMessage('From address is required'),
  body('toAddress').isObject().withMessage('To address is required'),
  body('weight').isFloat({ min: 0.1 }).withMessage('Valid weight is required'),
  body('dimensions').optional().isObject(),
];

// Public routes
router.get('/methods', getShippingMethods);
router.get('/track/:trackingNumber', trackShipment);

// Protected routes
router.use(authenticate);

router.post(
  '/calculate',
  calculateShippingFeeValidation,
  validateRequest,
  calculateShippingFee
);

router.post(
  '/create',
  createShipmentValidation,
  validateRequest,
  createShipment
);

router.get('/order/:orderId', getShipmentByOrderId);

router.post('/:shipmentId/cancel', cancelShipment);

module.exports = router;
