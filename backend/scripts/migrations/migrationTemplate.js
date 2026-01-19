/**
 * Migration Template
 * 
 * Copy this file and rename it with format: {timestamp}_{description}.js
 * Example: 001_initial_schema.js, 002_add_product_tags.js
 * 
 * Timestamp format: YYYYMMDDHHMMSS or sequential number (001, 002, ...)
 */

/**
 * Migration: {Description}
 * Date: {Date}
 * 
 * @param {Object} db - MongoDB database instance
 * @returns {Promise<void>}
 */
async function up(db) {
  // Write your migration logic here
  // Example:
  // await db.collection('products').createIndex({ name: 1 });
  
  throw new Error('Migration not implemented');
}

/**
 * Rollback migration
 * 
 * @param {Object} db - MongoDB database instance
 * @returns {Promise<void>}
 */
async function down(db) {
  // Write your rollback logic here
  // Example:
  // await db.collection('products').dropIndex('name_1');
  
  throw new Error('Rollback not implemented');
}

module.exports = {
  up,
  down,
  description: '{Migration description}',
};
