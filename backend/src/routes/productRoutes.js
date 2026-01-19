const express = require('express');
const { body } = require('express-validator');
const { validateRequest } = require('../utils/validators');
const authenticate = require('../middleware/auth');
const { requireRole } = require('../middleware/permissions');
const upload = require('../middleware/upload');
const {
  getProducts,
  getProductById,
  searchProducts,
  createProduct,
  updateProduct,
  deleteProduct,
  getProductsByShop,
  getProductVariants,
  createProductVariant,
  updateProductVariant,
  updateVariantStock,
} = require('../controllers/productController');

const router = express.Router();

// Validation rules
const createProductValidation = [
  body('name').trim().notEmpty().withMessage('Product name is required'),
  body('description').trim().notEmpty().withMessage('Description is required'),
  body('price').isFloat({ min: 0 }).withMessage('Price must be a positive number'),
  body('salePrice').optional().isFloat({ min: 0 }).withMessage('Sale price must be a positive number'),
  body('stock').isInt({ min: 0 }).withMessage('Stock must be a non-negative integer'),
  body('categoryId').optional().isMongoId().withMessage('Invalid category ID'),
  body('isFeatured').optional().isBoolean().withMessage('isFeatured must be a boolean'),
  body('isActive').optional().isBoolean().withMessage('isActive must be a boolean'),
];

const updateProductValidation = [
  body('name').optional().trim().notEmpty().withMessage('Product name cannot be empty'),
  body('description').optional().trim().notEmpty().withMessage('Description cannot be empty'),
  body('price').optional().isFloat({ min: 0 }).withMessage('Price must be a positive number'),
  body('salePrice').optional().isFloat({ min: 0 }).withMessage('Sale price must be a positive number'),
  body('stock').optional().isInt({ min: 0 }).withMessage('Stock must be a non-negative integer'),
  body('categoryId').optional().isMongoId().withMessage('Invalid category ID'),
  body('isFeatured').optional().isBoolean().withMessage('isFeatured must be a boolean'),
  body('isActive').optional().isBoolean().withMessage('isActive must be a boolean'),
];

// Routes
router.get('/', getProducts);
router.get('/search', searchProducts);
router.get('/shop/:shopId', getProductsByShop);
router.get('/:id', getProductById);
router.post(
  '/',
  authenticate,
  requireRole(['admin', 'seller']),
  upload.array('images', 10),
  createProductValidation,
  validateRequest,
  createProduct
);
router.put(
  '/:id',
  authenticate,
  requireRole(['admin', 'seller']),
  upload.array('images', 10),
  updateProductValidation,
  validateRequest,
  updateProduct
);
router.delete('/:id', authenticate, requireRole(['admin', 'seller']), deleteProduct);

// Variant routes
router.get('/:id/variants', getProductVariants);
router.post(
  '/:id/variants',
  authenticate,
  requireRole(['admin', 'seller']),
  validateRequest,
  createProductVariant
);
router.put(
  '/:id/variants/:variantId',
  authenticate,
  requireRole(['admin', 'seller']),
  validateRequest,
  updateProductVariant
);
router.post(
  '/:id/variants/:variantId/stock',
  authenticate,
  requireRole(['admin', 'seller']),
  validateRequest,
  updateVariantStock
);

module.exports = router;
