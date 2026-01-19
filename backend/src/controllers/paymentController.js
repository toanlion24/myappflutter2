const Payment = require('../models/Payment');
const Order = require('../models/Order');
const { PaymentGatewayFactory } = require('../services/paymentGatewayService');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Create payment request
 */
const createPayment = async (req, res, next) => {
  try {
    const user = req.user;
    const { orderId, gateway } = req.body;

    if (!isValidObjectId(orderId)) {
      return sendError(res, 'Invalid order ID', 'VALIDATION_ERROR', 400);
    }

    const validGateways = ['momo', 'vnpay', 'zalopay', 'stripe', 'cod'];
    if (!validGateways.includes(gateway)) {
      return sendError(res, 'Invalid payment gateway', 'VALIDATION_ERROR', 400);
    }

    // Get order
    const order = await Order.findById(orderId);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check permission
    if (order.userId.toString() !== user._id.toString() && !user.isAdmin) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    // Check if payment already exists
    const existingPayment = await Payment.findOne({ orderId });
    if (existingPayment && existingPayment.status === 'paid') {
      return sendError(res, 'Order already paid', 'DUPLICATE_ERROR', 409);
    }

    // Get gateway config from environment
    const gatewayConfig = _getGatewayConfig(gateway);

    // Create gateway instance
    const paymentGateway = PaymentGatewayFactory.createGateway(gateway, gatewayConfig);

    // Create payment request
    const paymentResult = await paymentGateway.createPayment(order, order.total);

    // Create payment record
    const payment = new Payment({
      orderId: order._id,
      gateway,
      amount: order.total,
      status: gateway === 'cod' ? 'paid' : 'pending',
      transactionId: paymentResult.transactionId,
      gatewayResponse: paymentResult,
    });

    await payment.save();

    // Update order payment status
    if (gateway === 'cod') {
      order.paymentStatus = 'paid';
      await order.save();
    }

    sendSuccess(res, payment.toJSON(), 'Payment created successfully', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Verify payment (webhook handler)
 */
const verifyPayment = async (req, res, next) => {
  try {
    const { paymentId, gateway } = req.body;

    if (!paymentId) {
      return sendError(res, 'Payment ID is required', 'VALIDATION_ERROR', 400);
    }

    const payment = await Payment.findById(paymentId);
    if (!payment) {
      return sendError(res, 'Payment not found', 'NOT_FOUND', 404);
    }

    // Get gateway config
    const gatewayConfig = _getGatewayConfig(gateway || payment.gateway);
    const paymentGateway = PaymentGatewayFactory.createGateway(
      gateway || payment.gateway,
      gatewayConfig
    );

    // Verify payment
    const verificationResult = await paymentGateway.verifyPayment(
      payment.transactionId
    );

    // Update payment status
    if (verificationResult.success && verificationResult.status === 'paid') {
      payment.status = 'paid';
      payment.paidAt = new Date();
      payment.gatewayResponse = {
        ...payment.gatewayResponse,
        verification: verificationResult,
      };
      await payment.save();

      // Update order payment status
      const order = await Order.findById(payment.orderId);
      if (order) {
        order.paymentStatus = 'paid';
        await order.save();
      }
    }

    sendSuccess(res, payment.toJSON(), 'Payment verified successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Refund payment
 */
const refundPayment = async (req, res, next) => {
  try {
    const user = req.user;
    const { paymentId } = req.params;
    const { amount } = req.body;

    if (!isValidObjectId(paymentId)) {
      return sendError(res, 'Invalid payment ID', 'NOT_FOUND', 404);
    }

    const payment = await Payment.findById(paymentId);
    if (!payment) {
      return sendError(res, 'Payment not found', 'NOT_FOUND', 404);
    }

    // Check permission (admin only)
    if (!user.isAdmin && user.role !== 'admin') {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    if (payment.status !== 'paid') {
      return sendError(res, 'Payment must be paid to refund', 'VALIDATION_ERROR', 400);
    }

    if (payment.gateway === 'cod') {
      return sendError(res, 'COD payments cannot be refunded', 'VALIDATION_ERROR', 400);
    }

    // Get gateway config
    const gatewayConfig = _getGatewayConfig(payment.gateway);
    const paymentGateway = PaymentGatewayFactory.createGateway(
      payment.gateway,
      gatewayConfig
    );

    // Refund payment
    const refundAmount = amount || payment.amount;
    const refundResult = await paymentGateway.refundPayment(
      payment.transactionId,
      refundAmount
    );

    // Update payment status
    payment.status = 'refunded';
    payment.refundedAt = new Date();
    payment.refundAmount = refundAmount;
    payment.gatewayResponse = {
      ...payment.gatewayResponse,
      refund: refundResult,
    };
    await payment.save();

    // Update order payment status
    const order = await Order.findById(payment.orderId);
    if (order) {
      order.paymentStatus = 'refunded';
      await order.save();
    }

    sendSuccess(res, payment.toJSON(), 'Payment refunded successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get payment details
 */
const getPayment = async (req, res, next) => {
  try {
    const { paymentId } = req.params;
    const user = req.user;

    if (!isValidObjectId(paymentId)) {
      return sendError(res, 'Invalid payment ID', 'NOT_FOUND', 404);
    }

    const payment = await Payment.findById(paymentId).populate('orderId');
    if (!payment) {
      return sendError(res, 'Payment not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const order = payment.orderId;
    if (
      order.userId.toString() !== user._id.toString() &&
      !user.isAdmin &&
      user.role !== 'admin'
    ) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    sendSuccess(res, payment.toJSON(), 'Payment retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get gateway config from environment variables
 */
function _getGatewayConfig(gateway) {
  const configs = {
    momo: {
      apiUrl: process.env.MOMO_API_URL,
      partnerCode: process.env.MOMO_PARTNER_CODE,
      accessKey: process.env.MOMO_ACCESS_KEY,
      secretKey: process.env.MOMO_SECRET_KEY,
    },
    vnpay: {
      apiUrl: process.env.VNPAY_API_URL,
      tmnCode: process.env.VNPAY_TMN_CODE,
      secretKey: process.env.VNPAY_SECRET_KEY,
    },
    zalopay: {
      apiUrl: process.env.ZALOPAY_API_URL,
      appId: process.env.ZALOPAY_APP_ID,
      key1: process.env.ZALOPAY_KEY1,
      key2: process.env.ZALOPAY_KEY2,
    },
    stripe: {
      apiKey: process.env.STRIPE_API_KEY,
      secretKey: process.env.STRIPE_SECRET_KEY,
    },
    cod: {},
  };

  return configs[gateway] || {};
}

module.exports = {
  createPayment,
  verifyPayment,
  refundPayment,
  getPayment,
};
