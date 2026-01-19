/**
 * Seed admin user data
 */
const User = require('../../src/models/User');
const logger = require('../utils/logger');
const { adminUserData } = require('./seedData');

/**
 * Seed admin user into database
 * @param {boolean} reset - Whether to delete existing admin user first
 * @returns {Promise<Object>} Created admin user
 */
const seedUsers = async (reset = false) => {
  try {
    logger.step('Seeding admin user...');

    // Check if admin user already exists
    let adminUser = await User.findOne({ email: adminUserData.email });

    if (adminUser) {
      if (reset) {
        logger.warning('Deleting existing admin user...');
        await User.deleteOne({ email: adminUserData.email });
        logger.success('Existing admin user deleted');
      } else {
        logger.data(`Admin user "${adminUserData.email}" already exists, skipping...`);
        return adminUser;
      }
    }

    // Create new admin user
    adminUser = new User(adminUserData);
    await adminUser.save();

    logger.success(`✓ Created admin user: ${adminUserData.email}`);
    logger.data(`  Password: ${adminUserData.password} (please change after first login)`);
    logger.data(`  Full Name: ${adminUserData.fullName}`);
    logger.data(`  Is Admin: ${adminUserData.isAdmin}`);

    return adminUser;
  } catch (error) {
    logger.error(`Error seeding admin user: ${error.message}`);
    throw error;
  }
};

module.exports = seedUsers;
