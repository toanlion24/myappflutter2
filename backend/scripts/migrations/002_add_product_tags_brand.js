/**
 * Migration: Add Tags and Brand Fields to Products
 * Date: 2024-01-01
 * 
 * This migration adds tags and brand fields to the products collection
 */

const logger = require('../utils/logger');

/**
 * Add tags and brand fields to products
 */
async function up(db) {
  try {
    logger.step('Adding tags and brand fields to products...');

    const productsCollection = db.collection('products');

    // Add tags field with default empty array
    const tagsResult = await productsCollection.updateMany(
      { tags: { $exists: false } },
      { $set: { tags: [] } }
    );
    logger.success(`Updated ${tagsResult.modifiedCount} products with tags field`);

    // Add brand field (no default, can be null)
    const brandResult = await productsCollection.updateMany(
      { brand: { $exists: false } },
      { $set: { brand: null } }
    );
    logger.success(`Updated ${brandResult.modifiedCount} products with brand field`);

    // Create indexes for tags and brand
    logger.step('Creating indexes for tags and brand...');

    try {
      await productsCollection.createIndex({ tags: 1 });
      logger.success('Created index on products.tags');
    } catch (error) {
      if (error.code !== 85) { // Index already exists
        throw error;
      }
      logger.data('Index on tags already exists');
    }

    try {
      await productsCollection.createIndex({ brand: 1 });
      logger.success('Created index on products.brand');
    } catch (error) {
      if (error.code !== 85) {
        throw error;
      }
      logger.data('Index on brand already exists');
    }

    logger.success('\n✓ Tags and brand fields added successfully');
  } catch (error) {
    logger.error(`Error adding tags and brand: ${error.message}`);
    throw error;
  }
}

/**
 * Rollback: Remove tags and brand fields (optional - keeps data)
 */
async function down(db) {
  try {
    logger.warning('Rolling back tags and brand fields...');

    const productsCollection = db.collection('products');

    // Drop indexes
    try {
      await productsCollection.dropIndex('tags_1');
      logger.data('Dropped index on tags');
    } catch (error) {
      logger.warning(`Could not drop tags index: ${error.message}`);
    }

    try {
      await productsCollection.dropIndex('brand_1');
      logger.data('Dropped index on brand');
    } catch (error) {
      logger.warning(`Could not drop brand index: ${error.message}`);
    }

    // Optionally remove fields (commented out to keep data)
    // await productsCollection.updateMany({}, { $unset: { tags: '', brand: '' } });

    logger.success('✓ Rollback completed (fields kept in database)');
  } catch (error) {
    logger.error(`Error rolling back: ${error.message}`);
    throw error;
  }
}

module.exports = {
  up,
  down,
  description: 'Add tags and brand fields to products collection',
};
