/**
 * Reusable database connection utility for scripts
 */
require('dotenv').config();
const mongoose = require('mongoose');
const logger = require('./logger');

let isConnected = false;

/**
 * Connect to MongoDB database
 * @returns {Promise<void>}
 */
const connectDB = async () => {
  if (isConnected) {
    logger.info('Using existing database connection');
    return;
  }

  try {
    const mongoUri = process.env.MONGODB_URI;
    
    if (!mongoUri) {
      throw new Error('MONGODB_URI is not defined in environment variables');
    }

    logger.info('Connecting to MongoDB...');
    
    await mongoose.connect(mongoUri, {
      useNewUrlParser: true,
      useUnifiedTopology: true,
    });

    isConnected = true;
    logger.success(`MongoDB Connected: ${mongoose.connection.host}`);
  } catch (error) {
    logger.error(`Database connection error: ${error.message}`);
    throw error;
  }
};

/**
 * Disconnect from MongoDB database
 * @returns {Promise<void>}
 */
const disconnectDB = async () => {
  if (!isConnected) {
    return;
  }

  try {
    await mongoose.disconnect();
    isConnected = false;
    logger.info('MongoDB disconnected');
  } catch (error) {
    logger.error(`Error disconnecting: ${error.message}`);
    throw error;
  }
};

/**
 * Cleanup function to ensure proper disconnection
 */
const cleanup = async () => {
  try {
    await disconnectDB();
    process.exit(0);
  } catch (error) {
    logger.error(`Cleanup error: ${error.message}`);
    process.exit(1);
  }
};

// Handle process termination
process.on('SIGINT', cleanup);
process.on('SIGTERM', cleanup);
process.on('uncaughtException', async (error) => {
  logger.error(`Uncaught exception: ${error.message}`);
  await cleanup();
});

module.exports = {
  connectDB,
  disconnectDB,
  cleanup,
};
