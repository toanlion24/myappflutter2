const mongoose = require('mongoose');

const shopSchema = new mongoose.Schema(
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
      trim: true,
    },
    logoUrl: {
      type: String,
    },
    ownerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    isActive: {
      type: Boolean,
      default: true,
    },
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

// Generate slug from name before saving
shopSchema.pre('save', function (next) {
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

// Indexes
shopSchema.index({ ownerId: 1 });
shopSchema.index({ slug: 1 });
shopSchema.index({ isActive: 1 });

// Method to check if user can manage this shop
shopSchema.methods.canBeManagedBy = function (userId) {
  return this.ownerId.toString() === userId.toString();
};

// Transform output to match Flutter model format
shopSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    name: obj.name,
    slug: obj.slug,
    description: obj.description,
    logo_url: obj.logoUrl,
    owner_id: obj.ownerId?.toString(),
    is_active: obj.isActive,
    settings: obj.settings ? Object.fromEntries(obj.settings) : {},
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Shop', shopSchema);
