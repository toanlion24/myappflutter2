#!/usr/bin/env node

/**
 * Main seed script
 * Usage:
 *   node scripts/seed/index.js                    # Seed all data
 *   node scripts/seed/index.js --reset            # Reset and seed all data
 *   node scripts/seed/index.js --categories-only # Seed only categories
 *   node scripts/seed/index.js --products-only  # Seed only products
 *   node scripts/seed/index.js --users-only      # Seed only admin user
 */

const { connectDB, disconnectDB } = require('../utils/dbConnection');
const logger = require('../utils/logger');
const seedCategories = require('./seedCategories');
const seedProducts = require('./seedProducts');
const seedUsers = require('./seedUsers');

// Parse command line arguments
const args = process.argv.slice(2);
const reset = args.includes('--reset');
const categoriesOnly = args.includes('--categories-only');
const productsOnly = args.includes('--products-only');
const usersOnly = args.includes('--users-only');

async function main() {
  try {
    logger.info('🌱 Starting database seeding...\n');

    // Connect to database
    await connectDB();

    if (reset) {
      logger.warning('⚠️  RESET mode: Existing data will be deleted!\n');
    }

    // Seed based on flags
    if (categoriesOnly) {
      await seedCategories(reset);
    } else if (productsOnly) {
      await seedProducts(reset);
    } else if (usersOnly) {
      await seedUsers(reset);
    } else {
      // Seed all
      const categories = await seedCategories(reset);
      await seedProducts(reset);
      await seedUsers(reset);

      logger.success('\n✓ Database seeding completed successfully!');
      logger.info(`  - Categories: ${categories.length}`);
      logger.info(`  - Products: Check logs above`);
      logger.info(`  - Admin user: admin@example.com`);
    }

    // Disconnect from database
    await disconnectDB();
    logger.info('\n✓ Seeding process completed');
  } catch (error) {
    logger.error(`\n✗ Seeding failed: ${error.message}`);
    console.error(error);
    await disconnectDB();
    process.exit(1);
  }
}

// Run main function
main();
