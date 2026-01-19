const mongoose = require('mongoose');

const shippingMethodSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },
    provider: {
      type: String,
      enum: ['ghn', 'ghtk', 'viettel_post', 'custom'],
      required: true,
    },
    code: {
      type: String,
      required: true,
      unique: true,
      trim: true,
      uppercase: true,
    },
    description: {
      type: String,
      trim: true,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    // Pricing rules
    baseFee: {
      type: Number,
      required: true,
      min: 0,
    },
    feePerKg: {
      type: Number,
      default: 0,
      min: 0,
    },
    feePerKm: {
      type: Number,
      default: 0,
      min: 0,
    },
    // Distance-based pricing
    distanceRanges: {
      type: [
        {
          minDistance: { type: Number, min: 0 },
          maxDistance: { type: Number, min: 0 },
          fee: { type: Number, min: 0 },
        },
      ],
      default: [],
    },
    // Weight-based pricing
    weightRanges: {
      type: [
        {
          minWeight: { type: Number, min: 0 },
          maxWeight: { type: Number, min: 0 },
          fee: { type: Number, min: 0 },
        },
      ],
      default: [],
    },
    // Estimated delivery time (in days)
    estimatedDays: {
      type: {
        min: { type: Number, default: 1 },
        max: { type: Number, default: 3 },
      },
      required: true,
    },
    // Supported provinces/cities
    supportedProvinces: {
      type: [String],
      default: [], // Empty = all provinces
    },
    // Settings
    settings: {
      type: Map,
      of: mongoose.Schema.Types.Mixed,
      default: {},
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
shippingMethodSchema.index({ provider: 1 });
shippingMethodSchema.index({ isActive: 1 });
shippingMethodSchema.index({ code: 1 });

// Method to calculate shipping fee
shippingMethodSchema.methods.calculateFee = function (options = {}) {
  const { distance = 0, weight = 0, province = null } = options;
  let fee = this.baseFee;

  // Check if province is supported
  if (
    this.supportedProvinces.length > 0 &&
    !this.supportedProvinces.includes(province)
  ) {
    return null; // Not available in this province
  }

  // Calculate based on distance ranges
  if (this.distanceRanges.length > 0) {
    const range = this.distanceRanges.find(
      (r) => distance >= r.minDistance && distance <= r.maxDistance
    );
    if (range) {
      fee = range.fee;
    } else {
      // Use feePerKm if no range matches
      fee += distance * this.feePerKm;
    }
  } else if (this.feePerKm > 0) {
    fee += distance * this.feePerKm;
  }

  // Calculate based on weight ranges
  if (this.weightRanges.length > 0) {
    const range = this.weightRanges.find(
      (r) => weight >= r.minWeight && weight <= r.maxWeight
    );
    if (range) {
      fee += range.fee;
    } else {
      // Use feePerKg if no range matches
      fee += weight * this.feePerKg;
    }
  } else if (this.feePerKg > 0) {
    fee += weight * this.feePerKg;
  }

  return Math.round(fee);
};

// Method to get estimated delivery date
shippingMethodSchema.methods.getEstimatedDeliveryDate = function (startDate = new Date()) {
  const minDate = new Date(startDate);
  minDate.setDate(minDate.getDate() + this.estimatedDays.min);
  
  const maxDate = new Date(startDate);
  maxDate.setDate(maxDate.getDate() + this.estimatedDays.max);
  
  return {
    min: minDate,
    max: maxDate,
  };
};

// Transform output to match Flutter model format
shippingMethodSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    name: obj.name,
    provider: obj.provider,
    code: obj.code,
    description: obj.description,
    is_active: obj.isActive,
    base_fee: obj.baseFee,
    fee_per_kg: obj.feePerKg,
    fee_per_km: obj.feePerKm,
    distance_ranges: obj.distanceRanges,
    weight_ranges: obj.weightRanges,
    estimated_days: obj.estimatedDays,
    supported_provinces: obj.supportedProvinces,
    settings: obj.settings ? Object.fromEntries(obj.settings) : {},
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('ShippingMethod', shippingMethodSchema);
