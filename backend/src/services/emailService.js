/**
 * Email Service
 * Service để gửi email (reset password, verification, etc.)
 * 
 * Note: Đây là mock service. Trong production, cần tích hợp với:
 * - SendGrid, Mailgun, AWS SES, hoặc Nodemailer với SMTP
 */

const logger = require('../../scripts/utils/logger');

/**
 * Send reset password email
 * @param {String} email - User email
 * @param {String} resetToken - Reset token
 * @returns {Promise<void>}
 */
const sendResetPasswordEmail = async (email, resetToken) => {
  try {
    // TODO: Implement real email sending
    // Example with Nodemailer:
    // await transporter.sendMail({
    //   from: 'noreply@yourapp.com',
    //   to: email,
    //   subject: 'Reset Password',
    //   html: `Click here to reset: ${process.env.FRONTEND_URL}/reset-password?token=${resetToken}`
    // });

    // Mock implementation - log to console
    const resetUrl = `${process.env.FRONTEND_URL || 'http://localhost:3000'}/reset-password?token=${resetToken}`;
    
    logger.data(`📧 Reset Password Email (Mock)`);
    logger.data(`   To: ${email}`);
    logger.data(`   Reset URL: ${resetUrl}`);
    logger.data(`   Token: ${resetToken}`);
    logger.data(`   ⚠️  In production, this would send a real email`);
    
    // Simulate async email sending
    await new Promise(resolve => setTimeout(resolve, 100));
    
    return true;
  } catch (error) {
    logger.error(`Error sending reset password email: ${error.message}`);
    throw error;
  }
};

/**
 * Send verification email
 * @param {String} email - User email
 * @param {String} verificationToken - Verification token
 * @returns {Promise<void>}
 */
const sendVerificationEmail = async (email, verificationToken) => {
  try {
    // TODO: Implement real email sending
    
    // Mock implementation
    const verifyUrl = `${process.env.FRONTEND_URL || 'http://localhost:3000'}/verify-email?token=${verificationToken}`;
    
    logger.data(`📧 Verification Email (Mock)`);
    logger.data(`   To: ${email}`);
    logger.data(`   Verify URL: ${verifyUrl}`);
    logger.data(`   Token: ${verificationToken}`);
    logger.data(`   ⚠️  In production, this would send a real email`);
    
    // Simulate async email sending
    await new Promise(resolve => setTimeout(resolve, 100));
    
    return true;
  } catch (error) {
    logger.error(`Error sending verification email: ${error.message}`);
    throw error;
  }
};

module.exports = {
  sendResetPasswordEmail,
  sendVerificationEmail,
};
