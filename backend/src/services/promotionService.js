const Promotion = require('../models/Promotion');
const Voucher = require('../models/Voucher');

/**
 * Promotion Service
 * 
 * Quản lý promotions và vouchers với logic chồng chéo:
 * - Tìm promotions áp dụng được
 * - Tính toán discount tối ưu
 * - Áp dụng promotions và vouchers
 * - Validate promotion stacking
 */
class PromotionService {
  /**
   * Tìm các promotions có thể áp dụng cho cart
   * 
   * @param {Array} cartItems - Danh sách items trong cart
   * @param {Number} cartTotal - Tổng tiền cart
   * @returns {Promise<Array>} - Danh sách promotions có thể áp dụng
   */
  async findApplicablePromotions(cartItems, cartTotal) {
    try {
      const now = new Date();
      const promotions = await Promotion.find({
        isActive: true,
        startDate: { $lte: now },
        endDate: { $gte: now },
        $or: [
          { usageLimit: null },
          { $expr: { $lt: ['$usedCount', '$usageLimit'] } },
        ],
      });

      return promotions.filter((promotion) =>
        promotion.canApply(cartTotal, cartItems)
      );
    } catch (error) {
      throw new Error(`Find applicable promotions error: ${error.message}`);
    }
  }

  /**
   * Tìm các vouchers có thể áp dụng cho cart
   * 
   * @param {Array} cartItems - Danh sách items trong cart
   * @param {Number} cartTotal - Tổng tiền cart
   * @param {String} userId - ID của user
   * @returns {Promise<Array>} - Danh sách vouchers có thể áp dụng
   */
  async findApplicableVouchers(cartItems, cartTotal, userId) {
    try {
      const now = new Date();
      const vouchers = await Voucher.find({
        isActive: true,
        startDate: { $lte: now },
        endDate: { $gte: now },
        $or: [
          { userId: null }, // Public vouchers
          { userId: userId }, // User-specific vouchers
        ],
        $or: [
          { usageLimit: null },
          { $expr: { $lt: ['$usedCount', '$usageLimit'] } },
        ],
      });

      return vouchers.filter((voucher) =>
        voucher.canApply(cartTotal, userId)
      );
    } catch (error) {
      throw new Error(`Find applicable vouchers error: ${error.message}`);
    }
  }

  /**
   * Tính toán discount tối ưu từ promotions và vouchers
   * 
   * @param {Array} cartItems - Danh sách items trong cart
   * @param {Number} cartTotal - Tổng tiền cart
   * @param {Array} promotionCodes - Danh sách promotion codes
   * @param {String} voucherCode - Voucher code (optional)
   * @param {String} userId - ID của user (cho voucher)
   * @returns {Promise<Object>} - Discount breakdown
   */
  async calculateBestDiscount(
    cartItems,
    cartTotal,
    promotionCodes = [],
    voucherCode = null,
    userId = null
  ) {
    try {
      let totalDiscount = 0;
      let shippingDiscount = 0;
      const appliedPromotions = [];
      const appliedVouchers = [];

      // Tìm và áp dụng promotions
      if (promotionCodes.length > 0) {
        const promotions = await Promotion.find({
          code: { $in: promotionCodes },
          isActive: true,
        });

        for (const promotion of promotions) {
          if (promotion.canApply(cartTotal, cartItems)) {
            const discount = promotion.calculateDiscount(cartTotal, cartItems);
            
            if (promotion.type === 'free_shipping') {
              shippingDiscount = discount; // Free shipping được xử lý riêng
            } else {
              totalDiscount += discount;
            }
            
            appliedPromotions.push(promotion);
          }
        }
      }

      // Áp dụng voucher (sau promotions)
      if (voucherCode) {
        const voucher = await Voucher.findOne({
          code: voucherCode,
          isActive: true,
        });

        if (voucher && voucher.canApply(cartTotal, userId)) {
          const discount = voucher.calculateDiscount(cartTotal, userId);
          
          if (voucher.type === 'free_shipping') {
            shippingDiscount = discount;
          } else {
            // Voucher được áp dụng sau promotions
            // Nếu là percentage, tính trên số tiền sau khi đã áp dụng promotions
            const remainingTotal = cartTotal - totalDiscount;
            let voucherDiscount = 0;
            
            if (voucher.type === 'percentage') {
              voucherDiscount = (remainingTotal * voucher.value) / 100;
              if (voucher.maxDiscount !== null && voucherDiscount > voucher.maxDiscount) {
                voucherDiscount = voucher.maxDiscount;
              }
            } else {
              voucherDiscount = voucher.value;
              if (voucherDiscount > remainingTotal) {
                voucherDiscount = remainingTotal;
              }
            }
            
            totalDiscount += voucherDiscount;
          }
          
          appliedVouchers.push(voucher);
        }
      }

      // Đảm bảo discount không vượt quá cartTotal
      if (totalDiscount > cartTotal) {
        totalDiscount = cartTotal;
      }

      return {
        totalDiscount: Math.round(totalDiscount),
        shippingDiscount: Math.round(shippingDiscount),
        finalTotal: Math.round(cartTotal - totalDiscount),
        appliedPromotions: appliedPromotions.map((p) => p.toJSON()),
        appliedVouchers: appliedVouchers.map((v) => v.toJSON()),
      };
    } catch (error) {
      throw new Error(`Calculate best discount error: ${error.message}`);
    }
  }

  /**
   * Validate promotion stacking
   * Kiểm tra xem các promotions có thể chồng chéo không
   * 
   * @param {Array} promotions - Danh sách promotions
   * @returns {Object} - Validation result
   */
  validatePromotionStacking(promotions) {
    const percentagePromotions = promotions.filter((p) => p.type === 'percentage');
    const fixedPromotions = promotions.filter((p) => p.type === 'fixed');
    const freeShippingPromotions = promotions.filter((p) => p.type === 'free_shipping');

    // Percentage: Chỉ lấy % cao nhất
    if (percentagePromotions.length > 1) {
      return {
        valid: false,
        message: 'Chỉ có thể áp dụng một promotion phần trăm',
      };
    }

    // Fixed: Có thể cộng dồn nhưng có giới hạn
    // Free shipping: Chỉ một
    if (freeShippingPromotions.length > 1) {
      return {
        valid: false,
        message: 'Chỉ có thể áp dụng một promotion miễn phí vận chuyển',
      };
    }

    return {
      valid: true,
      message: 'Promotions có thể áp dụng',
    };
  }

  /**
   * Áp dụng promotions và vouchers vào cart
   * 
   * @param {Array} cartItems - Danh sách items trong cart
   * @param {Number} cartTotal - Tổng tiền cart
   * @param {Array} promotionCodes - Danh sách promotion codes
   * @param {String} voucherCode - Voucher code (optional)
   * @param {String} userId - ID của user
   * @returns {Promise<Object>} - Applied discounts và final total
   */
  async applyPromotions(
    cartItems,
    cartTotal,
    promotionCodes = [],
    voucherCode = null,
    userId = null
  ) {
    try {
      const discountResult = await this.calculateBestDiscount(
        cartItems,
        cartTotal,
        promotionCodes,
        voucherCode,
        userId
      );

      return discountResult;
    } catch (error) {
      throw new Error(`Apply promotions error: ${error.message}`);
    }
  }
}

module.exports = new PromotionService();
