const shippingService = require('../services/shippingService');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get available shipping methods
 */
const getShippingMethods = async (req, res, next) => {
  try {
    const { province } = req.query;
    
    const methods = await shippingService.getAvailableShippingMethods(province);
    
    sendSuccess(res, { methods }, 'Shipping methods retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Calculate shipping fee
 */
const calculateShippingFee = async (req, res, next) => {
  try {
    const { shippingMethodId, fromAddress, toAddress, weight, dimensions } = req.body;

    if (!isValidObjectId(shippingMethodId)) {
      return sendError(res, 'Invalid shipping method ID', 'VALIDATION_ERROR', 400);
    }

    if (!fromAddress || !toAddress) {
      return sendError(res, 'From and to addresses are required', 'VALIDATION_ERROR', 400);
    }

    if (!weight || weight <= 0) {
      return sendError(res, 'Valid weight is required', 'VALIDATION_ERROR', 400);
    }

    const result = await shippingService.calculateShippingFee(
      shippingMethodId,
      fromAddress,
      toAddress,
      weight,
      dimensions
    );

    sendSuccess(res, result, 'Shipping fee calculated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Create shipment
 */
const createShipment = async (req, res, next) => {
  try {
    const user = req.user;
    const { orderId, shippingMethodId, fromAddress, toAddress, weight, dimensions } = req.body;

    if (!isValidObjectId(orderId)) {
      return sendError(res, 'Invalid order ID', 'VALIDATION_ERROR', 400);
    }

    if (!isValidObjectId(shippingMethodId)) {
      return sendError(res, 'Invalid shipping method ID', 'VALIDATION_ERROR', 400);
    }

    // Check permission - only order owner or admin can create shipment
    const Order = require('../models/Order');
    const order = await Order.findById(orderId);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    if (order.userId.toString() !== user._id.toString() && !user.isAdmin && user.role !== 'admin') {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    const shipment = await shippingService.createShipment(
      orderId,
      shippingMethodId,
      fromAddress,
      toAddress,
      weight,
      dimensions
    );

    sendSuccess(res, shipment, 'Shipment created successfully', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Track shipment
 */
const trackShipment = async (req, res, next) => {
  try {
    const { trackingNumber } = req.params;

    if (!trackingNumber) {
      return sendError(res, 'Tracking number is required', 'VALIDATION_ERROR', 400);
    }

    const trackingInfo = await shippingService.trackShipment(trackingNumber);

    sendSuccess(res, trackingInfo, 'Tracking information retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get shipment by order ID
 */
const getShipmentByOrderId = async (req, res, next) => {
  try {
    const user = req.user;
    const { orderId } = req.params;

    if (!isValidObjectId(orderId)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    // Check permission
    const Order = require('../models/Order');
    const order = await Order.findById(orderId);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    const isAdmin = user.isAdmin || user.role === 'admin';
    const isOrderOwner = order.userId.toString() === user._id.toString();
    const isShopOwner = user.role === 'seller' && user.shopId && 
      order.items.some(item => item.shopId && item.shopId.toString() === user.shopId.toString());
    
    if (!isAdmin && !isOrderOwner && !isShopOwner) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    const shipment = await shippingService.getShipmentByOrderId(orderId);

    if (!shipment) {
      return sendError(res, 'Shipment not found', 'NOT_FOUND', 404);
    }

    sendSuccess(res, shipment, 'Shipment retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Cancel shipment
 */
const cancelShipment = async (req, res, next) => {
  try {
    const user = req.user;
    const { shipmentId } = req.params;

    if (!isValidObjectId(shipmentId)) {
      return sendError(res, 'Invalid shipment ID', 'NOT_FOUND', 404);
    }

    const Shipment = require('../models/Shipment');
    const shipment = await Shipment.findById(shipmentId);
    if (!shipment) {
      return sendError(res, 'Shipment not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const Order = require('../models/Order');
    const order = await Order.findById(shipment.orderId);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    const isAdmin = user.isAdmin || user.role === 'admin';
    const isOrderOwner = order.userId.toString() === user._id.toString();
    
    if (!isAdmin && !isOrderOwner) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    // Check if shipment can be cancelled
    if (!['created', 'picked_up'].includes(shipment.status)) {
      return sendError(
        res,
        'Shipment cannot be cancelled at this stage',
        'VALIDATION_ERROR',
        400
      );
    }

    // Cancel via provider
    const ShippingMethod = require('../models/ShippingMethod');
    const shippingMethod = await ShippingMethod.findById(shipment.shippingMethodId);
    const { ShippingProviderFactory } = require('../services/shippingProviderService');
    
    const provider = ShippingProviderFactory.createProvider(
      shippingMethod.provider,
      shippingMethod.settings || {}
    );

    await provider.cancelShipment(shipment.trackingNumber);

    // Update shipment status
    shipment.status = 'cancelled';
    shipment.addTrackingEvent({
      status: 'cancelled',
      description: 'Đơn hàng đã được hủy',
      updatedBy: user.email || 'system',
    });
    await shipment.save();

    sendSuccess(res, shipment.toJSON(), 'Shipment cancelled successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getShippingMethods,
  calculateShippingFee,
  createShipment,
  trackShipment,
  getShipmentByOrderId,
  cancelShipment,
};
