const mongoose = require('mongoose');

const productVariantSchema = new mongoose.Schema(
  {
    productId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
      required: true,
    },
    sku: {
      type: String,
      unique: true,
      required: true,
      trim: true,
      uppercase: true,
    },
    attributes: {
      type: Map,
      of: String,
      required: true,
      default: {},
    },
    price: {
      type: Number,
      required: true,
      min: 0,
    },
    salePrice: {
      type: Number,
      min: 0,
    },
    stock: {
      type: Number,
      required: true,
      default: 0,
      min: 0,
    },
    reservedStock: {
      type: Number,
      default: 0,
      min: 0,
    },
    imageUrls: {
      type: [String],
      default: [],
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
productVariantSchema.index({ productId: 1 });
productVariantSchema.index({ sku: 1 });
productVariantSchema.index({ 'attributes.color': 1 });
productVariantSchema.index({ 'attributes.size': 1 });

// Compound index for attributes
productVariantSchema.index({ productId: 1, 'attributes.color': 1, 'attributes.size': 1 });

// Method to check if variant has enough stock
productVariantSchema.methods.checkStock = function (quantity) {
  return this.stock - this.reservedStock >= quantity;
};

// Method to get available stock (stock - reservedStock)
productVariantSchema.methods.getAvailableStock = function () {
  return Math.max(0, this.stock - this.reservedStock);
};

// Transform output to match Flutter model format
productVariantSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    product_id: obj.productId?.toString(),
    sku: obj.sku,
    attributes: obj.attributes ? Object.fromEntries(obj.attributes) : {},
    price: obj.price,
    sale_price: obj.salePrice,
    stock: obj.stock,
    reserved_stock: obj.reservedStock,
    available_stock: obj.stock - obj.reservedStock,
    image_urls: obj.imageUrls,
    is_active: obj.isActive,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('ProductVariant', productVariantSchema);
