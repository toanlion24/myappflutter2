const mongoose = require('mongoose');

const productSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },
    slug: {
      type: String,
      unique: true,
      lowercase: true,
      trim: true,
    },
    description: {
      type: String,
      required: true,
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
    categoryId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Category',
    },
    shopId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Shop',
      default: null,
    },
    imageUrls: {
      type: [String],
      default: [],
    },
    isFeatured: {
      type: Boolean,
      default: false,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    rating: {
      type: Number,
      min: 0,
      max: 5,
    },
    reviewCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    hasVariants: {
      type: Boolean,
      default: false,
    },
    variantAttributes: {
      type: [String],
      default: [],
    },
    tags: {
      type: [String],
      default: [],
    },
    brand: {
      type: String,
      trim: true,
    },
  },
  {
    timestamps: true,
  }
);

// Generate slug from name before saving
productSchema.pre('save', function (next) {
  if (!this.slug && this.name) {
    this.slug = this.name
      .toLowerCase()
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '') // Remove diacritics
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '');
  }
  next();
});

// Index for search
productSchema.index({ name: 'text', description: 'text' });
productSchema.index({ categoryId: 1 });
productSchema.index({ shopId: 1 });
productSchema.index({ isFeatured: 1 });
productSchema.index({ isActive: 1 });
productSchema.index({ hasVariants: 1 });
productSchema.index({ tags: 1 });
productSchema.index({ brand: 1 });

// Virtual để populate variants
productSchema.virtual('variants', {
  ref: 'ProductVariant',
  localField: '_id',
  foreignField: 'productId',
});

// Transform output to match Flutter model format
productSchema.methods.toJSON = function () {
  const obj = this.toObject();
  const result = {
    id: obj._id.toString(),
    name: obj.name,
    slug: obj.slug,
    description: obj.description,
    price: obj.price,
    sale_price: obj.salePrice,
    stock: obj.stock,
    category_id: obj.categoryId?.toString(),
    shop_id: obj.shopId?.toString() || null,
    image_urls: obj.imageUrls,
    is_featured: obj.isFeatured,
    is_active: obj.isActive,
    rating: obj.rating,
    review_count: obj.reviewCount,
    has_variants: obj.hasVariants || false,
    variant_attributes: obj.variantAttributes || [],
    tags: obj.tags || [],
    brand: obj.brand || null,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };

  // Include variants nếu đã populate
  if (obj.variants && Array.isArray(obj.variants)) {
    result.variants = obj.variants.map((variant) => {
      if (typeof variant.toJSON === 'function') {
        return variant.toJSON();
      }
      return variant;
    });
  }

  return result;
};

module.exports = mongoose.model('Product', productSchema);
