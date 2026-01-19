/**
 * Logger utility for scripts
 * Provides colored console output for better readability
 */

const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  dim: '\x1b[2m',
  red: '\x1b[31m',
  green: '\x1b[32m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  magenta: '\x1b[35m',
  cyan: '\x1b[36m',
};

const logger = {
  info: (message) => {
    console.log(`${colors.blue}ℹ${colors.reset} ${message}`);
  },

  success: (message) => {
    console.log(`${colors.green}✓${colors.reset} ${message}`);
  },

  error: (message) => {
    console.error(`${colors.red}✗${colors.reset} ${message}`);
  },

  warning: (message) => {
    console.warn(`${colors.yellow}⚠${colors.reset} ${message}`);
  },

  step: (message) => {
    console.log(`\n${colors.cyan}→${colors.reset} ${colors.bright}${message}${colors.reset}`);
  },

  data: (message) => {
    console.log(`${colors.dim}  ${message}${colors.reset}`);
  },
};

module.exports = logger;
