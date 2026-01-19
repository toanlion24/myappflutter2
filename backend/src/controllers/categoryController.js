const Category = require('../models/Category');
const Product = require('../models/Product');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');

/**
 * Get all categories
 */
const getCategories = async (req, res, next) => {
  try {
    const { is_active } = req.query;

    const query = {};
    if (is_active !== undefined) {
      query.isActive = is_active === 'true';
    }

    const categories = await Category.find(query).sort({ name: 1 }).lean();

    // Get product count for each category
    const categoriesWithCount = await Promise.all(
      categories.map(async (category) => {
        const productCount = await Product.countDocuments({
          categoryId: category._id,
          isActive: true,
        });

        return {
          id: category._id.toString(),
          name: category.name,
          slug: category.slug,
          description: category.description,
          icon: category.icon,
          image_url: category.imageUrl,
          is_active: category.isActive,
          product_count: productCount,
          created_at: category.createdAt,
          updated_at: category.updatedAt,
        };
      })
    );

    sendSuccess(res, categoriesWithCount);
  } catch (error) {
    next(error);
  }
};

/**
 * Get single category by ID
 */
const getCategoryById = async (req, res, next) => {
  try {
    const { id } = req.params;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid category ID', 'NOT_FOUND', 404);
    }

    const category = await Category.findById(id).lean();

    if (!category) {
      return sendError(res, 'Category not found', 'NOT_FOUND', 404);
    }

    const productCount = await Product.countDocuments({
      categoryId: category._id,
      isActive: true,
    });

    const categoryData = {
      id: category._id.toString(),
      name: category.name,
      slug: category.slug,
      description: category.description,
      icon: category.icon,
      image_url: category.imageUrl,
      is_active: category.isActive,
      product_count: productCount,
      created_at: category.createdAt,
      updated_at: category.updatedAt,
    };

    sendSuccess(res, categoryData);
  } catch (error) {
    next(error);
  }
};

/**
 * Create new category (admin only)
 */
const createCategory = async (req, res, next) => {
  try {
    const { name, description, icon, imageUrl, isActive } = req.body;

    const category = new Category({
      name,
      description,
      icon,
      imageUrl,
      isActive: isActive !== false && isActive !== 'false',
    });

    await category.save();

    const categoryData = category.toJSON();
    categoryData.product_count = 0;

    sendSuccess(res, categoryData, 'Category created successfully', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Update category (admin only)
 */
const updateCategory = async (req, res, next) => {
  try {
    const { id } = req.params;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid category ID', 'NOT_FOUND', 404);
    }

    const category = await Category.findById(id);
    if (!category) {
      return sendError(res, 'Category not found', 'NOT_FOUND', 404);
    }

    const { name, description, icon, imageUrl, isActive } = req.body;

    // Update fields
    if (name !== undefined) category.name = name;
    if (description !== undefined) category.description = description;
    if (icon !== undefined) category.icon = icon;
    if (imageUrl !== undefined) category.imageUrl = imageUrl;
    if (isActive !== undefined) category.isActive = isActive !== false && isActive !== 'false';

    await category.save();

    const productCount = await Product.countDocuments({
      categoryId: category._id,
      isActive: true,
    });

    const categoryData = category.toJSON();
    categoryData.product_count = productCount;

    sendSuccess(res, categoryData, 'Category updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Delete category (admin only)
 */
const deleteCategory = async (req, res, next) => {
  try {
    const { id } = req.params;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid category ID', 'NOT_FOUND', 404);
    }

    // Check if category has products
    const productCount = await Product.countDocuments({ categoryId: id });
    if (productCount > 0) {
      return sendError(
        res,
        `Cannot delete category with ${productCount} products`,
        'VALIDATION_ERROR',
        400
      );
    }

    const category = await Category.findByIdAndDelete(id);
    if (!category) {
      return sendError(res, 'Category not found', 'NOT_FOUND', 404);
    }

    sendSuccess(res, null, 'Category deleted successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
};
