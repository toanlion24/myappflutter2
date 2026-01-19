#!/usr/bin/env node

/**
 * Database Backup Script
 * 
 * Usage:
 *   node scripts/backup/backup.js                    # Backup all collections
 *   node scripts/backup/backup.js --collections products,categories  # Backup specific collections
 */

const { exec } = require('child_process');
const fs = require('fs');
const path = require('path');
const { promisify } = require('util');
const logger = require('../utils/logger');
require('dotenv').config();

const execAsync = promisify(exec);
const BACKUPS_DIR = path.join(__dirname, '../../backups');

/**
 * Ensure backups directory exists
 */
function ensureBackupsDir() {
  if (!fs.existsSync(BACKUPS_DIR)) {
    fs.mkdirSync(BACKUPS_DIR, { recursive: true });
    logger.info(`Created backups directory: ${BACKUPS_DIR}`);
  }
}

/**
 * Get MongoDB connection string from environment
 */
function getMongoUri() {
  const uri = process.env.MONGODB_URI;
  if (!uri) {
    throw new Error('MONGODB_URI is not defined in environment variables');
  }
  return uri;
}

/**
 * Get database name from connection string
 */
function getDatabaseName(uri) {
  try {
    const match = uri.match(/\/([^/?]+)(\?|$)/);
    return match ? match[1] : 'ecommerce';
  } catch (error) {
    logger.warning('Could not parse database name from URI, using default: ecommerce');
    return 'ecommerce';
  }
}

/**
 * Create backup filename with timestamp
 */
function getBackupFilename(dbName, collections = null) {
  const timestamp = new Date().toISOString().replace(/[:.]/g, '-').slice(0, -5);
  const collectionsSuffix = collections ? `_${collections.replace(/,/g, '_')}` : '';
  return `${dbName}${collectionsSuffix}_${timestamp}`;
}

/**
 * Check if mongodump is available
 */
async function checkMongodump() {
  try {
    await execAsync('mongodump --version');
    return true;
  } catch (error) {
    return false;
  }
}

/**
 * Backup database using mongodump
 */
async function backupDatabase(collections = null) {
  try {
    // Check if mongodump is available
    const hasMongodump = await checkMongodump();
    if (!hasMongodump) {
      throw new Error(
        'mongodump is not installed or not in PATH. ' +
        'Please install MongoDB Database Tools: https://www.mongodb.com/try/download/database-tools'
      );
    }

    ensureBackupsDir();

    const mongoUri = getMongoUri();
    const dbName = getDatabaseName(mongoUri);
    const backupName = getBackupFilename(dbName, collections);
    const backupPath = path.join(BACKUPS_DIR, backupName);

    logger.step(`Creating backup: ${backupName}`);

    // Build mongodump command
    let command = `mongodump --uri="${mongoUri}" --out="${backupPath}"`;

    if (collections) {
      const collectionList = collections.split(',').map((c) => c.trim()).join(' ');
      command += ` --collection=${collectionList}`;
      logger.info(`Backing up collections: ${collections}`);
    } else {
      logger.info('Backing up all collections');
    }

    // Execute backup
    logger.info('Running mongodump...');
    const { stdout, stderr } = await execAsync(command);

    if (stderr && !stderr.includes('writing')) {
      logger.warning(`mongodump warnings: ${stderr}`);
    }

    // Compress backup
    logger.step('Compressing backup...');
    const tarCommand = process.platform === 'win32'
      ? `tar -czf "${backupPath}.tar.gz" -C "${BACKUPS_DIR}" "${backupName}"`
      : `tar -czf "${backupPath}.tar.gz" -C "${BACKUPS_DIR}" "${backupName}"`;

    try {
      await execAsync(tarCommand);
      
      // Remove uncompressed directory
      fs.rmSync(backupPath, { recursive: true, force: true });
      
      logger.success(`✓ Backup created: ${backupName}.tar.gz`);
      logger.info(`  Location: ${backupPath}.tar.gz`);
      
      // Get file size
      const stats = fs.statSync(`${backupPath}.tar.gz`);
      const fileSizeMB = (stats.size / (1024 * 1024)).toFixed(2);
      logger.info(`  Size: ${fileSizeMB} MB`);
    } catch (error) {
      logger.warning(`Could not compress backup: ${error.message}`);
      logger.info(`Backup saved uncompressed at: ${backupPath}`);
    }

    return backupPath;
  } catch (error) {
    logger.error(`Backup failed: ${error.message}`);
    throw error;
  }
}

/**
 * List existing backups
 */
function listBackups() {
  ensureBackupsDir();
  const files = fs.readdirSync(BACKUPS_DIR)
    .filter((file) => file.endsWith('.tar.gz') || fs.statSync(path.join(BACKUPS_DIR, file)).isDirectory())
    .sort()
    .reverse();

  if (files.length === 0) {
    logger.info('No backups found');
    return;
  }

  logger.info('\nExisting backups:');
  logger.info('─'.repeat(60));

  files.forEach((file) => {
    const filePath = path.join(BACKUPS_DIR, file);
    const stats = fs.statSync(filePath);
    const sizeMB = (stats.size / (1024 * 1024)).toFixed(2);
    const date = stats.mtime.toISOString().slice(0, 19).replace('T', ' ');

    logger.info(`${file}`);
    logger.data(`  Size: ${sizeMB} MB | Date: ${date}`);
  });

  logger.info('─'.repeat(60));
}

/**
 * Main function
 */
async function main() {
  try {
    const args = process.argv.slice(2);
    const collections = args.find((arg) => arg.startsWith('--collections='))?.split('=')[1];

    if (args.includes('--list') || args.includes('-l')) {
      listBackups();
      return;
    }

    logger.info('💾 Database Backup Tool\n');

    await backupDatabase(collections);

    logger.info('\n✓ Backup completed successfully');
  } catch (error) {
    logger.error(`\n✗ Backup failed: ${error.message}`);
    console.error(error);
    process.exit(1);
  }
}

// Run main function
main();
