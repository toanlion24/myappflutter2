const ProductVariant = require('../models/ProductVariant');
const InventoryTransaction = require('../models/InventoryTransaction');
const websocketService = require('./websocketService');

/**
 * Inventory Service
 * 
 * Quản lý kho hàng với các chức năng:
 * - Kiểm tra stock
 * - Reserve stock (giữ hàng khi đặt đơn)
 * - Release stock (trả hàng khi hủy đơn)
 * - Deduct stock (trừ hàng khi thanh toán thành công)
 * - Restock (nhập hàng)
 * - Adjust stock (điều chỉnh kho)
 */
class InventoryService {
  /**
   * Kiểm tra variant có đủ stock không
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng cần kiểm tra
   * @returns {Promise<Boolean>} - true nếu đủ stock
   */
  async checkStock(variantId, quantity) {
    try {
      const variant = await ProductVariant.findById(variantId);
      if (!variant) {
        throw new Error('Variant not found');
      }

      return variant.checkStock(quantity);
    } catch (error) {
      throw new Error(`Check stock error: ${error.message}`);
    }
  }

  /**
   * Reserve stock - Giữ hàng khi đặt đơn
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng cần reserve
   * @param {String} orderId - ID của order (optional)
   * @param {String} userId - ID của user thực hiện (optional)
   * @returns {Promise<Object>} - Transaction record
   */
  async reserveStock(variantId, quantity, orderId = null, userId = null) {
    const session = await ProductVariant.db.startSession();
    session.startTransaction();

    try {
      const variant = await ProductVariant.findById(variantId).session(session);
      if (!variant) {
        throw new Error('Variant not found');
      }

      const previousStock = variant.stock;
      const previousReserved = variant.reservedStock;
      const availableStock = variant.getAvailableStock();

      if (availableStock < quantity) {
        throw new Error(`Insufficient stock. Available: ${availableStock}, Requested: ${quantity}`);
      }

      // Tăng reservedStock
      variant.reservedStock = previousReserved + quantity;
      await variant.save({ session });

      // Tạo transaction record
      const transaction = new InventoryTransaction({
        variantId,
        type: 'reservation',
        quantity,
        previousStock,
        newStock: variant.stock,
        orderId,
        createdBy: userId,
        notes: `Reserved ${quantity} units${orderId ? ` for order ${orderId}` : ''}`,
      });
      await transaction.save({ session });

      await session.commitTransaction();
      session.endSession();

      // Emit WebSocket event
      const stockInfo = await this.getVariantStock(variantId);
      websocketService.emitStockUpdate(variantId, stockInfo);

      return transaction.toJSON();
    } catch (error) {
      await session.abortTransaction();
      session.endSession();
      throw new Error(`Reserve stock error: ${error.message}`);
    }
  }

  /**
   * Release stock - Trả hàng khi hủy đơn
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng cần release
   * @param {String} orderId - ID của order (optional)
   * @param {String} userId - ID của user thực hiện (optional)
   * @returns {Promise<Object>} - Transaction record
   */
  async releaseStock(variantId, quantity, orderId = null, userId = null) {
    const session = await ProductVariant.db.startSession();
    session.startTransaction();

    try {
      const variant = await ProductVariant.findById(variantId).session(session);
      if (!variant) {
        throw new Error('Variant not found');
      }

      const previousStock = variant.stock;
      const previousReserved = variant.reservedStock;

      if (previousReserved < quantity) {
        throw new Error(`Cannot release more than reserved. Reserved: ${previousReserved}, Requested: ${quantity}`);
      }

      // Giảm reservedStock
      variant.reservedStock = previousReserved - quantity;
      await variant.save({ session });

      // Tạo transaction record
      const transaction = new InventoryTransaction({
        variantId,
        type: 'release',
        quantity,
        previousStock,
        newStock: variant.stock,
        orderId,
        createdBy: userId,
        notes: `Released ${quantity} units${orderId ? ` for order ${orderId}` : ''}`,
      });
      await transaction.save({ session });

      await session.commitTransaction();
      session.endSession();

      // Emit WebSocket event
      const stockInfo = await this.getVariantStock(variantId);
      websocketService.emitStockUpdate(variantId, stockInfo);

      return transaction.toJSON();
    } catch (error) {
      await session.abortTransaction();
      session.endSession();
      throw new Error(`Release stock error: ${error.message}`);
    }
  }

  /**
   * Deduct stock - Trừ hàng khi thanh toán thành công
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng cần deduct
   * @param {String} orderId - ID của order
   * @param {String} userId - ID của user thực hiện (optional)
   * @returns {Promise<Object>} - Transaction record
   */
  async deductStock(variantId, quantity, orderId, userId = null) {
    const session = await ProductVariant.db.startSession();
    session.startTransaction();

    try {
      const variant = await ProductVariant.findById(variantId).session(session);
      if (!variant) {
        throw new Error('Variant not found');
      }

      const previousStock = variant.stock;
      const previousReserved = variant.reservedStock;

      // Kiểm tra reserved stock
      if (previousReserved < quantity) {
        throw new Error(`Cannot deduct more than reserved. Reserved: ${previousReserved}, Requested: ${quantity}`);
      }

      // Trừ cả stock và reservedStock
      variant.stock = previousStock - quantity;
      variant.reservedStock = previousReserved - quantity;
      await variant.save({ session });

      // Tạo transaction record
      const transaction = new InventoryTransaction({
        variantId,
        type: 'sale',
        quantity,
        previousStock,
        newStock: variant.stock,
        orderId,
        createdBy: userId,
        notes: `Deducted ${quantity} units for order ${orderId}`,
      });
      await transaction.save({ session });

      await session.commitTransaction();
      session.endSession();

      // Emit WebSocket event
      const stockInfo = await this.getVariantStock(variantId);
      websocketService.emitStockUpdate(variantId, stockInfo);
      
      // Emit low stock or out of stock warnings
      if (variant.stock === 0) {
        websocketService.emitOutOfStock(variantId, stockInfo);
      } else if (variant.stock <= 10) {
        websocketService.emitLowStock(variantId, stockInfo);
      }

      return transaction.toJSON();
    } catch (error) {
      await session.abortTransaction();
      session.endSession();
      throw new Error(`Deduct stock error: ${error.message}`);
    }
  }

  /**
   * Restock - Nhập hàng
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng nhập
   * @param {String} notes - Ghi chú (optional)
   * @param {String} userId - ID của user thực hiện (optional)
   * @returns {Promise<Object>} - Transaction record
   */
  async restock(variantId, quantity, notes = null, userId = null) {
    const session = await ProductVariant.db.startSession();
    session.startTransaction();

    try {
      const variant = await ProductVariant.findById(variantId).session(session);
      if (!variant) {
        throw new Error('Variant not found');
      }

      const previousStock = variant.stock;

      // Tăng stock
      variant.stock = previousStock + quantity;
      await variant.save({ session });

      // Tạo transaction record
      const transaction = new InventoryTransaction({
        variantId,
        type: 'restock',
        quantity,
        previousStock,
        newStock: variant.stock,
        createdBy: userId,
        notes: notes || `Restocked ${quantity} units`,
      });
      await transaction.save({ session });

      await session.commitTransaction();
      session.endSession();

      // Emit WebSocket event
      const stockInfo = await this.getVariantStock(variantId);
      websocketService.emitStockUpdate(variantId, stockInfo);

      return transaction.toJSON();
    } catch (error) {
      await session.abortTransaction();
      session.endSession();
      throw new Error(`Restock error: ${error.message}`);
    }
  }

  /**
   * Adjust stock - Điều chỉnh kho
   * 
   * @param {String} variantId - ID của variant
   * @param {Number} quantity - Số lượng điều chỉnh (có thể âm)
   * @param {String} reason - Lý do điều chỉnh (optional)
   * @param {String} userId - ID của user thực hiện (optional)
   * @returns {Promise<Object>} - Transaction record
   */
  async adjustStock(variantId, quantity, reason = null, userId = null) {
    const session = await ProductVariant.db.startSession();
    session.startTransaction();

    try {
      const variant = await ProductVariant.findById(variantId).session(session);
      if (!variant) {
        throw new Error('Variant not found');
      }

      const previousStock = variant.stock;
      const newStock = previousStock + quantity;

      if (newStock < 0) {
        throw new Error(`Cannot adjust stock to negative. Current: ${previousStock}, Adjustment: ${quantity}`);
      }

      // Điều chỉnh stock
      variant.stock = newStock;
      await variant.save({ session });

      // Tạo transaction record
      const transaction = new InventoryTransaction({
        variantId,
        type: 'adjustment',
        quantity,
        previousStock,
        newStock,
        createdBy: userId,
        notes: reason || `Adjusted stock by ${quantity > 0 ? '+' : ''}${quantity} units`,
      });
      await transaction.save({ session });

      await session.commitTransaction();
      session.endSession();

      // Emit WebSocket event
      const stockInfo = await this.getVariantStock(variantId);
      websocketService.emitStockUpdate(variantId, stockInfo);
      
      // Emit low stock or out of stock warnings
      if (newStock === 0) {
        websocketService.emitOutOfStock(variantId, stockInfo);
      } else if (newStock <= 10) {
        websocketService.emitLowStock(variantId, stockInfo);
      }

      return transaction.toJSON();
    } catch (error) {
      await session.abortTransaction();
      session.endSession();
      throw new Error(`Adjust stock error: ${error.message}`);
    }
  }

  /**
   * Get variant stock info
   * 
   * @param {String} variantId - ID của variant
   * @returns {Promise<Object>} - Stock info
   */
  async getVariantStock(variantId) {
    try {
      const variant = await ProductVariant.findById(variantId);
      if (!variant) {
        throw new Error('Variant not found');
      }

      return {
        variantId: variant._id.toString(),
        stock: variant.stock,
        reservedStock: variant.reservedStock,
        availableStock: variant.getAvailableStock(),
        isActive: variant.isActive,
      };
    } catch (error) {
      throw new Error(`Get variant stock error: ${error.message}`);
    }
  }

  /**
   * Get inventory transactions for a variant
   * 
   * @param {String} variantId - ID của variant
   * @param {Object} options - Query options (page, limit)
   * @returns {Promise<Object>} - Transactions list với pagination
   */
  async getVariantTransactions(variantId, options = {}) {
    try {
      const page = parseInt(options.page) || 1;
      const limit = parseInt(options.limit) || 20;
      const skip = (page - 1) * limit;

      const query = { variantId };

      const transactions = await InventoryTransaction.find(query)
        .populate('orderId', 'orderNumber')
        .populate('createdBy', 'email fullName')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean();

      const total = await InventoryTransaction.countDocuments(query);

      return {
        transactions: transactions.map((t) => {
          const obj = { ...t };
          return {
            id: obj._id.toString(),
            variant_id: obj.variantId?.toString(),
            type: obj.type,
            quantity: obj.quantity,
            previous_stock: obj.previousStock,
            new_stock: obj.newStock,
            order_id: obj.orderId?._id?.toString() || null,
            order_number: obj.orderId?.orderNumber || null,
            notes: obj.notes,
            created_by: obj.createdBy?._id?.toString() || null,
            created_by_name: obj.createdBy?.fullName || obj.createdBy?.email || null,
            created_at: obj.createdAt,
            updated_at: obj.updatedAt,
          };
        }),
        pagination: {
          page,
          limit,
          total,
          pages: Math.ceil(total / limit),
        },
      };
    } catch (error) {
      throw new Error(`Get variant transactions error: ${error.message}`);
    }
  }
}

module.exports = new InventoryService();
