const Order = require('../models/Order');
const Product = require('../models/Product');
const ProductVariant = require('../models/ProductVariant');
const InventoryTransaction = require('../models/InventoryTransaction');
const Promotion = require('../models/Promotion');
const Voucher = require('../models/Voucher');
const Address = require('../models/Address');
const Shop = require('../models/Shop');
const inventoryService = require('../services/inventoryService');
const promotionService = require('../services/promotionService');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get all orders for current user (or all orders for admin)
 */
const getOrders = async (req, res, next) => {
  try {
    const { page = 1, page_size = 20, status } = req.query;
    const user = req.user;

    const pageNum = parseInt(page);
    const pageSize = parseInt(page_size);
    const skip = (pageNum - 1) * pageSize;

    // Build query
    const query = {};
    const isAdmin = user.isAdmin || user.role === 'admin';
    
    if (isAdmin) {
      // Admin can see all orders
    } else if (user.role === 'seller' && user.shopId) {
      // Seller can only see orders containing products from their shop
      query['items.shopId'] = user.shopId;
    } else {
      // Regular buyer can only see their own orders
      query.userId = user._id;
    }
    
    if (status) {
      query.status = status;
    }

    const orders = await Order.find(query)
      .populate('userId', 'email fullName')
      .populate('shippingAddressId')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(pageSize)
      .lean();

    const transformedOrders = orders.map((order) => {
      const orderData = {
        id: order._id.toString(),
        user_id: order.userId._id.toString(),
        user: {
          id: order.userId._id.toString(),
          email: order.userId.email,
          full_name: order.userId.fullName,
        },
        order_number: order.orderNumber,
        status: order.status,
        items: order.items.map((item) => ({
          product: {
            id: item.productId.toString(),
            name: item.productName,
            image_urls: item.productImage ? [item.productImage] : [],
            price: item.price,
          },
          shop_id: item.shopId?.toString() || null,
          quantity: item.quantity,
        })),
        subtotal: order.subtotal,
        shipping_fee: order.shippingFee,
        tax: order.tax,
        total: order.total,
        shipping_address_id: order.shippingAddressId?._id?.toString(),
        shipping_address: order.shippingAddressId
          ? {
              id: order.shippingAddressId._id.toString(),
              full_name: order.shippingAddressId.fullName,
              phone: order.shippingAddressId.phone,
              address_line1: order.shippingAddressId.addressLine1,
              address_line2: order.shippingAddressId.addressLine2,
              city: order.shippingAddressId.city,
              district: order.shippingAddressId.district,
              ward: order.shippingAddressId.ward,
            }
          : null,
        payment_method: order.paymentMethod,
        payment_status: order.paymentStatus,
        notes: order.notes,
        created_at: order.createdAt,
        updated_at: order.updatedAt,
        delivered_at: order.deliveredAt,
      };
      return orderData;
    });

    const total = await Order.countDocuments(query);

    sendSuccess(res, {
      orders: transformedOrders,
      pagination: {
        page: pageNum,
        page_size: pageSize,
        total,
        total_pages: Math.ceil(total / pageSize),
      },
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Get single order by ID
 */
const getOrderById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    const order = await Order.findById(id)
      .populate('userId', 'email fullName')
      .populate('shippingAddressId')
      .lean();

    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check if user has permission to view this order
    const isAdmin = user.isAdmin || user.role === 'admin';
    const isOrderOwner = order.userId._id.toString() === user._id.toString();
    const isShopOwner = user.role === 'seller' && user.shopId && 
      order.items.some(item => item.shopId && item.shopId.toString() === user.shopId.toString());
    
    if (!isAdmin && !isOrderOwner && !isShopOwner) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    const orderData = {
      id: order._id.toString(),
      user_id: order.userId._id.toString(),
      user: {
        id: order.userId._id.toString(),
        email: order.userId.email,
        full_name: order.userId.fullName,
      },
      order_number: order.orderNumber,
      status: order.status,
      items: order.items.map((item) => ({
        product: {
          id: item.productId.toString(),
          name: item.productName,
          image_urls: item.productImage ? [item.productImage] : [],
          price: item.price,
        },
        quantity: item.quantity,
      })),
      subtotal: order.subtotal,
      shipping_fee: order.shippingFee,
      tax: order.tax,
      total: order.total,
      shipping_address_id: order.shippingAddressId?._id?.toString(),
      shipping_address: order.shippingAddressId
        ? {
            id: order.shippingAddressId._id.toString(),
            full_name: order.shippingAddressId.fullName,
            phone: order.shippingAddressId.phone,
            address_line1: order.shippingAddressId.addressLine1,
            address_line2: order.shippingAddressId.addressLine2,
            city: order.shippingAddressId.city,
            district: order.shippingAddressId.district,
            ward: order.shippingAddressId.ward,
          }
        : null,
      payment_method: order.paymentMethod,
      payment_status: order.paymentStatus,
      notes: order.notes,
      created_at: order.createdAt,
      updated_at: order.updatedAt,
      delivered_at: order.deliveredAt,
    };

    sendSuccess(res, orderData);
  } catch (error) {
    next(error);
  }
};

/**
 * Create new order
 */
const createOrder = async (req, res, next) => {
  try {
    const user = req.user;
    const {
      items,
      shippingAddressId,
      shippingFee = 0,
      tax = 0,
      paymentMethod = 'cash',
      notes,
      promotionCodes = [],
      voucherCode = null,
    } = req.body;

    // Validate items
    if (!items || !Array.isArray(items) || items.length === 0) {
      return sendError(res, 'Order items are required', 'VALIDATION_ERROR', 400);
    }

    // Validate shipping address
    if (!shippingAddressId || !isValidObjectId(shippingAddressId)) {
      return sendError(res, 'Valid shipping address is required', 'VALIDATION_ERROR', 400);
    }

    const address = await Address.findOne({
      _id: shippingAddressId,
      userId: user._id,
    });

    if (!address) {
      return sendError(res, 'Shipping address not found', 'NOT_FOUND', 404);
    }

    // Process items and calculate subtotal
    const orderItems = [];
    let subtotal = 0;
    const variantReservations = []; // Track reservations để rollback nếu có lỗi

    try {
      for (const item of items) {
        const product = await Product.findById(item.productId);
        if (!product) {
          throw new Error(`Product ${item.productId} not found`);
        }

        let price, shopId, productName, productImage, variantId = null;

        // Kiểm tra nếu product có variants
        if (product.hasVariants && item.variantId) {
          // Sử dụng variant
          const variant = await ProductVariant.findById(item.variantId);
          if (!variant || variant.productId.toString() !== product._id.toString()) {
            throw new Error(`Variant ${item.variantId} not found for product ${product._id}`);
          }

          // Kiểm tra stock của variant
          if (!variant.checkStock(item.quantity)) {
            throw new Error(`Insufficient stock for variant ${variant.sku}. Available: ${variant.getAvailableStock()}, Requested: ${item.quantity}`);
          }

          price = variant.salePrice || variant.price;
          shopId = product.shopId || null;
          productName = `${product.name} (${Object.values(variant.attributes).join(', ')})`;
          productImage = variant.imageUrls[0] || product.imageUrls[0] || null;
          variantId = variant._id;

          // Reserve stock cho variant
          await inventoryService.reserveStock(
            variantId.toString(),
            item.quantity,
            null, // orderId sẽ được cập nhật sau
            user._id.toString()
          );
          variantReservations.push({ variantId: variantId.toString(), quantity: item.quantity });
        } else {
          // Sử dụng product stock (không có variant)
          if (product.stock < item.quantity) {
            throw new Error(`Insufficient stock for ${product.name}. Available: ${product.stock}, Requested: ${item.quantity}`);
          }

          price = product.salePrice || product.price;
          shopId = product.shopId || null;
          productName = product.name;
          productImage = product.imageUrls[0] || null;

          // Update product stock (legacy - không dùng inventory service)
          product.stock -= item.quantity;
          await product.save();
        }

        const itemTotal = price * item.quantity;
        subtotal += itemTotal;

        orderItems.push({
          productId: product._id,
          shopId,
          productName,
          productImage,
          price,
          quantity: item.quantity,
        });
      }

      // Tính toán promotions và vouchers
      let discountAmount = 0;
      let finalShippingFee = shippingFee;
      let appliedPromotionIds = [];
      let appliedVoucherIds = [];

      if (promotionCodes.length > 0 || voucherCode) {
        // Populate categoryId từ products
        const itemsWithCategory = await Promise.all(
          orderItems.map(async (item) => {
            const product = await Product.findById(item.productId);
            return {
              productId: item.productId,
              categoryId: product?.categoryId || null,
            };
          })
        );

        const discountResult = await promotionService.calculateBestDiscount(
          itemsWithCategory,
          subtotal,
          promotionCodes,
          voucherCode,
          user._id.toString()
        );

        discountAmount = discountResult.totalDiscount;
        if (discountResult.shippingDiscount > 0) {
          finalShippingFee = 0; // Free shipping
        }
        appliedPromotionIds = discountResult.appliedPromotions.map((p) => p.id);
        appliedVoucherIds = discountResult.appliedVouchers.map((v) => v.id);
      }

      const total = subtotal - discountAmount + finalShippingFee + tax;

      // Create order
      const order = new Order({
        userId: user._id,
        items: orderItems,
        subtotal,
        shippingFee: finalShippingFee,
        tax,
        total,
        shippingAddressId,
        paymentMethod,
        notes,
        promotionsApplied: appliedPromotionIds,
        vouchersApplied: appliedVoucherIds,
        discountAmount,
      });

      await order.save();

      // Cập nhật orderId cho các reservations
      for (const reservation of variantReservations) {
        // Tìm transaction và cập nhật orderId
        await InventoryTransaction.findOneAndUpdate(
          {
            variantId: reservation.variantId,
            type: 'reservation',
            orderId: null,
          },
          { orderId: order._id },
          { sort: { createdAt: -1 } }
        );
      }

      // Tăng usedCount cho promotions và vouchers
      if (appliedPromotionIds.length > 0) {
        await Promotion.updateMany(
          { _id: { $in: appliedPromotionIds } },
          { $inc: { usedCount: 1 } }
        );
      }

      if (appliedVoucherIds.length > 0) {
        await Voucher.updateMany(
          { _id: { $in: appliedVoucherIds } },
          {
            $inc: { usedCount: 1 },
            $addToSet: { usedBy: user._id },
          }
        );
      }

    // Populate order data
    await order.populate('userId', 'email fullName');
    await order.populate('shippingAddressId');

      const orderData = order.toJSON();
      orderData.user = {
        id: order.userId._id.toString(),
        email: order.userId.email,
        full_name: order.userId.fullName,
      };
      orderData.shipping_address = order.shippingAddressId
        ? {
            id: order.shippingAddressId._id.toString(),
            full_name: order.shippingAddressId.fullName,
            phone: order.shippingAddressId.phone,
            address_line1: order.shippingAddressId.addressLine1,
            address_line2: order.shippingAddressId.addressLine2,
            city: order.shippingAddressId.city,
            district: order.shippingAddressId.district,
            ward: order.shippingAddressId.ward,
          }
        : null;

      sendSuccess(res, orderData, 'Order created successfully', 201);
    } catch (error) {
      // Rollback reservations nếu có lỗi
      for (const reservation of variantReservations) {
        try {
          await inventoryService.releaseStock(
            reservation.variantId,
            reservation.quantity,
            null,
            user._id.toString()
          );
        } catch (rollbackError) {
          console.error('Rollback reservation error:', rollbackError);
        }
      }

      if (error.message.includes('not found') || error.message.includes('Insufficient')) {
        return sendError(res, error.message, 'VALIDATION_ERROR', 400);
      }
      next(error);
    }
  } catch (error) {
    next(error);
  }
};

/**
 * Update order status (admin or shop owner)
 */
const updateOrderStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    const validStatuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded'];
    if (!validStatuses.includes(status)) {
      return sendError(res, 'Invalid order status', 'VALIDATION_ERROR', 400);
    }

    const order = await Order.findById(id);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check permission: Admin can update any order, Seller can only update orders containing their shop's products
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      const hasShopProducts = order.items.some(
        item => item.shopId && item.shopId.toString() === user.shopId.toString()
      );
      if (!hasShopProducts) {
        return sendError(res, 'You can only update orders containing products from your shop', 'FORBIDDEN', 403);
      }
    }

    order.status = status;
    if (status === 'delivered') {
      order.deliveredAt = new Date();
    }

    await order.save();

    const orderData = order.toJSON();
    sendSuccess(res, orderData, 'Order status updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Cancel order (user can only cancel pending/processing orders)
 */
const cancelOrder = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    const order = await Order.findById(id);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const isAdmin = user.isAdmin || user.role === 'admin';
    const isOrderOwner = order.userId.toString() === user._id.toString();
    const isShopOwner = user.role === 'seller' && user.shopId && 
      order.items.some(item => item.shopId && item.shopId.toString() === user.shopId.toString());
    
    if (!isAdmin && !isOrderOwner && !isShopOwner) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    // Check if order can be cancelled
    if (!['pending', 'processing'].includes(order.status)) {
      return sendError(
        res,
        'Order cannot be cancelled at this stage',
        'VALIDATION_ERROR',
        400
      );
    }

    // Restore product stock và release reserved stock
    for (const item of order.items) {
      // Tìm variant transactions để release stock
      const transactions = await InventoryTransaction.find({
        orderId: order._id,
        variantId: { $exists: true },
        type: 'reservation',
      });

      if (transactions.length > 0) {
        // Có variants - release stock
        for (const transaction of transactions) {
          try {
            await inventoryService.releaseStock(
              transaction.variantId.toString(),
              transaction.quantity,
              order._id.toString(),
              user._id.toString()
            );
          } catch (releaseError) {
            console.error('Release stock error:', releaseError);
          }
        }
      } else {
        // Không có variants - restore product stock (legacy)
        const product = await Product.findById(item.productId);
        if (product) {
          product.stock += item.quantity;
          await product.save();
        }
      }
    }

    order.status = 'cancelled';
    await order.save();

    sendSuccess(res, order.toJSON(), 'Order cancelled successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get orders by shop ID (for sellers)
 */
const getOrdersByShop = async (req, res, next) => {
  try {
    const { shopId } = req.params;
    const user = req.user;
    const { page = 1, page_size = 20, status } = req.query;

    if (!isValidObjectId(shopId)) {
      return sendError(res, 'Invalid shop ID', 'NOT_FOUND', 404);
    }

    // Verify shop exists
    const shop = await Shop.findById(shopId);
    if (!shop) {
      return sendError(res, 'Shop not found', 'NOT_FOUND', 404);
    }

    // Check permission: Admin can see any shop's orders, Seller can only see their own shop's orders
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (shopId !== user.shopId.toString()) {
        return sendError(res, 'You can only view orders from your shop', 'FORBIDDEN', 403);
      }
    }

    const pageNum = parseInt(page);
    const pageSize = parseInt(page_size);
    const skip = (pageNum - 1) * pageSize;

    const query = { 'items.shopId': shopId };
    if (status) {
      query.status = status;
    }

    const orders = await Order.find(query)
      .populate('userId', 'email fullName')
      .populate('shippingAddressId')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(pageSize)
      .lean();

    const transformedOrders = orders.map((order) => {
      // Filter items to only show items from this shop
      const shopItems = order.items.filter(
        item => item.shopId && item.shopId.toString() === shopId
      );

      return {
        id: order._id.toString(),
        user_id: order.userId._id.toString(),
        user: {
          id: order.userId._id.toString(),
          email: order.userId.email,
          full_name: order.userId.fullName,
        },
        order_number: order.orderNumber,
        status: order.status,
        items: shopItems.map((item) => ({
          product: {
            id: item.productId.toString(),
            name: item.productName,
            image_urls: item.productImage ? [item.productImage] : [],
            price: item.price,
          },
          shop_id: item.shopId?.toString() || null,
          quantity: item.quantity,
        })),
        subtotal: shopItems.reduce((sum, item) => sum + item.price * item.quantity, 0),
        shipping_fee: order.shippingFee,
        tax: order.tax,
        total: shopItems.reduce((sum, item) => sum + item.price * item.quantity, 0) + order.shippingFee + order.tax,
        shipping_address_id: order.shippingAddressId?._id?.toString(),
        shipping_address: order.shippingAddressId
          ? {
              id: order.shippingAddressId._id.toString(),
              full_name: order.shippingAddressId.fullName,
              phone: order.shippingAddressId.phone,
              address_line1: order.shippingAddressId.addressLine1,
              address_line2: order.shippingAddressId.addressLine2,
              city: order.shippingAddressId.city,
              district: order.shippingAddressId.district,
              ward: order.shippingAddressId.ward,
            }
          : null,
        payment_method: order.paymentMethod,
        payment_status: order.paymentStatus,
        notes: order.notes,
        created_at: order.createdAt,
        updated_at: order.updatedAt,
        delivered_at: order.deliveredAt,
      };
    });

    const total = await Order.countDocuments(query);

    sendSuccess(res, {
      orders: transformedOrders,
      shop: shop.toJSON(),
      pagination: {
        page: pageNum,
        page_size: pageSize,
        total,
        total_pages: Math.ceil(total / pageSize),
      },
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Pay order (create payment request)
 */
const payOrder = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { gateway } = req.body;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    const order = await Order.findById(id);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check permission
    if (order.userId.toString() !== user._id.toString() && !user.isAdmin) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    if (order.paymentStatus === 'paid') {
      return sendError(res, 'Order already paid', 'VALIDATION_ERROR', 400);
    }

    // Import payment controller
    const paymentController = require('./paymentController');
    req.body.orderId = id;
    req.body.gateway = gateway || order.paymentMethod;

    return paymentController.createPayment(req, res, next);
  } catch (error) {
    next(error);
  }
};

/**
 * Cancel order (with refund if paid)
 */
const cancelOrderWithRefund = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid order ID', 'NOT_FOUND', 404);
    }

    const order = await Order.findById(id);
    if (!order) {
      return sendError(res, 'Order not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const isAdmin = user.isAdmin || user.role === 'admin';
    const isOrderOwner = order.userId.toString() === user._id.toString();
    const isShopOwner = user.role === 'seller' && user.shopId && 
      order.items.some(item => item.shopId && item.shopId.toString() === user.shopId.toString());
    
    if (!isAdmin && !isOrderOwner && !isShopOwner) {
      return sendError(res, 'Access denied', 'FORBIDDEN', 403);
    }

    // Check if order can be cancelled
    if (!['pending', 'processing'].includes(order.status)) {
      return sendError(
        res,
        'Order cannot be cancelled at this stage',
        'VALIDATION_ERROR',
        400
      );
    }

    // Refund payment if already paid
    if (order.paymentStatus === 'paid') {
      const Payment = require('../models/Payment');
      const payment = await Payment.findOne({ orderId: order._id, status: 'paid' });
      
      if (payment && payment.gateway !== 'cod') {
        const paymentController = require('./paymentController');
        req.params.paymentId = payment._id.toString();
        req.body.amount = null; // Full refund
        
        // Refund payment
        await paymentController.refundPayment(req, res, (err) => {
          if (err) {
            console.error('Refund error:', err);
            // Continue with cancellation even if refund fails
          }
        });
      }
    }

    // Restore product stock và release reserved stock
    for (const item of order.items) {
      // Tìm variant transactions để release stock
      const transactions = await InventoryTransaction.find({
        orderId: order._id,
        variantId: { $exists: true },
        type: 'reservation',
      });

      if (transactions.length > 0) {
        // Có variants - release stock
        for (const transaction of transactions) {
          try {
            await inventoryService.releaseStock(
              transaction.variantId.toString(),
              transaction.quantity,
              order._id.toString(),
              user._id.toString()
            );
          } catch (releaseError) {
            console.error('Release stock error:', releaseError);
          }
        }
      } else {
        // Không có variants - restore product stock (legacy)
        const product = await Product.findById(item.productId);
        if (product) {
          product.stock += item.quantity;
          await product.save();
        }
      }
    }

    order.status = 'cancelled';
    await order.save();

    sendSuccess(res, order.toJSON(), 'Order cancelled successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getOrders,
  getOrderById,
  createOrder,
  updateOrderStatus,
  cancelOrder,
  getOrdersByShop,
  payOrder,
  cancelOrderWithRefund,
};
