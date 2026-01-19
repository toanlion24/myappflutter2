/**
 * Seed products data
 */
const Product = require('../../src/models/Product');
const Category = require('../../src/models/Category');
const logger = require('../utils/logger');
const { productsData } = require('./seedData');

/**
 * Map product category names to category slugs
 */
const categorySlugMap = {
  'Điện thoại & Máy tính bảng': 'dien-thoai-may-tinh-bang',
  'Laptop & Máy tính': 'laptop-may-tinh',
  'Phụ kiện điện tử': 'phu-kien-dien-tu',
  'Đồng hồ thông minh': 'dong-ho-thong-minh',
  'Tai nghe & Loa': 'tai-nghe-loa',
  'Gaming': 'gaming',
};

/**
 * Seed products into database
 * @param {boolean} reset - Whether to delete existing products first
 * @returns {Promise<Array>} Created products
 */
const seedProducts = async (reset = false) => {
  try {
    if (reset) {
      logger.warning('Deleting existing products...');
      await Product.deleteMany({});
      logger.success('Existing products deleted');
    }

    // Get all categories to map products
    const categories = await Category.find({});
    const categoryMap = {};
    categories.forEach((cat) => {
      categoryMap[cat.slug] = cat._id;
    });

    logger.step('Seeding products...');
    const createdProducts = [];

    // Distribute products across categories
    const categorySlugs = Object.values(categorySlugMap);
    let categoryIndex = 0;

    for (const productData of productsData) {
      // Assign category based on product index (round-robin)
      const categorySlug = categorySlugs[categoryIndex % categorySlugs.length];
      const categoryId = categoryMap[categorySlug];

      if (!categoryId) {
        logger.warning(`Category with slug "${categorySlug}" not found, skipping product "${productData.name}"`);
        categoryIndex++;
        continue;
      }

      // Check if product already exists
      const existingProduct = await Product.findOne({ name: productData.name });

      if (existingProduct) {
        logger.data(`Product "${productData.name}" already exists, skipping...`);
        createdProducts.push(existingProduct);
        categoryIndex++;
        continue;
      }

      // Create new product
      const product = new Product({
        ...productData,
        categoryId,
      });

      await product.save();
      createdProducts.push(product);
      logger.success(`Created product: ${productData.name}`);
      categoryIndex++;
    }

    logger.success(`✓ Seeded ${createdProducts.length} products`);
    return createdProducts;
  } catch (error) {
    logger.error(`Error seeding products: ${error.message}`);
    throw error;
  }
};

module.exports = seedProducts;
