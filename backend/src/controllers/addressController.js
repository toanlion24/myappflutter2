const Address = require('../models/Address');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get all addresses for current user
 */
const getAddresses = async (req, res, next) => {
  try {
    const user = req.user;

    const addresses = await Address.find({ userId: user._id }).sort({ isDefault: -1, createdAt: -1 });

    const addressesData = addresses.map((address) => address.toJSON());

    sendSuccess(res, addressesData);
  } catch (error) {
    next(error);
  }
};

/**
 * Get single address by ID
 */
const getAddressById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid address ID', 'NOT_FOUND', 404);
    }

    const address = await Address.findOne({ _id: id, userId: user._id });

    if (!address) {
      return sendError(res, 'Address not found', 'NOT_FOUND', 404);
    }

    sendSuccess(res, address.toJSON());
  } catch (error) {
    next(error);
  }
};

/**
 * Create new address
 */
const createAddress = async (req, res, next) => {
  try {
    const user = req.user;
    const {
      fullName,
      phone,
      addressLine1,
      addressLine2,
      city,
      district,
      ward,
      postalCode,
      country = 'Vietnam',
      isDefault = false,
    } = req.body;

    const address = new Address({
      userId: user._id,
      fullName,
      phone,
      addressLine1,
      addressLine2,
      city,
      district,
      ward,
      postalCode,
      country,
      isDefault,
    });

    await address.save();

    sendSuccess(res, address.toJSON(), 'Address created successfully', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Update address
 */
const updateAddress = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid address ID', 'NOT_FOUND', 404);
    }

    const address = await Address.findOne({ _id: id, userId: user._id });

    if (!address) {
      return sendError(res, 'Address not found', 'NOT_FOUND', 404);
    }

    const {
      fullName,
      phone,
      addressLine1,
      addressLine2,
      city,
      district,
      ward,
      postalCode,
      country,
      isDefault,
    } = req.body;

    // Update fields
    if (fullName !== undefined) address.fullName = fullName;
    if (phone !== undefined) address.phone = phone;
    if (addressLine1 !== undefined) address.addressLine1 = addressLine1;
    if (addressLine2 !== undefined) address.addressLine2 = addressLine2;
    if (city !== undefined) address.city = city;
    if (district !== undefined) address.district = district;
    if (ward !== undefined) address.ward = ward;
    if (postalCode !== undefined) address.postalCode = postalCode;
    if (country !== undefined) address.country = country;
    if (isDefault !== undefined) address.isDefault = isDefault;

    await address.save();

    sendSuccess(res, address.toJSON(), 'Address updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Delete address
 */
const deleteAddress = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid address ID', 'NOT_FOUND', 404);
    }

    const address = await Address.findOne({ _id: id, userId: user._id });

    if (!address) {
      return sendError(res, 'Address not found', 'NOT_FOUND', 404);
    }

    await Address.findByIdAndDelete(id);

    sendSuccess(res, null, 'Address deleted successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Set address as default
 */
const setDefaultAddress = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid address ID', 'NOT_FOUND', 404);
    }

    const address = await Address.findOne({ _id: id, userId: user._id });

    if (!address) {
      return sendError(res, 'Address not found', 'NOT_FOUND', 404);
    }

    address.isDefault = true;
    await address.save();

    sendSuccess(res, address.toJSON(), 'Default address updated successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getAddresses,
  getAddressById,
  createAddress,
  updateAddress,
  deleteAddress,
  setDefaultAddress,
};
