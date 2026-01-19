const mongoose = require('mongoose');

const promotionSchema = new mongoose.Schema(
  {
    code: {
      type: String,
      required: true,
      unique: true,
      uppercase: true,
      trim: true,
    },
    name: {
      type: String,
      required: true,
      trim: true,
    },
    type: {
      type: String,
      enum: ['percentage', 'fixed', 'free_shipping'],
      required: true,
    },
    value: {
      type: Number,
      required: true,
      min: 0,
    },
    minPurchase: {
      type: Number,
      default: 0,
      min: 0,
    },
    maxDiscount: {
      type: Number,
      default: null, // null = không giới hạn
      min: 0,
    },
    applicableProducts: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Product',
      default: [],
    },
    applicableCategories: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Category',
      default: [],
    },
    startDate: {
      type: Date,
      required: true,
    },
    endDate: {
      type: Date,
      required: true,
    },
    usageLimit: {
      type: Number,
      default: null, // null = không giới hạn
      min: 0,
    },
    usedCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
promotionSchema.index({ code: 1 });
promotionSchema.index({ isActive: 1 });
promotionSchema.index({ startDate: 1, endDate: 1 });

// Method to check if promotion is valid
promotionSchema.methods.isValid = function () {
  const now = new Date();
  return (
    this.isActive &&
    now >= this.startDate &&
    now <= this.endDate &&
    (this.usageLimit === null || this.usedCount < this.usageLimit)
  );
};

// Method to check if promotion can be applied to cart
promotionSchema.methods.canApply = function (cartTotal, items = []) {
  if (!this.isValid()) {
    return false;
  }

  // Check minimum purchase
  if (cartTotal < this.minPurchase) {
    return false;
  }

  // Check applicable products/categories
  if (
    this.applicableProducts.length > 0 ||
    this.applicableCategories.length > 0
  ) {
    const hasApplicableItem = items.some((item) => {
      const productId = item.productId?.toString();
      const categoryId = item.categoryId?.toString();

      return (
        this.applicableProducts.some((id) => id.toString() === productId) ||
        this.applicableCategories.some((id) => id.toString() === categoryId)
      );
    });

    if (!hasApplicableItem) {
      return false;
    }
  }

  return true;
};

// Method to calculate discount amount
promotionSchema.methods.calculateDiscount = function (cartTotal, items = []) {
  if (!this.canApply(cartTotal, items)) {
    return 0;
  }

  let discount = 0;

  switch (this.type) {
    case 'percentage':
      discount = (cartTotal * this.value) / 100;
      if (this.maxDiscount !== null && discount > this.maxDiscount) {
        discount = this.maxDiscount;
      }
      break;
    case 'fixed':
      discount = this.value;
      if (discount > cartTotal) {
        discount = cartTotal;
      }
      break;
    case 'free_shipping':
      // Free shipping is handled separately
      discount = 0;
      break;
  }

  return Math.round(discount);
};

// Transform output to match Flutter model format
promotionSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    code: obj.code,
    name: obj.name,
    type: obj.type,
    value: obj.value,
    min_purchase: obj.minPurchase,
    max_discount: obj.maxDiscount,
    applicable_products: obj.applicableProducts.map((id) => id.toString()),
    applicable_categories: obj.applicableCategories.map((id) => id.toString()),
    start_date: obj.startDate,
    end_date: obj.endDate,
    usage_limit: obj.usageLimit,
    used_count: obj.usedCount,
    is_active: obj.isActive,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Promotion', promotionSchema);
