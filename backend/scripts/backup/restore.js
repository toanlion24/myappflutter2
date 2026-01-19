#!/usr/bin/env node

/**
 * Database Restore Script
 * 
 * Usage:
 *   node scripts/backup/restore.js <backup-file>           # Restore from backup
 *   node scripts/backup/restore.js <backup-file> --drop    # Drop existing data before restore
 */

const { exec } = require('child_process');
const fs = require('fs');
const path = require('path');
const { promisify } = require('util');
const readline = require('readline');
const logger = require('../utils/logger');
require('dotenv').config();

const execAsync = promisify(exec);
const BACKUPS_DIR = path.join(__dirname, '../../backups');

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
 * Check if mongorestore is available
 */
async function checkMongorestore() {
  try {
    await execAsync('mongorestore --version');
    return true;
  } catch (error) {
    return false;
  }
}

/**
 * Prompt user for confirmation
 */
function askQuestion(query) {
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout,
  });

  return new Promise((resolve) => {
    rl.question(query, (answer) => {
      rl.close();
      resolve(answer.toLowerCase() === 'yes' || answer.toLowerCase() === 'y');
    });
  });
}

/**
 * Extract backup if compressed
 */
async function extractBackup(backupPath) {
  if (backupPath.endsWith('.tar.gz')) {
    logger.step('Extracting compressed backup...');
    const extractPath = backupPath.replace('.tar.gz', '');

    const tarCommand = process.platform === 'win32'
      ? `tar -xzf "${backupPath}" -C "${path.dirname(backupPath)}"`
      : `tar -xzf "${backupPath}" -C "${path.dirname(backupPath)}"`;

    try {
      await execAsync(tarCommand);
      logger.success('Backup extracted');
      return extractPath;
    } catch (error) {
      throw new Error(`Failed to extract backup: ${error.message}`);
    }
  }

  return backupPath;
}

/**
 * Restore database from backup
 */
async function restoreDatabase(backupPath, drop = false) {
  try {
    // Check if mongorestore is available
    const hasMongorestore = await checkMongorestore();
    if (!hasMongorestore) {
      throw new Error(
        'mongorestore is not installed or not in PATH. ' +
        'Please install MongoDB Database Tools: https://www.mongodb.com/try/download/database-tools'
      );
    }

    // Verify backup file exists
    if (!fs.existsSync(backupPath)) {
      throw new Error(`Backup file not found: ${backupPath}`);
    }

    const mongoUri = getMongoUri();
    const dbName = getDatabaseName(mongoUri);

    logger.step(`Restoring database: ${dbName}`);
    logger.info(`Backup file: ${backupPath}`);

    if (drop) {
      logger.warning('⚠️  DROP mode: Existing data will be deleted!');
    }

    // Extract if compressed
    let restorePath = backupPath;
    if (backupPath.endsWith('.tar.gz')) {
      restorePath = await extractBackup(backupPath);
    }

    // Verify backup directory structure
    if (!fs.statSync(restorePath).isDirectory()) {
      throw new Error('Invalid backup format: Expected directory');
    }

    // Check if database directory exists in backup
    const dbBackupPath = path.join(restorePath, dbName);
    if (!fs.existsSync(dbBackupPath)) {
      // Try to find any database directory
      const dirs = fs.readdirSync(restorePath).filter((item) => {
        return fs.statSync(path.join(restorePath, item)).isDirectory();
      });

      if (dirs.length > 0) {
        logger.warning(`Database directory '${dbName}' not found, using '${dirs[0]}'`);
        restorePath = path.join(restorePath, dirs[0]);
      } else {
        throw new Error('No database directory found in backup');
      }
    } else {
      restorePath = dbBackupPath;
    }

    // Build mongorestore command
    let command = `mongorestore --uri="${mongoUri}" "${restorePath}"`;

    if (drop) {
      command += ' --drop';
    }

    // Safety check: ask for confirmation
    if (!drop) {
      logger.warning('\n⚠️  This will restore data. Existing data may be overwritten.');
      const confirmed = await askQuestion('Continue? (yes/no): ');

      if (!confirmed) {
        logger.info('Restore cancelled');
        return;
      }
    }

    // Execute restore
    logger.info('\nRunning mongorestore...');
    const { stdout, stderr } = await execAsync(command);

    if (stderr && !stderr.includes('restoring')) {
      logger.warning(`mongorestore warnings: ${stderr}`);
    }

    logger.success('✓ Database restored successfully');

    // Cleanup extracted files if they were compressed
    if (backupPath.endsWith('.tar.gz')) {
      const extractedDir = backupPath.replace('.tar.gz', '');
      if (fs.existsSync(extractedDir)) {
        fs.rmSync(extractedDir, { recursive: true, force: true });
        logger.info('Cleaned up extracted files');
      }
    }
  } catch (error) {
    logger.error(`Restore failed: ${error.message}`);
    throw error;
  }
}

/**
 * List available backups
 */
function listBackups() {
  if (!fs.existsSync(BACKUPS_DIR)) {
    logger.info('No backups directory found');
    return;
  }

  const files = fs.readdirSync(BACKUPS_DIR)
    .filter((file) => file.endsWith('.tar.gz') || fs.statSync(path.join(BACKUPS_DIR, file)).isDirectory())
    .sort()
    .reverse();

  if (files.length === 0) {
    logger.info('No backups found');
    return;
  }

  logger.info('\nAvailable backups:');
  logger.info('─'.repeat(60));

  files.forEach((file, index) => {
    const filePath = path.join(BACKUPS_DIR, file);
    const stats = fs.statSync(filePath);
    const sizeMB = (stats.size / (1024 * 1024)).toFixed(2);
    const date = stats.mtime.toISOString().slice(0, 19).replace('T', ' ');

    logger.info(`${index + 1}. ${file}`);
    logger.data(`   Size: ${sizeMB} MB | Date: ${date}`);
  });

  logger.info('─'.repeat(60));
}

/**
 * Main function
 */
async function main() {
  try {
    const args = process.argv.slice(2);
    const drop = args.includes('--drop');

    if (args.includes('--list') || args.includes('-l')) {
      listBackups();
      return;
    }

    const backupFile = args.find((arg) => !arg.startsWith('--'));

    if (!backupFile) {
      logger.error('No backup file specified');
      logger.info('\nUsage:');
      logger.info('  node scripts/backup/restore.js <backup-file>');
      logger.info('  node scripts/backup/restore.js <backup-file> --drop');
      logger.info('  node scripts/backup/restore.js --list');
      process.exit(1);
    }

    // Resolve backup path
    let backupPath = backupFile;
    if (!path.isAbsolute(backupPath)) {
      // Try relative to backups directory
      const relativePath = path.join(BACKUPS_DIR, backupPath);
      if (fs.existsSync(relativePath)) {
        backupPath = relativePath;
      } else if (!fs.existsSync(backupPath)) {
        throw new Error(`Backup file not found: ${backupFile}`);
      }
    }

    logger.info('🔄 Database Restore Tool\n');

    await restoreDatabase(backupPath, drop);

    logger.info('\n✓ Restore completed successfully');
  } catch (error) {
    logger.error(`\n✗ Restore failed: ${error.message}`);
    console.error(error);
    process.exit(1);
  }
}

// Run main function
main();
