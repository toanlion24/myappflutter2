/**
 * Migration: Initial Schema - Create Indexes
 * Date: 2024-01-01
 * 
 * This migration ensures all necessary indexes are created for optimal performance
 */

const logger = require('../utils/logger');

/**
 * Create all indexes for optimal query performance
 */
async function up(db) {
  try {
    logger.step('Creating indexes for Products collection...');

    // Products indexes
    const productsCollection = db.collection('products');

    // Text search index (if not exists)
    try {
      await productsCollection.createIndex(
        { name: 'text', description: 'text' },
        { name: 'products_text_search' }
      );
      logger.success('Created text search index on products');
    } catch (error) {
      if (error.code !== 85) { // Index already exists
        throw error;
      }
      logger.data('Text search index already exists');
    }

    // Single field indexes
    const productIndexes = [
      { categoryId: 1 },
      { isFeatured: 1 },
      { isActive: 1 },
      { slug: 1 },
      { createdAt: -1 },
      { price: 1 },
    ];

    for (const index of productIndexes) {
      try {
        await productsCollection.createIndex(index);
        logger.data(`Created index: ${JSON.stringify(index)}`);
      } catch (error) {
        if (error.code !== 85) {
          throw error;
        }
      }
    }

    // Compound indexes
    try {
      await productsCollection.createIndex(
        { categoryId: 1, isActive: 1, isFeatured: 1 },
        { name: 'products_category_active_featured' }
      );
      logger.success('Created compound index on products');
    } catch (error) {
      if (error.code !== 85) {
        throw error;
      }
    }

    logger.step('Creating indexes for Categories collection...');

    // Categories indexes
    const categoriesCollection = db.collection('categories');

    const categoryIndexes = [
      { slug: 1 },
      { isActive: 1 },
      { name: 1 },
    ];

    for (const index of categoryIndexes) {
      try {
        await categoriesCollection.createIndex(index);
        logger.data(`Created index: ${JSON.stringify(index)}`);
      } catch (error) {
        if (error.code !== 85) {
          throw error;
        }
      }
    }

    logger.step('Creating indexes for Orders collection...');

    // Orders indexes
    const ordersCollection = db.collection('orders');

    const orderIndexes = [
      { userId: 1 },
      { orderNumber: 1 },
      { status: 1 },
      { createdAt: -1 },
    ];

    for (const index of orderIndexes) {
      try {
        await ordersCollection.createIndex(index);
        logger.data(`Created index: ${JSON.stringify(index)}`);
      } catch (error) {
        if (error.code !== 85) {
          throw error;
        }
      }
    }

    // Compound index for orders
    try {
      await ordersCollection.createIndex(
        { userId: 1, status: 1 },
        { name: 'orders_user_status' }
      );
      logger.success('Created compound index on orders');
    } catch (error) {
      if (error.code !== 85) {
        throw error;
      }
    }

    logger.step('Creating indexes for Addresses collection...');

    // Addresses indexes
    const addressesCollection = db.collection('addresses');

    const addressIndexes = [
      { userId: 1 },
      { userId: 1, isDefault: 1 },
    ];

    for (const index of addressIndexes) {
      try {
        await addressesCollection.createIndex(index);
        logger.data(`Created index: ${JSON.stringify(index)}`);
      } catch (error) {
        if (error.code !== 85) {
          throw error;
        }
      }
    }

    logger.step('Creating indexes for Users collection...');

    // Users indexes (email is already unique in schema)
    const usersCollection = db.collection('users');

    try {
      await usersCollection.createIndex({ email: 1 }, { unique: true });
      logger.success('Created unique index on users.email');
    } catch (error) {
      if (error.code !== 85) {
        throw error;
      }
    }

    logger.success('\n✓ All indexes created successfully');
  } catch (error) {
    logger.error(`Error creating indexes: ${error.message}`);
    throw error;
  }
}

/**
 * Rollback: Drop all indexes (be careful!)
 */
async function down(db) {
  try {
    logger.warning('Dropping indexes...');

    const collections = ['products', 'categories', 'orders', 'addresses', 'users'];

    for (const collectionName of collections) {
      const collection = db.collection(collectionName);
      const indexes = await collection.indexes();

      for (const index of indexes) {
        if (index.name !== '_id_') {
          try {
            await collection.dropIndex(index.name);
            logger.data(`Dropped index: ${index.name} from ${collectionName}`);
          } catch (error) {
            logger.warning(`Could not drop index ${index.name}: ${error.message}`);
          }
        }
      }
    }

    logger.success('✓ Indexes dropped');
  } catch (error) {
    logger.error(`Error dropping indexes: ${error.message}`);
    throw error;
  }
}

module.exports = {
  up,
  down,
  description: 'Create initial database indexes for optimal performance',
};
