const Promotion = require('../models/Promotion');
const Voucher = require('../models/Voucher');
const promotionService = require('../services/promotionService');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get all active promotions (public)
 */
const getPromotions = async (req, res, next) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const now = new Date();
    const promotions = await Promotion.find({
      isActive: true,
      startDate: { $lte: now },
      endDate: { $gte: now },
    })
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(parseInt(limit))
      .lean();

    const total = await Promotion.countDocuments({
      isActive: true,
      startDate: { $lte: now },
      endDate: { $gte: now },
    });

    sendSuccess(
      res,
      {
        promotions: promotions.map((p) => {
          const obj = { ...p };
          return {
            id: obj._id.toString(),
            code: obj.code,
            name: obj.name,
            type: obj.type,
            value: obj.value,
            min_purchase: obj.minPurchase,
            max_discount: obj.maxDiscount,
            start_date: obj.startDate,
            end_date: obj.endDate,
            is_active: obj.isActive,
          };
        }),
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          pages: Math.ceil(total / parseInt(limit)),
        },
      },
      'Promotions retrieved successfully'
    );
  } catch (error) {
    next(error);
  }
};

/**
 * Get promotion by code
 */
const getPromotionByCode = async (req, res, next) => {
  try {
    const { code } = req.params;

    const promotion = await Promotion.findOne({
      code: code.toUpperCase(),
      isActive: true,
    });

    if (!promotion) {
      return sendError(res, 'Promotion not found', 'NOT_FOUND', 404);
    }

    sendSuccess(res, promotion.toJSON(), 'Promotion retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Validate promotion code
 */
const validatePromotionCode = async (req, res, next) => {
  try {
    const { code, cartTotal, cartItems = [] } = req.body;

    if (!code) {
      return sendError(res, 'Promotion code is required', 'VALIDATION_ERROR', 400);
    }

    const promotion = await Promotion.findOne({
      code: code.toUpperCase(),
      isActive: true,
    });

    if (!promotion) {
      return sendError(res, 'Promotion code không hợp lệ', 'NOT_FOUND', 404);
    }

    const isValid = promotion.isValid();
    const canApply = promotion.canApply(cartTotal || 0, cartItems);
    const discount = canApply
      ? promotion.calculateDiscount(cartTotal || 0, cartItems)
      : 0;

    sendSuccess(
      res,
      {
        valid: isValid && canApply,
        promotion: promotion.toJSON(),
        discount,
        message: isValid && canApply
          ? 'Promotion code hợp lệ'
          : !isValid
          ? 'Promotion code đã hết hạn hoặc đã hết lượt sử dụng'
          : 'Promotion code không thể áp dụng cho đơn hàng này',
      },
      'Promotion validated'
    );
  } catch (error) {
    next(error);
  }
};

/**
 * Validate voucher code
 */
const validateVoucherCode = async (req, res, next) => {
  try {
    const user = req.user;
    const { code, cartTotal } = req.body;

    if (!code) {
      return sendError(res, 'Voucher code is required', 'VALIDATION_ERROR', 400);
    }

    const voucher = await Voucher.findOne({
      code: code.toUpperCase(),
      isActive: true,
    });

    if (!voucher) {
      return sendError(res, 'Voucher code không hợp lệ', 'NOT_FOUND', 404);
    }

    const canUse = voucher.canBeUsedBy(user._id.toString());
    const canApply = voucher.canApply(cartTotal || 0, user._id.toString());
    const discount = canApply
      ? voucher.calculateDiscount(cartTotal || 0, user._id.toString())
      : 0;

    sendSuccess(
      res,
      {
        valid: canUse && canApply,
        voucher: voucher.toJSON(),
        discount,
        message: canUse && canApply
          ? 'Voucher code hợp lệ'
          : !canUse
          ? 'Voucher code không thể sử dụng'
          : 'Voucher code không thể áp dụng cho đơn hàng này',
      },
      'Voucher validated'
    );
  } catch (error) {
    next(error);
  }
};

/**
 * Create promotion (Admin only)
 */
const createPromotion = async (req, res, next) => {
  try {
    const {
      code,
      name,
      type,
      value,
      minPurchase,
      maxDiscount,
      applicableProducts,
      applicableCategories,
      startDate,
      endDate,
      usageLimit,
    } = req.body;

    const promotion = new Promotion({
      code: code.toUpperCase(),
      name,
      type,
      value,
      minPurchase: minPurchase || 0,
      maxDiscount: maxDiscount || null,
      applicableProducts: applicableProducts || [],
      applicableCategories: applicableCategories || [],
      startDate,
      endDate,
      usageLimit: usageLimit || null,
    });

    await promotion.save();

    sendSuccess(res, promotion.toJSON(), 'Promotion created successfully', 201);
  } catch (error) {
    if (error.code === 11000) {
      return sendError(res, 'Promotion code already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

/**
 * Update promotion (Admin only)
 */
const updatePromotion = async (req, res, next) => {
  try {
    const { id } = req.params;
    const updates = req.body;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid promotion ID', 'NOT_FOUND', 404);
    }

    const promotion = await Promotion.findById(id);
    if (!promotion) {
      return sendError(res, 'Promotion not found', 'NOT_FOUND', 404);
    }

    // Update fields
    if (updates.name !== undefined) promotion.name = updates.name;
    if (updates.type !== undefined) promotion.type = updates.type;
    if (updates.value !== undefined) promotion.value = updates.value;
    if (updates.minPurchase !== undefined) promotion.minPurchase = updates.minPurchase;
    if (updates.maxDiscount !== undefined) promotion.maxDiscount = updates.maxDiscount;
    if (updates.applicableProducts !== undefined)
      promotion.applicableProducts = updates.applicableProducts;
    if (updates.applicableCategories !== undefined)
      promotion.applicableCategories = updates.applicableCategories;
    if (updates.startDate !== undefined) promotion.startDate = updates.startDate;
    if (updates.endDate !== undefined) promotion.endDate = updates.endDate;
    if (updates.usageLimit !== undefined) promotion.usageLimit = updates.usageLimit;
    if (updates.isActive !== undefined) promotion.isActive = updates.isActive;

    await promotion.save();

    sendSuccess(res, promotion.toJSON(), 'Promotion updated successfully');
  } catch (error) {
    if (error.code === 11000) {
      return sendError(res, 'Promotion code already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

module.exports = {
  getPromotions,
  getPromotionByCode,
  validatePromotionCode,
  validateVoucherCode,
  createPromotion,
  updatePromotion,
};
