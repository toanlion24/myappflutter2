const User = require('../models/User');
const Address = require('../models/Address');
const Shop = require('../models/Shop');
const { generateToken, verifyToken } = require('../utils/jwt');
const { sendSuccess, sendError } = require('../utils/response');
const { sendResetPasswordEmail, sendVerificationEmail } = require('../services/emailService');
const crypto = require('crypto');

/**
 * Register new user
 */
const register = async (req, res, next) => {
  try {
    const { email, password, fullName, phone, role = 'buyer' } = req.body;

    // Validate role
    const allowedRoles = ['buyer', 'seller'];
    if (!allowedRoles.includes(role)) {
      return sendError(res, 'Invalid role. Allowed roles: buyer, seller', 'VALIDATION_ERROR', 400);
    }

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return sendError(res, 'Email already registered', 'DUPLICATE_ERROR', 409);
    }

    // Create new user
    const user = new User({
      email,
      password,
      fullName,
      phone,
      role,
    });

    await user.save();

    // Generate verification token and send email
    const verificationToken = crypto.randomBytes(32).toString('hex');
    const verificationTokenExpiry = Date.now() + 86400000; // 24 hours
    
    user.emailVerificationToken = verificationToken;
    user.emailVerificationExpiry = verificationTokenExpiry;
    await user.save();

    // Send verification email (async, don't wait)
    sendVerificationEmail(user.email, verificationToken).catch((err) => {
      console.error('Error sending verification email:', err);
    });

    // Generate token
    const token = generateToken({ id: user._id.toString() });

    // Get user data (without password)
    const userData = user.toJSON();

    sendSuccess(res, { token, user: userData }, 'Registration successful. Please check your email to verify your account.', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Login user
 */
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    // Find user and include password for comparison
    const user = await User.findOne({ email }).select('+password');
    
    if (!user) {
      return sendError(res, 'Invalid email or password', 'UNAUTHORIZED', 401);
    }

    // Check password
    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return sendError(res, 'Invalid email or password', 'UNAUTHORIZED', 401);
    }

    // Generate token
    const token = generateToken({ id: user._id.toString() });

    // Get user addresses
    const addresses = await Address.find({ userId: user._id });
    const userData = user.toJSON();
    userData.addresses = addresses.map((addr) => addr.toJSON());

    sendSuccess(res, { token, user: userData }, 'Login successful');
  } catch (error) {
    next(error);
  }
};

/**
 * Get current user profile
 */
const getProfile = async (req, res, next) => {
  try {
    const user = req.user;

    // Get user addresses
    const addresses = await Address.find({ userId: user._id });
    const userData = user.toJSON();
    userData.addresses = addresses.map((addr) => addr.toJSON());

    sendSuccess(res, userData, 'Profile retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Update user profile
 */
const updateProfile = async (req, res, next) => {
  try {
    const user = req.user;
    const { fullName, phone, avatarUrl } = req.body;

    // Update fields
    if (fullName !== undefined) user.fullName = fullName;
    if (phone !== undefined) user.phone = phone;
    if (avatarUrl !== undefined) user.avatarUrl = avatarUrl;

    await user.save();

    // Get user addresses
    const addresses = await Address.find({ userId: user._id });
    const userData = user.toJSON();
    userData.addresses = addresses.map((addr) => addr.toJSON());

    sendSuccess(res, userData, 'Profile updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Register as seller
 */
const registerAsSeller = async (req, res, next) => {
  try {
    const { email, password, fullName, phone } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return sendError(res, 'Email already registered', 'DUPLICATE_ERROR', 409);
    }

    // Create new user with seller role
    const user = new User({
      email,
      password,
      fullName,
      phone,
      role: 'seller',
    });

    await user.save();

    // Generate token
    const token = generateToken({ id: user._id.toString() });

    // Get user data (without password)
    const userData = user.toJSON();

    sendSuccess(res, { token, user: userData }, 'Seller registration successful', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Create shop (for authenticated seller)
 */
const createShop = async (req, res, next) => {
  try {
    const user = req.user;
    const { name, description, logoUrl, settings } = req.body;

    // Check if user is seller
    if (user.role !== 'seller' && !user.isAdmin) {
      return sendError(res, 'Only sellers can create shops', 'FORBIDDEN', 403);
    }

    // Check if user already has a shop
    if (user.shopId) {
      return sendError(res, 'You already have a shop', 'DUPLICATE_ERROR', 409);
    }

    // Create shop
    const shop = new Shop({
      name,
      description,
      logoUrl,
      ownerId: user._id,
      settings: settings || {},
    });

    await shop.save();

    // Update user's shopId
    user.shopId = shop._id;
    await user.save();

    sendSuccess(res, shop.toJSON(), 'Shop created successfully', 201);
  } catch (error) {
    if (error.code === 11000) {
      return sendError(res, 'Shop name already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

/**
 * Get user permissions
 */
const getPermissions = async (req, res, next) => {
  try {
    const user = req.user;

    const permissions = {
      role: user.role,
      isAdmin: user.isAdmin,
      permissions: user.permissions || [],
      shopId: user.shopId?.toString() || null,
      canManageShop: (shopId) => user.canManageShop(shopId),
    };

    sendSuccess(res, permissions, 'Permissions retrieved successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Forgot password - Send reset password email
 */
const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;

    // Find user
    const user = await User.findOne({ email });
    if (!user) {
      // Don't reveal if email exists or not (security best practice)
      return sendSuccess(res, null, 'If email exists, reset password link has been sent');
    }

    // Generate reset token (expires in 1 hour)
    const resetToken = crypto.randomBytes(32).toString('hex');
    const resetTokenExpiry = Date.now() + 3600000; // 1 hour

    // Store reset token in user document (or separate collection in production)
    // For now, we'll store it in a temporary field
    user.resetPasswordToken = resetToken;
    user.resetPasswordExpiry = resetTokenExpiry;
    await user.save();

    // Send reset password email
    await sendResetPasswordEmail(user.email, resetToken);

    sendSuccess(res, null, 'If email exists, reset password link has been sent');
  } catch (error) {
    next(error);
  }
};

/**
 * Reset password with token
 */
const resetPassword = async (req, res, next) => {
  try {
    const { token, newPassword } = req.body;

    if (!token || !newPassword) {
      return sendError(res, 'Token and new password are required', 'VALIDATION_ERROR', 400);
    }

    if (newPassword.length < 6) {
      return sendError(res, 'Password must be at least 6 characters', 'VALIDATION_ERROR', 400);
    }

    // Find user with reset token
    const user = await User.findOne({
      resetPasswordToken: token,
      resetPasswordExpiry: { $gt: Date.now() }, // Token not expired
    });

    if (!user) {
      return sendError(res, 'Invalid or expired reset token', 'UNAUTHORIZED', 401);
    }

    // Update password
    user.password = newPassword;
    user.resetPasswordToken = undefined;
    user.resetPasswordExpiry = undefined;
    await user.save();

    sendSuccess(res, null, 'Password reset successful');
  } catch (error) {
    next(error);
  }
};

/**
 * Send verification email
 */
const sendVerificationEmailHandler = async (req, res, next) => {
  try {
    const user = req.user;

    if (user.isEmailVerified) {
      return sendError(res, 'Email already verified', 'ALREADY_VERIFIED', 400);
    }

    // Generate verification token (expires in 24 hours)
    const verificationToken = crypto.randomBytes(32).toString('hex');
    const verificationTokenExpiry = Date.now() + 86400000; // 24 hours

    // Store verification token
    user.emailVerificationToken = verificationToken;
    user.emailVerificationExpiry = verificationTokenExpiry;
    await user.save();

    // Send verification email
    await sendVerificationEmail(user.email, verificationToken);

    sendSuccess(res, null, 'Verification email sent');
  } catch (error) {
    next(error);
  }
};

/**
 * Verify email with token
 */
const verifyEmail = async (req, res, next) => {
  try {
    const { token } = req.body;

    if (!token) {
      return sendError(res, 'Verification token is required', 'VALIDATION_ERROR', 400);
    }

    // Find user with verification token
    const user = await User.findOne({
      emailVerificationToken: token,
      emailVerificationExpiry: { $gt: Date.now() }, // Token not expired
    });

    if (!user) {
      return sendError(res, 'Invalid or expired verification token', 'UNAUTHORIZED', 401);
    }

    // Update user
    user.isEmailVerified = true;
    user.emailVerificationToken = undefined;
    user.emailVerificationExpiry = undefined;
    await user.save();

    // Get user addresses
    const addresses = await Address.find({ userId: user._id });
    const userData = user.toJSON();
    userData.addresses = addresses.map((addr) => addr.toJSON());

    sendSuccess(res, userData, 'Email verified successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  register,
  login,
  getProfile,
  updateProfile,
  registerAsSeller,
  createShop,
  getPermissions,
  forgotPassword,
  resetPassword,
  sendVerificationEmailHandler,
  verifyEmail,
};
