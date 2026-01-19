const ProductVariant = require('../models/ProductVariant');
const InventoryTransaction = require('../models/InventoryTransaction');
const inventoryService = require('../services/inventoryService');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get variant stock info
 */
const getVariantStock = async (req, res, next) => {
  try {
    const { variantId } = req.params;

    if (!isValidObjectId(variantId)) {
      return sendError(res, 'Invalid variant ID', 'NOT_FOUND', 404);
    }

    const stockInfo = await inventoryService.getVariantStock(variantId);
    sendSuccess(res, stockInfo, 'Stock info retrieved successfully');
  } catch (error) {
    if (error.message.includes('not found')) {
      return sendError(res, error.message, 'NOT_FOUND', 404);
    }
    next(error);
  }
};

/**
 * Get variant inventory transactions
 */
const getVariantTransactions = async (req, res, next) => {
  try {
    const { variantId } = req.params;
    const { page = 1, limit = 20 } = req.query;

    if (!isValidObjectId(variantId)) {
      return sendError(res, 'Invalid variant ID', 'NOT_FOUND', 404);
    }

    const result = await inventoryService.getVariantTransactions(variantId, {
      page,
      limit,
    });

    sendSuccess(res, result, 'Transactions retrieved successfully');
  } catch (error) {
    if (error.message.includes('not found')) {
      return sendError(res, error.message, 'NOT_FOUND', 404);
    }
    next(error);
  }
};

/**
 * Restock variant
 */
const restockVariant = async (req, res, next) => {
  try {
    const { variantId } = req.params;
    const user = req.user;
    const { quantity, notes } = req.body;

    if (!isValidObjectId(variantId)) {
      return sendError(res, 'Invalid variant ID', 'NOT_FOUND', 404);
    }

    if (!quantity || quantity <= 0) {
      return sendError(res, 'Quantity must be greater than 0', 'VALIDATION_ERROR', 400);
    }

    // Check permission - Only seller or admin can restock
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin && user.role !== 'seller') {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    const transaction = await inventoryService.restock(
      variantId,
      quantity,
      notes,
      user._id.toString()
    );

    sendSuccess(res, transaction, 'Stock restocked successfully');
  } catch (error) {
    if (error.message.includes('not found')) {
      return sendError(res, error.message, 'NOT_FOUND', 404);
    }
    next(error);
  }
};

/**
 * Adjust variant stock
 */
const adjustVariantStock = async (req, res, next) => {
  try {
    const { variantId } = req.params;
    const user = req.user;
    const { quantity, reason } = req.body;

    if (!isValidObjectId(variantId)) {
      return sendError(res, 'Invalid variant ID', 'NOT_FOUND', 404);
    }

    if (quantity === undefined || quantity === null) {
      return sendError(res, 'Quantity is required', 'VALIDATION_ERROR', 400);
    }

    // Check permission - Only seller or admin can adjust stock
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin && user.role !== 'seller') {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    const transaction = await inventoryService.adjustStock(
      variantId,
      quantity,
      reason,
      user._id.toString()
    );

    sendSuccess(res, transaction, 'Stock adjusted successfully');
  } catch (error) {
    if (error.message.includes('not found')) {
      return sendError(res, error.message, 'NOT_FOUND', 404);
    }
    if (error.message.includes('negative')) {
      return sendError(res, error.message, 'VALIDATION_ERROR', 400);
    }
    next(error);
  }
};

module.exports = {
  getVariantStock,
  getVariantTransactions,
  restockVariant,
  adjustVariantStock,
};
