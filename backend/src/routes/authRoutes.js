const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const {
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
} = require('../controllers/authController');

const router = express.Router();

// Validation rules
const registerValidation = [
  body('email').isEmail().normalizeEmail().withMessage('Invalid email'),
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters'),
  body('fullName').optional().trim().notEmpty().withMessage('Full name cannot be empty'),
  body('phone').optional().trim(),
];

const loginValidation = [
  body('email').isEmail().normalizeEmail().withMessage('Invalid email'),
  body('password').notEmpty().withMessage('Password is required'),
];

const updateProfileValidation = [
  body('fullName').optional().trim(),
  body('phone').optional().trim(),
  body('avatarUrl').optional().isURL().withMessage('Invalid avatar URL'),
];

const registerSellerValidation = [
  body('email').isEmail().normalizeEmail().withMessage('Invalid email'),
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters'),
  body('fullName').optional().trim().notEmpty().withMessage('Full name cannot be empty'),
  body('phone').optional().trim(),
];

const createShopValidation = [
  body('name').trim().notEmpty().withMessage('Shop name is required'),
  body('description').optional().trim(),
  body('logoUrl').optional().isURL().withMessage('Invalid logo URL'),
  body('settings').optional().isObject().withMessage('Settings must be an object'),
];

const forgotPasswordValidation = [
  body('email').isEmail().normalizeEmail().withMessage('Invalid email'),
];

const resetPasswordValidation = [
  body('token').notEmpty().withMessage('Reset token is required'),
  body('password')
    .isLength({ min: 6 })
    .withMessage('Password must be at least 6 characters'),
];

const verifyEmailValidation = [
  body('token').notEmpty().withMessage('Verification token is required'),
];

// Routes
router.post('/register', registerValidation, validateRequest, register);
router.post('/register-seller', registerSellerValidation, validateRequest, registerAsSeller);
router.post('/login', loginValidation, validateRequest, login);
router.get('/profile', authenticate, getProfile);
router.put('/profile', authenticate, updateProfileValidation, validateRequest, updateProfile);
router.get('/permissions', authenticate, getPermissions);
router.post(
  '/create-shop',
  authenticate,
  requireRole('seller'),
  createShopValidation,
  validateRequest,
  createShop
);

// Forgot Password routes
router.post('/forgot-password', forgotPasswordValidation, validateRequest, forgotPassword);
router.post('/reset-password', resetPasswordValidation, validateRequest, resetPassword);

// Email Verification routes
router.post('/send-verification-email', authenticate, sendVerificationEmailHandler);
router.post('/verify-email', verifyEmailValidation, validateRequest, verifyEmail);

module.exports = router;
