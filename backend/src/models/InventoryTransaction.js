const mongoose = require('mongoose');

const inventoryTransactionSchema = new mongoose.Schema(
  {
    variantId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'ProductVariant',
      required: true,
    },
    type: {
      type: String,
      enum: ['sale', 'restock', 'adjustment', 'reservation', 'release'],
      required: true,
    },
    quantity: {
      type: Number,
      required: true,
    },
    previousStock: {
      type: Number,
      required: true,
    },
    newStock: {
      type: Number,
      required: true,
    },
    orderId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Order',
      default: null,
    },
    notes: {
      type: String,
      trim: true,
    },
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
inventoryTransactionSchema.index({ variantId: 1 });
inventoryTransactionSchema.index({ orderId: 1 });
inventoryTransactionSchema.index({ type: 1 });
inventoryTransactionSchema.index({ createdAt: -1 });

// Transform output to match Flutter model format
inventoryTransactionSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    variant_id: obj.variantId?.toString(),
    type: obj.type,
    quantity: obj.quantity,
    previous_stock: obj.previousStock,
    new_stock: obj.newStock,
    order_id: obj.orderId?.toString() || null,
    notes: obj.notes,
    created_by: obj.createdBy?.toString() || null,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('InventoryTransaction', inventoryTransactionSchema);
