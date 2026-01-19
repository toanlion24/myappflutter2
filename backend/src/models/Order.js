const mongoose = require('mongoose');

const orderItemSchema = new mongoose.Schema({
  productId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Product',
    required: true,
  },
  shopId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Shop',
    default: null,
  },
  productName: {
    type: String,
    required: true,
  },
  productImage: {
    type: String,
  },
  price: {
    type: Number,
    required: true,
    min: 0,
  },
  quantity: {
    type: Number,
    required: true,
    min: 1,
  },
});

const orderSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    orderNumber: {
      type: String,
      unique: true,
      required: true,
    },
    status: {
      type: String,
      enum: ['pending', 'processing', 'shipped', 'delivered', 'cancelled', 'refunded'],
      default: 'pending',
    },
    items: {
      type: [orderItemSchema],
      required: true,
    },
    subtotal: {
      type: Number,
      required: true,
      min: 0,
    },
    shippingFee: {
      type: Number,
      default: 0,
      min: 0,
    },
    tax: {
      type: Number,
      default: 0,
      min: 0,
    },
    total: {
      type: Number,
      required: true,
      min: 0,
    },
    shippingAddressId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Address',
    },
    paymentMethod: {
      type: String,
      enum: ['cash', 'credit_card', 'bank_transfer', 'e_wallet'],
      default: 'cash',
    },
    paymentStatus: {
      type: String,
      enum: ['pending', 'paid', 'failed', 'refunded'],
      default: 'pending',
    },
    notes: {
      type: String,
    },
    deliveredAt: {
      type: Date,
    },
    promotionsApplied: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Promotion',
      default: [],
    },
    vouchersApplied: {
      type: [mongoose.Schema.Types.ObjectId],
      ref: 'Voucher',
      default: [],
    },
    discountAmount: {
      type: Number,
      default: 0,
      min: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Generate order number before saving
orderSchema.pre('save', async function (next) {
  if (!this.orderNumber) {
    const timestamp = Date.now();
    const random = Math.floor(Math.random() * 1000);
    this.orderNumber = `ORD-${timestamp}-${random}`;
  }
  next();
});

// Index for queries
orderSchema.index({ userId: 1 });
orderSchema.index({ orderNumber: 1 });
orderSchema.index({ status: 1 });
orderSchema.index({ createdAt: -1 });
orderSchema.index({ 'items.shopId': 1 });

// Transform output to match Flutter model format
orderSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    user_id: obj.userId.toString(),
    order_number: obj.orderNumber,
    status: obj.status,
    items: obj.items.map((item) => ({
      product: {
        id: item.productId.toString(),
        name: item.productName,
        image_urls: item.productImage ? [item.productImage] : [],
        price: item.price,
      },
      shop_id: item.shopId?.toString() || null,
      quantity: item.quantity,
    })),
    promotions_applied: obj.promotionsApplied?.map((id) => id.toString()) || [],
    vouchers_applied: obj.vouchersApplied?.map((id) => id.toString()) || [],
    discount_amount: obj.discountAmount || 0,
    subtotal: obj.subtotal,
    shipping_fee: obj.shippingFee,
    tax: obj.tax,
    total: obj.total,
    shipping_address_id: obj.shippingAddressId?.toString(),
    payment_method: obj.paymentMethod,
    payment_status: obj.paymentStatus,
    notes: obj.notes,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
    delivered_at: obj.deliveredAt,
  };
};

module.exports = mongoose.model('Order', orderSchema);
