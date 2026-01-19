const mongoose = require('mongoose');

const trackingEventSchema = new mongoose.Schema({
  status: {
    type: String,
    enum: ['created', 'picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'failed', 'returned'],
    required: true,
  },
  location: {
    type: String,
    trim: true,
  },
  description: {
    type: String,
    trim: true,
  },
  timestamp: {
    type: Date,
    default: Date.now,
  },
  updatedBy: {
    type: String,
    default: 'system',
  },
});

const shipmentSchema = new mongoose.Schema(
  {
    orderId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      required: true,
    },
    shippingMethodId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'ShippingMethod',
      required: true,
    },
    provider: {
      type: String,
      enum: ['ghn', 'ghtk', 'viettel_post', 'custom'],
      required: true,
    },
    trackingNumber: {
      type: String,
      unique: true,
      required: true,
      trim: true,
    },
    status: {
      type: String,
      enum: ['created', 'picked_up', 'in_transit', 'out_for_delivery', 'delivered', 'failed', 'returned', 'cancelled'],
      default: 'created',
    },
    fee: {
      type: Number,
      required: true,
      min: 0,
    },
    estimatedDeliveryDate: {
      type: Date,
    },
    actualDeliveryDate: {
      type: Date,
    },
    // Shipping address
    fromAddress: {
      type: {
        fullName: String,
        phone: String,
        addressLine1: String,
        addressLine2: String,
        city: String,
        district: String,
        ward: String,
        postalCode: String,
      },
      required: true,
    },
    toAddress: {
      type: {
        fullName: String,
        phone: String,
        addressLine1: String,
        addressLine2: String,
        city: String,
        district: String,
        ward: String,
        postalCode: String,
      },
      required: true,
    },
    // Package info
    weight: {
      type: Number,
      required: true,
      min: 0,
    },
    dimensions: {
      length: { type: Number, min: 0 },
      width: { type: Number, min: 0 },
      height: { type: Number, min: 0 },
    },
    // Tracking history
    trackingHistory: {
      type: [trackingEventSchema],
      default: [],
    },
    // Provider-specific data
    providerData: {
      type: Map,
      of: mongoose.Schema.Types.Mixed,
      default: {},
    },
    notes: {
      type: String,
      trim: true,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
shipmentSchema.index({ orderId: 1 });
shipmentSchema.index({ trackingNumber: 1 });
shipmentSchema.index({ status: 1 });
shipmentSchema.index({ provider: 1 });
shipmentSchema.index({ createdAt: -1 });

// Method to add tracking event
shipmentSchema.methods.addTrackingEvent = function (event) {
  this.trackingHistory.push({
    status: event.status,
    location: event.location || '',
    description: event.description || '',
    timestamp: event.timestamp || new Date(),
    updatedBy: event.updatedBy || 'system',
  });
  
  // Update status if provided
  if (event.status) {
    this.status = event.status;
  }
  
  // Update delivery date if delivered
  if (event.status === 'delivered') {
    this.actualDeliveryDate = event.timestamp || new Date();
  }
};

// Method to get current location
shipmentSchema.methods.getCurrentLocation = function () {
  if (this.trackingHistory.length === 0) {
    return null;
  }
  const lastEvent = this.trackingHistory[this.trackingHistory.length - 1];
  return lastEvent.location || null;
};

// Transform output to match Flutter model format
shipmentSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    order_id: obj.orderId?.toString(),
    shipping_method_id: obj.shippingMethodId?.toString(),
    provider: obj.provider,
    tracking_number: obj.trackingNumber,
    status: obj.status,
    fee: obj.fee,
    estimated_delivery_date: obj.estimatedDeliveryDate,
    actual_delivery_date: obj.actualDeliveryDate,
    from_address: obj.fromAddress,
    to_address: obj.toAddress,
    weight: obj.weight,
    dimensions: obj.dimensions,
    tracking_history: obj.trackingHistory,
    provider_data: obj.providerData ? Object.fromEntries(obj.providerData) : {},
    notes: obj.notes,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Shipment', shipmentSchema);
