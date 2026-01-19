/**
 * Standardized success response
 * @param {Object} res - Express response object
 * @param {*} data - Response data
 * @param {String} message - Success message
 * @param {Number} statusCode - HTTP status code
 */
const sendSuccess = (res, data = null, message = 'Success', statusCode = 200) => {
  res.status(statusCode).json({
    success: true,
    data,
    message,
  });
};

/**
 * Standardized error response
 * @param {Object} res - Express response object
 * @param {String} message - Error message
 * @param {String} code - Error code
 * @param {Number} statusCode - HTTP status code
 * @param {Object} details - Additional error details
 */
const sendError = (res, message = 'An error occurred', code = 'SERVER_ERROR', statusCode = 500, details = {}) => {
  res.status(statusCode).json({
    success: false,
    error: {
      code,
      message,
      details,
    },
  });
};

module.exports = {
  sendSuccess,
  sendError,
};
