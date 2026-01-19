const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const adminAuth = require('../middleware/adminAuth');
const {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
} = require('../controllers/categoryController');

const router = express.Router();

// Validation rules
const createCategoryValidation = [
  body('name').trim().notEmpty().withMessage('Category name is required'),
  body('description').optional().trim(),
  body('icon').optional().trim(),
  body('imageUrl').optional().isURL().withMessage('Invalid image URL'),
  body('isActive').optional().isBoolean().withMessage('isActive must be a boolean'),
];

const updateCategoryValidation = [
  body('name').optional().trim().notEmpty().withMessage('Category name cannot be empty'),
  body('description').optional().trim(),
  body('icon').optional().trim(),
  body('imageUrl').optional().isURL().withMessage('Invalid image URL'),
  body('isActive').optional().isBoolean().withMessage('isActive must be a boolean'),
];

// Routes
router.get('/', getCategories);
router.get('/:id', getCategoryById);
router.post('/', adminAuth, createCategoryValidation, validateRequest, createCategory);
router.put('/:id', adminAuth, updateCategoryValidation, validateRequest, updateCategory);
router.delete('/:id', adminAuth, deleteCategory);

module.exports = router;
