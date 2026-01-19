const mongoose = require('mongoose');

const addressSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    fullName: {
      type: String,
      required: true,
      trim: true,
    },
    phone: {
      type: String,
      required: true,
      trim: true,
    },
    addressLine1: {
      type: String,
      required: true,
      trim: true,
    },
    addressLine2: {
      type: String,
      trim: true,
    },
    city: {
      type: String,
      required: true,
      trim: true,
    },
    district: {
      type: String,
      trim: true,
    },
    ward: {
      type: String,
      trim: true,
    },
    postalCode: {
      type: String,
      trim: true,
    },
    country: {
      type: String,
      default: 'Vietnam',
      trim: true,
    },
    isDefault: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

// Ensure only one default address per user
addressSchema.pre('save', async function (next) {
  if (this.isDefault && this.isModified('isDefault')) {
    await this.constructor.updateMany(
      { userId: this.userId, _id: { $ne: this._id } },
      { isDefault: false }
    );
  }
  next();
});

// Transform output to match Flutter model format
addressSchema.methods.toJSON = function () {
  const obj = this.toObject();
  return {
    id: obj._id.toString(),
    user_id: obj.userId.toString(),
    full_name: obj.fullName,
    phone: obj.phone,
    address_line1: obj.addressLine1,
    address_line2: obj.addressLine2,
    city: obj.city,
    district: obj.district,
    ward: obj.ward,
    postal_code: obj.postalCode,
    country: obj.country,
    is_default: obj.isDefault,
    created_at: obj.createdAt,
    updated_at: obj.updatedAt,
  };
};

module.exports = mongoose.model('Address', addressSchema);
