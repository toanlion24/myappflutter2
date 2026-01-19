const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const {
  getAddresses,
  getAddressById,
  createAddress,
  updateAddress,
  deleteAddress,
  setDefaultAddress,
} = require('../controllers/addressController');

const router = express.Router();

// All routes require authentication
router.use(authenticate);

// Validation rules
const createAddressValidation = [
  body('fullName').trim().notEmpty().withMessage('Full name is required'),
  body('phone').trim().notEmpty().withMessage('Phone is required'),
  body('addressLine1').trim().notEmpty().withMessage('Address line 1 is required'),
  body('city').trim().notEmpty().withMessage('City is required'),
  body('addressLine2').optional().trim(),
  body('district').optional().trim(),
  body('ward').optional().trim(),
  body('postalCode').optional().trim(),
  body('country').optional().trim(),
  body('isDefault').optional().isBoolean().withMessage('isDefault must be a boolean'),
];

const updateAddressValidation = [
  body('fullName').optional().trim().notEmpty().withMessage('Full name cannot be empty'),
  body('phone').optional().trim().notEmpty().withMessage('Phone cannot be empty'),
  body('addressLine1').optional().trim().notEmpty().withMessage('Address line 1 cannot be empty'),
  body('city').optional().trim().notEmpty().withMessage('City cannot be empty'),
  body('addressLine2').optional().trim(),
  body('district').optional().trim(),
  body('ward').optional().trim(),
  body('postalCode').optional().trim(),
  body('country').optional().trim(),
  body('isDefault').optional().isBoolean().withMessage('isDefault must be a boolean'),
];

// Routes
router.get('/', getAddresses);
router.get('/:id', getAddressById);
router.post('/', createAddressValidation, validateRequest, createAddress);
router.put('/:id', updateAddressValidation, validateRequest, updateAddress);
router.delete('/:id', deleteAddress);
router.put('/:id/set-default', setDefaultAddress);

module.exports = router;
