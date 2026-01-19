const mongoose = require('mongoose');

const paymentSchema = new mongoose.Schema(
  {
    orderId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      required: true,
    },
    gateway: {
      type: String,
      enum: ['momo', 'vnpay', 'zalopay', 'stripe', 'cod'],
      required: true,
    },
    amount: {
      type: Number,
      required: true,
      min: 0,
    },
    status: {
      type: String,
      enum: ['pending', 'processing', 'paid', 'failed', 'refunded'],
      default: 'pending',
    },
    transactionId: {
      type: String,
      default: null,
    },
    gatewayResponse: {
      type: Map,
      of: mongoose.Schema.Types.Mixed,
      default: {},
    },
    paidAt: {
      type: Date,
      default: null,
    },
    refundedAt: {
      type: Date,
      default: null,
    },
    refundAmount: {
      type: Number,
      default: 0,
      min: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
paymentSchema.index({ orderId: 1 });
paymentSchema.index({ transactionId: 1 });
paymentSchema.index({ status: 1 });
paymentSchema.index({ gateway: 1 });

// Transform output to match Flutter model format
paymentSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    order_id: obj.orderId?.toString(),
    gateway: obj.gateway,
    amount: obj.amount,
    status: obj.status,
    transaction_id: obj.transactionId,
    gateway_response: obj.gatewayResponse ? Object.fromEntries(obj.gatewayResponse) : {},
    paid_at: obj.paidAt,
    refunded_at: obj.refundedAt,
    refund_amount: obj.refundAmount,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Payment', paymentSchema);
