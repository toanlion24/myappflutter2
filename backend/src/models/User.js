const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    password: {
      type: String,
      required: true,
      select: false, // Don't return password by default
    },
    fullName: {
      type: String,
      trim: true,
    },
    phone: {
      type: String,
      trim: true,
    },
    avatarUrl: {
      type: String,
    },
    isEmailVerified: {
      type: Boolean,
      default: false,
    },
    isAdmin: {
      type: Boolean,
      default: false,
    },
    role: {
      type: String,
      enum: ['guest', 'buyer', 'seller', 'admin'],
      default: 'buyer',
    },
    shopId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Shop',
      default: null,
    },
    permissions: {
      type: [String],
      default: [],
    },
    // Password reset fields
    resetPasswordToken: {
      type: String,
    },
    resetPasswordExpiry: {
      type: Date,
    },
    // Email verification fields
    emailVerificationToken: {
      type: String,
    },
    emailVerificationExpiry: {
      type: Date,
    },
  },
  {
    timestamps: true, // Automatically adds createdAt and updatedAt
  }
);

// Hash password before saving
userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

// Method to compare password
userSchema.methods.comparePassword = async function (candidatePassword) {
  return await bcrypt.compare(candidatePassword, this.password);
};

// Method to check if user has a specific permission
userSchema.methods.hasPermission = function (permission) {
  // Admin has all permissions
  if (this.isAdmin || this.role === 'admin') {
    return true;
  }
  
  // Check if permission exists in user's permissions array
  return this.permissions.includes(permission);
};

// Method to check if user is a seller
userSchema.methods.isSeller = function () {
  return this.role === 'seller' || this.isAdmin;
};

// Method to check if user can manage a specific shop
userSchema.methods.canManageShop = function (shopId) {
  // Admin can manage all shops
  if (this.isAdmin || this.role === 'admin') {
    return true;
  }
  
  // Seller can only manage their own shop
  if (this.role === 'seller' && this.shopId) {
    return this.shopId.toString() === shopId.toString();
  }
  
  return false;
};

// Transform output to match Flutter model format
userSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    email: obj.email,
    full_name: obj.fullName,
    phone: obj.phone,
    avatar_url: obj.avatarUrl,
    is_email_verified: obj.isEmailVerified,
    is_admin: obj.isAdmin,
    role: obj.role,
    shop_id: obj.shopId?.toString() || null,
    permissions: obj.permissions || [],
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('User', userSchema);
