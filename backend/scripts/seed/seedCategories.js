/**
 * Seed categories data
 */
const Category = require('../../src/models/Category');
const logger = require('../utils/logger');
const { categoriesData } = require('./seedData');

/**
 * Seed categories into database
 * @param {boolean} reset - Whether to delete existing categories first
 * @returns {Promise<Array>} Created categories
 */
const seedCategories = async (reset = false) => {
  try {
    if (reset) {
      logger.warning('Deleting existing categories...');
      await Category.deleteMany({});
      logger.success('Existing categories deleted');
    }

    logger.step('Seeding categories...');
    const createdCategories = [];

    for (const categoryData of categoriesData) {
      // Check if category already exists
      let category = await Category.findOne({ slug: categoryData.slug });

      if (category) {
        logger.data(`Category "${categoryData.name}" already exists, skipping...`);
        createdCategories.push(category);
        continue;
      }

      // Create new category
      category = new Category(categoryData);
      await category.save();
      createdCategories.push(category);
      logger.success(`Created category: ${categoryData.name}`);
    }

    logger.success(`✓ Seeded ${createdCategories.length} categories`);
    return createdCategories;
  } catch (error) {
    logger.error(`Error seeding categories: ${error.message}`);
    throw error;
  }
};

module.exports = seedCategories;
