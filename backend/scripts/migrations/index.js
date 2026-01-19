#!/usr/bin/env node

/**
 * Migration Runner
 * 
 * Usage:
 *   node scripts/migrations/index.js        # Run pending migrations
 *   node scripts/migrations/index.js up     # Run pending migrations
 *   node scripts/migrations/index.js down   # Rollback last migration
 *   node scripts/migrations/index.js status # Show migration status
 */

const fs = require('fs');
const path = require('path');
const { connectDB, disconnectDB } = require('../utils/dbConnection');
const logger = require('../utils/logger');

const MIGRATIONS_DIR = __dirname;
const MIGRATIONS_COLLECTION = 'migrations';

/**
 * Get all migration files
 */
function getMigrationFiles() {
  const files = fs.readdirSync(MIGRATIONS_DIR)
    .filter((file) => file.endsWith('.js') && file !== 'index.js' && file !== 'migrationTemplate.js')
    .sort();

  return files.map((file) => ({
    name: file,
    path: path.join(MIGRATIONS_DIR, file),
  }));
}

/**
 * Get migration module
 */
function loadMigration(migrationPath) {
  try {
    return require(migrationPath);
  } catch (error) {
    logger.error(`Error loading migration ${migrationPath}: ${error.message}`);
    throw error;
  }
}

/**
 * Get executed migrations
 */
async function getExecutedMigrations(db) {
  try {
    const migrations = await db.collection(MIGRATIONS_COLLECTION).find({}).toArray();
    return migrations.map((m) => m.name);
  } catch (error) {
    // Collection doesn't exist yet, return empty array
    return [];
  }
}

/**
 * Mark migration as executed
 */
async function markMigrationExecuted(db, migrationName, direction) {
  const collection = db.collection(MIGRATIONS_COLLECTION);

  if (direction === 'up') {
    await collection.insertOne({
      name: migrationName,
      executedAt: new Date(),
      direction: 'up',
    });
  } else {
    await collection.deleteOne({ name: migrationName });
  }
}

/**
 * Run migrations
 */
async function runMigrations(direction = 'up') {
  try {
    const mongoose = require('mongoose');
    const db = mongoose.connection.db;

    // Ensure migrations collection exists
    await db.createCollection(MIGRATIONS_COLLECTION);

    const migrationFiles = getMigrationFiles();
    const executedMigrations = await getExecutedMigrations(db);

    if (direction === 'up') {
      // Run pending migrations
      const pendingMigrations = migrationFiles.filter(
        (m) => !executedMigrations.includes(m.name)
      );

      if (pendingMigrations.length === 0) {
        logger.info('No pending migrations');
        return;
      }

      logger.step(`Running ${pendingMigrations.length} pending migration(s)...`);

      for (const migration of pendingMigrations) {
        logger.info(`\nRunning migration: ${migration.name}`);
        const migrationModule = loadMigration(migration.path);

        if (!migrationModule.up) {
          throw new Error(`Migration ${migration.name} does not have an 'up' function`);
        }

        await migrationModule.up(db);
        await markMigrationExecuted(db, migration.name, 'up');
        logger.success(`✓ Migration ${migration.name} completed`);
      }

      logger.success('\n✓ All migrations completed successfully');
    } else if (direction === 'down') {
      // Rollback last migration
      if (executedMigrations.length === 0) {
        logger.info('No migrations to rollback');
        return;
      }

      const lastMigrationName = executedMigrations[executedMigrations.length - 1];
      const migration = migrationFiles.find((m) => m.name === lastMigrationName);

      if (!migration) {
        logger.warning(`Migration file not found: ${lastMigrationName}`);
        return;
      }

      logger.warning(`\nRolling back migration: ${lastMigrationName}`);
      const migrationModule = loadMigration(migration.path);

      if (!migrationModule.down) {
        throw new Error(`Migration ${lastMigrationName} does not have a 'down' function`);
      }

      await migrationModule.down(db);
      await markMigrationExecuted(db, lastMigrationName, 'down');
      logger.success(`✓ Migration ${lastMigrationName} rolled back`);
    } else if (direction === 'status') {
      // Show migration status
      logger.info('\nMigration Status:');
      logger.info('─'.repeat(50));

      for (const migration of migrationFiles) {
        const isExecuted = executedMigrations.includes(migration.name);
        const status = isExecuted ? '✓ Executed' : '○ Pending';
        const migrationModule = loadMigration(migration.path);
        const description = migrationModule.description || 'No description';

        logger.info(`${status} - ${migration.name}`);
        logger.data(`  ${description}`);
      }

      logger.info('─'.repeat(50));
      logger.info(`Total: ${migrationFiles.length} migrations`);
      logger.info(`Executed: ${executedMigrations.length}`);
      logger.info(`Pending: ${migrationFiles.length - executedMigrations.length}`);
    }
  } catch (error) {
    logger.error(`Migration error: ${error.message}`);
    throw error;
  }
}

/**
 * Main function
 */
async function main() {
  try {
    const direction = process.argv[2] || 'up';

    if (!['up', 'down', 'status'].includes(direction)) {
      logger.error(`Invalid direction: ${direction}`);
      logger.info('Usage: node scripts/migrations/index.js [up|down|status]');
      process.exit(1);
    }

    logger.info('🔄 Migration Runner\n');

    if (direction !== 'status') {
      await connectDB();
    } else {
      // For status, we still need connection
      await connectDB();
    }

    await runMigrations(direction);

    if (direction !== 'status') {
      await disconnectDB();
    } else {
      await disconnectDB();
    }

    logger.info('\n✓ Migration process completed');
  } catch (error) {
    logger.error(`\n✗ Migration failed: ${error.message}`);
    console.error(error);
    await disconnectDB();
    process.exit(1);
  }
}

// Run main function
main();
