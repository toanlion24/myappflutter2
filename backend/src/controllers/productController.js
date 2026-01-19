const Product = require('../models/Product');
const ProductVariant = require('../models/ProductVariant');
const Category = require('../models/Category');
const Shop = require('../models/Shop');
const { sendSuccess, sendError } = require('../utils/response');
const { isValidObjectId } = require('../utils/validators');
const path = require('path');

/**
 * Get all products with pagination and filters
 */
const getProducts = async (req, res, next) => {
  try {
    const {
      page = 1,
      page_size = 20,
      category_id,
      shop_id,
      is_featured,
      search,
      is_active,
    } = req.query;

    const pageNum = parseInt(page);
    const pageSize = parseInt(page_size);
    const skip = (pageNum - 1) * pageSize;

    // Build query
    const query = {};

    if (category_id && isValidObjectId(category_id)) {
      query.categoryId = category_id;
    }

    if (shop_id && isValidObjectId(shop_id)) {
      query.shopId = shop_id;
    }

    if (is_featured !== undefined) {
      query.isFeatured = is_featured === 'true';
    }

    if (is_active !== undefined) {
      query.isActive = is_active === 'true';
    }

    if (search) {
      query.$text = { $search: search };
    }

    // Get products
    const products = await Product.find(query)
      .populate('categoryId', 'name slug')
      .sort(search ? { score: { $meta: 'textScore' } } : { createdAt: -1 })
      .skip(skip)
      .limit(pageSize)
      .lean();

    // Transform products
    const transformedProducts = products.map((product) => {
      const productData = {
        id: product._id.toString(),
        name: product.name,
        slug: product.slug,
        description: product.description,
        price: product.price,
        sale_price: product.salePrice,
        stock: product.stock,
        category_id: product.categoryId?._id?.toString(),
        category: product.categoryId
          ? {
              id: product.categoryId._id.toString(),
              name: product.categoryId.name,
              slug: product.categoryId.slug,
            }
          : null,
        shop_id: product.shopId?.toString() || null,
        image_urls: product.imageUrls,
        is_featured: product.isFeatured,
        is_active: product.isActive,
        rating: product.rating,
        review_count: product.reviewCount,
        created_at: product.createdAt,
        updated_at: product.updatedAt,
      };
      return productData;
    });

    // Get total count
    const total = await Product.countDocuments(query);

    sendSuccess(res, {
      products: transformedProducts,
      pagination: {
        page: pageNum,
        page_size: pageSize,
        total,
        total_pages: Math.ceil(total / pageSize),
      },
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Get single product by ID
 */
const getProductById = async (req, res, next) => {
  try {
    const { id } = req.params;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid product ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id)
      .populate('categoryId')
      .populate('variants')
      .lean();

    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    const productData = {
      id: product._id.toString(),
      name: product.name,
      slug: product.slug,
      description: product.description,
      price: product.price,
      sale_price: product.salePrice,
      stock: product.stock,
      category_id: product.categoryId?._id?.toString(),
      category: product.categoryId
        ? {
            id: product.categoryId._id.toString(),
            name: product.categoryId.name,
            slug: product.categoryId.slug,
          }
        : null,
      shop_id: product.shopId?.toString() || null,
      image_urls: product.imageUrls,
      is_featured: product.isFeatured,
      is_active: product.isActive,
      rating: product.rating,
      review_count: product.reviewCount,
      has_variants: product.hasVariants || false,
      variant_attributes: product.variantAttributes || [],
      variants: product.variants && Array.isArray(product.variants)
        ? product.variants.map((v) => {
            if (v.toJSON) return v.toJSON();
            return {
              id: v._id.toString(),
              product_id: v.productId?.toString(),
              sku: v.sku,
              attributes: v.attributes ? Object.fromEntries(v.attributes) : {},
              price: v.price,
              sale_price: v.salePrice,
              stock: v.stock,
              reserved_stock: v.reservedStock || 0,
              available_stock: (v.stock || 0) - (v.reservedStock || 0),
              image_urls: v.imageUrls || [],
              is_active: v.isActive,
              created_at: v.createdAt,
              updated_at: v.updatedAt,
            };
          })
        : [],
      created_at: product.createdAt,
      updated_at: product.updatedAt,
    };

    sendSuccess(res, productData);
  } catch (error) {
    next(error);
  }
};

/**
 * Search products
 */
const searchProducts = async (req, res, next) => {
  try {
    const { q, page = 1, page_size = 20 } = req.query;

    if (!q) {
      return sendError(res, 'Search query is required', 'VALIDATION_ERROR', 400);
    }

    const pageNum = parseInt(page);
    const pageSize = parseInt(page_size);
    const skip = (pageNum - 1) * pageSize;

    const products = await Product.find({ $text: { $search: q } })
      .populate('categoryId', 'name slug')
      .sort({ score: { $meta: 'textScore' } })
      .skip(skip)
      .limit(pageSize)
      .lean();

    const transformedProducts = products.map((product) => {
      return {
        id: product._id.toString(),
        name: product.name,
        slug: product.slug,
        description: product.description,
        price: product.price,
        sale_price: product.salePrice,
        stock: product.stock,
        category_id: product.categoryId?._id?.toString(),
        category: product.categoryId
          ? {
              id: product.categoryId._id.toString(),
              name: product.categoryId.name,
              slug: product.categoryId.slug,
            }
          : null,
        shop_id: product.shopId?.toString() || null,
        image_urls: product.imageUrls,
        is_featured: product.isFeatured,
        is_active: product.isActive,
        rating: product.rating,
        review_count: product.reviewCount,
        created_at: product.createdAt,
        updated_at: product.updatedAt,
      };
    });

    const total = await Product.countDocuments({ $text: { $search: q } });

    sendSuccess(res, {
      products: transformedProducts,
      pagination: {
        page: pageNum,
        page_size: pageSize,
        total,
        total_pages: Math.ceil(total / pageSize),
      },
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Create new product (admin or seller)
 */
const createProduct = async (req, res, next) => {
  try {
    const user = req.user;
    const {
      name,
      description,
      price,
      salePrice,
      stock,
      categoryId,
      isFeatured,
      isActive,
    } = req.body;

    // Determine shopId
    let shopId = null;
    if (user.role === 'seller' && user.shopId) {
      shopId = user.shopId;
    } else if (user.isAdmin || user.role === 'admin') {
      // Admin can create products without shopId (global products)
      shopId = req.body.shopId || null;
    } else {
      return sendError(res, 'Only sellers and admins can create products', 'FORBIDDEN', 403);
    }

    // Validate category if provided
    if (categoryId && !isValidObjectId(categoryId)) {
      return sendError(res, 'Invalid category ID', 'VALIDATION_ERROR', 400);
    }

    if (categoryId) {
      const category = await Category.findById(categoryId);
      if (!category) {
        return sendError(res, 'Category not found', 'NOT_FOUND', 404);
      }
    }

    // Handle image uploads
    const imageUrls = [];
    if (req.files && req.files.length > 0) {
      req.files.forEach((file) => {
        // In production, upload to cloud storage and get URL
        // For now, use relative path
        imageUrls.push(`/uploads/${file.filename}`);
      });
    }

    const product = new Product({
      name,
      description,
      price,
      salePrice,
      stock,
      categoryId,
      shopId,
      imageUrls,
      isFeatured: isFeatured === true || isFeatured === 'true',
      isActive: isActive !== false && isActive !== 'false',
      hasVariants: hasVariants === true || hasVariants === 'true',
      variantAttributes: variantAttributes || [],
    });

    await product.save();
    await product.populate('categoryId');

    // Tạo variants nếu có
    if (hasVariants && variants && Array.isArray(variants) && variants.length > 0) {
      const createdVariants = [];
      for (const variantData of variants) {
        const variant = new ProductVariant({
          productId: product._id,
          sku: variantData.sku || `${product.slug}-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`,
          attributes: variantData.attributes || {},
          price: variantData.price || product.price,
          salePrice: variantData.salePrice || product.salePrice,
          stock: variantData.stock || 0,
          imageUrls: variantData.imageUrls || [],
          isActive: variantData.isActive !== false,
        });
        await variant.save();
        createdVariants.push(variant);
      }
      // Populate variants vào product
      await product.populate('variants');
    }

    const productData = product.toJSON();
    if (product.categoryId) {
      productData.category = {
        id: product.categoryId._id.toString(),
        name: product.categoryId.name,
        slug: product.categoryId.slug,
      };
    }

    sendSuccess(res, productData, 'Product created successfully', 201);
  } catch (error) {
    next(error);
  }
};

/**
 * Update product (admin or shop owner)
 */
const updateProduct = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid product ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    // Check permission: Admin can update any product, Seller can only update their shop's products
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (!product.shopId || product.shopId.toString() !== user.shopId.toString()) {
        return sendError(res, 'You can only update products from your shop', 'FORBIDDEN', 403);
      }
    }

    const {
      name,
      description,
      price,
      salePrice,
      stock,
      categoryId,
      isFeatured,
      isActive,
    } = req.body;

    // Update fields
    if (name !== undefined) product.name = name;
    if (description !== undefined) product.description = description;
    if (price !== undefined) product.price = price;
    if (salePrice !== undefined) product.salePrice = salePrice;
    if (stock !== undefined) product.stock = stock;
    if (categoryId !== undefined) {
      if (categoryId && !isValidObjectId(categoryId)) {
        return sendError(res, 'Invalid category ID', 'VALIDATION_ERROR', 400);
      }
      product.categoryId = categoryId;
    }
    if (isFeatured !== undefined) product.isFeatured = isFeatured === true || isFeatured === 'true';
    if (isActive !== undefined) product.isActive = isActive !== false && isActive !== 'false';

    // Handle new image uploads
    if (req.files && req.files.length > 0) {
      const newImageUrls = [];
      req.files.forEach((file) => {
        newImageUrls.push(`/uploads/${file.filename}`);
      });
      product.imageUrls = [...product.imageUrls, ...newImageUrls];
    }

    await product.save();
    await product.populate('categoryId');

    const productData = product.toJSON();
    if (product.categoryId) {
      productData.category = {
        id: product.categoryId._id.toString(),
        name: product.categoryId.name,
        slug: product.categoryId.slug,
      };
    }

    sendSuccess(res, productData, 'Product updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Delete product (admin or shop owner)
 */
const deleteProduct = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid product ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    // Check permission: Admin can delete any product, Seller can only delete their shop's products
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (!product.shopId || product.shopId.toString() !== user.shopId.toString()) {
        return sendError(res, 'You can only delete products from your shop', 'FORBIDDEN', 403);
      }
    }

    await product.deleteOne();
    sendSuccess(res, null, 'Product deleted successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Get products by shop ID
 */
const getProductsByShop = async (req, res, next) => {
  try {
    const { shopId } = req.params;
    const { page = 1, page_size = 20, is_active } = req.query;

    if (!isValidObjectId(shopId)) {
      return sendError(res, 'Invalid shop ID', 'NOT_FOUND', 404);
    }

    // Verify shop exists
    const shop = await Shop.findById(shopId);
    if (!shop) {
      return sendError(res, 'Shop not found', 'NOT_FOUND', 404);
    }

    const pageNum = parseInt(page);
    const pageSize = parseInt(page_size);
    const skip = (pageNum - 1) * pageSize;

    const query = { shopId };
    if (is_active !== undefined) {
      query.isActive = is_active === 'true';
    }

    const products = await Product.find(query)
      .populate('categoryId', 'name slug')
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(pageSize)
      .lean();

    const transformedProducts = products.map((product) => {
      return {
        id: product._id.toString(),
        name: product.name,
        slug: product.slug,
        description: product.description,
        price: product.price,
        sale_price: product.salePrice,
        stock: product.stock,
        category_id: product.categoryId?._id?.toString(),
        category: product.categoryId
          ? {
              id: product.categoryId._id.toString(),
              name: product.categoryId.name,
              slug: product.categoryId.slug,
            }
          : null,
        shop_id: product.shopId?.toString() || null,
        image_urls: product.imageUrls,
        is_featured: product.isFeatured,
        is_active: product.isActive,
        rating: product.rating,
        review_count: product.reviewCount,
        created_at: product.createdAt,
        updated_at: product.updatedAt,
      };
    });

    const total = await Product.countDocuments(query);

    sendSuccess(res, {
      products: transformedProducts,
      shop: shop.toJSON(),
      pagination: {
        page: pageNum,
        page_size: pageSize,
        total,
        total_pages: Math.ceil(total / pageSize),
      },
    });
  } catch (error) {
    next(error);
  }
};

/**
 * Get product variants
 */
const getProductVariants = async (req, res, next) => {
  try {
    const { id } = req.params;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid product ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    const variants = await ProductVariant.find({ productId: id, isActive: true });

    sendSuccess(
      res,
      { variants: variants.map((v) => v.toJSON()) },
      'Variants retrieved successfully'
    );
  } catch (error) {
    next(error);
  }
};

/**
 * Create product variant
 */
const createProductVariant = async (req, res, next) => {
  try {
    const { id } = req.params;
    const user = req.user;
    const { sku, attributes, price, salePrice, stock, imageUrls, isActive } = req.body;

    if (!isValidObjectId(id)) {
      return sendError(res, 'Invalid product ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (!product.shopId || product.shopId.toString() !== user.shopId.toString()) {
        return sendError(res, 'You can only create variants for your shop products', 'FORBIDDEN', 403);
      }
    }

    // Generate SKU if not provided
    const variantSku = sku || `${product.slug}-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`.toUpperCase();

    const variant = new ProductVariant({
      productId: product._id,
      sku: variantSku,
      attributes: attributes || {},
      price: price || product.price,
      salePrice: salePrice || product.salePrice,
      stock: stock || 0,
      imageUrls: imageUrls || [],
      isActive: isActive !== false,
    });

    await variant.save();

    // Update product hasVariants flag
    if (!product.hasVariants) {
      product.hasVariants = true;
      await product.save();
    }

    sendSuccess(res, variant.toJSON(), 'Variant created successfully', 201);
  } catch (error) {
    if (error.code === 11000) {
      return sendError(res, 'SKU already exists', 'DUPLICATE_ERROR', 409);
    }
    next(error);
  }
};

/**
 * Update product variant
 */
const updateProductVariant = async (req, res, next) => {
  try {
    const { id, variantId } = req.params;
    const user = req.user;
    const { attributes, price, salePrice, stock, imageUrls, isActive } = req.body;

    if (!isValidObjectId(id) || !isValidObjectId(variantId)) {
      return sendError(res, 'Invalid product or variant ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    const variant = await ProductVariant.findById(variantId);
    if (!variant || variant.productId.toString() !== id) {
      return sendError(res, 'Variant not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (!product.shopId || product.shopId.toString() !== user.shopId.toString()) {
        return sendError(res, 'You can only update variants for your shop products', 'FORBIDDEN', 403);
      }
    }

    // Update fields
    if (attributes !== undefined) variant.attributes = attributes;
    if (price !== undefined) variant.price = price;
    if (salePrice !== undefined) variant.salePrice = salePrice;
    if (stock !== undefined) variant.stock = stock;
    if (imageUrls !== undefined) variant.imageUrls = imageUrls;
    if (isActive !== undefined) variant.isActive = isActive;

    await variant.save();

    sendSuccess(res, variant.toJSON(), 'Variant updated successfully');
  } catch (error) {
    next(error);
  }
};

/**
 * Update variant stock
 */
const updateVariantStock = async (req, res, next) => {
  try {
    const { id, variantId } = req.params;
    const user = req.user;
    const { stock } = req.body;

    if (!isValidObjectId(id) || !isValidObjectId(variantId)) {
      return sendError(res, 'Invalid product or variant ID', 'NOT_FOUND', 404);
    }

    const product = await Product.findById(id);
    if (!product) {
      return sendError(res, 'Product not found', 'NOT_FOUND', 404);
    }

    const variant = await ProductVariant.findById(variantId);
    if (!variant || variant.productId.toString() !== id) {
      return sendError(res, 'Variant not found', 'NOT_FOUND', 404);
    }

    // Check permission
    const isAdmin = user.isAdmin || user.role === 'admin';
    if (!isAdmin) {
      if (user.role !== 'seller' || !user.shopId) {
        return sendError(res, 'Access denied', 'FORBIDDEN', 403);
      }
      if (!product.shopId || product.shopId.toString() !== user.shopId.toString()) {
        return sendError(res, 'You can only update stock for your shop products', 'FORBIDDEN', 403);
      }
    }

    variant.stock = stock;
    await variant.save();

    sendSuccess(res, variant.toJSON(), 'Variant stock updated successfully');
  } catch (error) {
    next(error);
  }
};

module.exports = {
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
};
