const Shop = require('../models/Shop');
const User = require('../models/User');
const { sendSuccess, sendError } = require('../utils/response');

/**
 * Get all shops (public)
 */
const getShops = async (req, res, next) => {
  try {
    const { page = 1, limit = 20, isActive } = req.query;
    const skip = (parseInt(page) - 1) * parseInt(limit);

    const query = {};
    if (isActive !== undefined) {
      query.isActive = isActive === 'true';
    }

    const shops = await Shop.find(query)
      .populate('ownerId', 'fullName email avatarUrl')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(parseInt(limit));

    const total = await Shop.countDocuments(query);

    sendSuccess(
      res,
      {
        shops: shops.map((shop) => shop.toJSON()),
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          pages: Math.ceil(total / parseInt(limit)),
        },
      },
      'Shops retrieved successfully'
    );
  } catch (error) {
    next(error);
  }
};

/**
 * Get shop by ID (public)
 */
const getShopById = async (req, res, next) => {
  try {
    const { id } = req.params;

    const shop = await Shop.findById(id).populate('ownerId', 'fullName email avatarUrl');

    if (!shop) {
      return sendError(res, 'Shop not found', 'NOT_FOUND', 404);
    }

    sendSuccess(res, shop.toJSON(), 'Shop retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Create new shop (require Seller role)
 */
const createShop = async (req, res, next) => {
  try {
    const user = req.user;
    const { name, description, logoUrl, settings } = req.body;

    // Check if user already has a shop
    if (user.shopId) {
      return sendError(res, 'You already have a shop', 'DUPLICATE_ERROR', 409);
    }

    // Create shop
    const shop = new Shop({
      name,
      description,
      logoUrl,
      ownerId: user._id,
      settings: settings || {},
    });

    await shop.save();

    // Update user's shopId
    user.shopId = shop._id;
    await user.save();

    sendSuccess(res, shop.toJSON(), 'Shop created successfully', 201);
  } catch (error) {
    if (error.code === 11000) {
      // Duplicate key error (slug)
      return sendError(res, 'Shop name already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

/**
 * Update shop (require Shop Owner)
 */
const updateShop = async (req, res, next) => {
  try {
    const shop = req.shop; // Set by requireShopAccess middleware
    const { name, description, logoUrl, isActive, settings } = req.body;

    // Update fields
    if (name !== undefined) shop.name = name;
    if (description !== undefined) shop.description = description;
    if (logoUrl !== undefined) shop.logoUrl = logoUrl;
    if (isActive !== undefined) shop.isActive = isActive;
    if (settings !== undefined) {
      // Merge settings
      shop.settings = { ...shop.settings, ...settings };
    }

    await shop.save();

    sendSuccess(res, shop.toJSON(), 'Shop updated successfully');
  } catch (error) {
    if (error.code === 11000) {
      return sendError(res, 'Shop name already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

/**
 * Delete shop (require Shop Owner or Admin)
 */
const deleteShop = async (req, res, next) => {
  try {
    const shop = req.shop; // Set by requireShopAccess middleware

    // Remove shopId from owner
    const owner = await User.findById(shop.ownerId);
    if (owner && owner.shopId && owner.shopId.toString() === shop._id.toString()) {
      owner.shopId = null;
      await owner.save();
    }

    await shop.deleteOne();

    sendSuccess(res, null, 'Shop deleted successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get shop analytics (require Shop Owner)
 */
const getShopAnalytics = async (req, res, next) => {
  try {
    const shop = req.shop; // Set by requireShopAccess middleware
    const { startDate, endDate } = req.query;

    // TODO: Implement analytics logic
    // This would typically include:
    // - Total sales
    // - Number of orders
    // - Top products
    // - Revenue by period
    // - etc.

    const analytics = {
      shopId: shop._id.toString(),
      shopName: shop.name,
      totalSales: 0,
      totalOrders: 0,
      period: {
        startDate: startDate || null,
        endDate: endDate || null,
      },
      // Placeholder for future implementation
      topProducts: [],
      revenueByPeriod: [],
    };

    sendSuccess(res, analytics, 'Shop analytics retrieved successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getShops,
  getShopById,
  createShop,
  updateShop,
  deleteShop,
  getShopAnalytics,
};
