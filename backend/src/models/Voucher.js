const mongoose = require('mongoose');

const voucherSchema = new mongoose.Schema(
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
      default: null,
      min: 0,
    },
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null, // null = voucher công khai
    },
    isSingleUse: {
      type: Boolean,
      default: false,
    },
    usedBy: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'User',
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
      default: null,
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
voucherSchema.index({ code: 1 });
voucherSchema.index({ userId: 1 });
voucherSchema.index({ isActive: 1 });
voucherSchema.index({ startDate: 1, endDate: 1 });

// Method to check if voucher is valid
voucherSchema.methods.isValid = function () {
  const now = new Date();
  return (
    this.isActive &&
    now >= this.startDate &&
    now <= this.endDate &&
    (this.usageLimit === null || this.usedCount < this.usageLimit)
  );
};

// Method to check if voucher can be used by user
voucherSchema.methods.canBeUsedBy = function (userId) {
  if (!this.isValid()) {
    return false;
  }

  // Check if voucher is for specific user
  if (this.userId && this.userId.toString() !== userId.toString()) {
    return false;
  }

  // Check single use
  if (this.isSingleUse && this.usedBy.includes(userId)) {
    return false;
  }

  return true;
};

// Method to check if voucher can be applied to cart
voucherSchema.methods.canApply = function (cartTotal, userId) {
  if (!this.canBeUsedBy(userId)) {
    return false;
  }

  // Check minimum purchase
  if (cartTotal < this.minPurchase) {
    return false;
  }

  return true;
};

// Method to calculate discount amount
voucherSchema.methods.calculateDiscount = function (cartTotal, userId) {
  if (!this.canApply(cartTotal, userId)) {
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
      discount = 0;
      break;
  }

  return Math.round(discount);
};

// Transform output to match Flutter model format
voucherSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    code: obj.code,
    name: obj.name,
    type: obj.type,
    value: obj.value,
    min_purchase: obj.minPurchase,
    max_discount: obj.maxDiscount,
    user_id: obj.userId?.toString() || null,
    is_single_use: obj.isSingleUse,
    used_by: obj.usedBy.map((id) => id.toString()),
    start_date: obj.startDate,
    end_date: obj.endDate,
    usage_limit: obj.usageLimit,
    used_count: obj.usedCount,
    is_active: obj.isActive,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Voucher', voucherSchema);
