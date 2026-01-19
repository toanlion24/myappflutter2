/**
 * Script để đồng bộ giữa Backend Models (Mongoose) và Flutter Models (Dart)
 * 
 * Script này giúp:
 * 1. Kiểm tra đồng bộ giữa backend và Flutter models
 * 2. Tạo Flutter model từ backend schema (nếu cần)
 * 3. Validate field mapping giữa snake_case (backend) và camelCase (Flutter)
 * 
 * Usage:
 *   node scripts/sync-models.js
 *   node scripts/sync-models.js --check
 *   node scripts/sync-models.js --generate Product
 */

const fs = require('fs');
const path = require('path');
const mongoose = require('mongoose');
require('dotenv').config();

// Import models
const Product = require('../src/models/Product');
const User = require('../src/models/User');
const Order = require('../src/models/Order');
const Category = require('../src/models/Category');

// Mapping giữa backend models và Flutter models
const MODEL_MAPPING = {
  Product: {
    backendPath: '../src/models/Product.js',
    flutterPath: '../../lib/models/product.dart',
    className: 'Product',
  },
  User: {
    backendPath: '../src/models/User.js',
    flutterPath: '../../lib/models/user.dart',
    className: 'User',
  },
  Order: {
    backendPath: '../src/models/Order.js',
    flutterPath: '../../lib/models/order.dart',
    className: 'Order',
  },
  Category: {
    backendPath: '../src/models/Category.js',
    flutterPath: '../../lib/models/category.dart',
    className: 'Category',
  },
};

/**
 * Convert camelCase to snake_case
 */
function toSnakeCase(str) {
  return str.replace(/([A-Z])/g, '_$1').toLowerCase().replace(/^_/, '');
}

/**
 * Convert snake_case to camelCase
 */
function toCamelCase(str) {
  return str.replace(/_([a-z])/g, (g) => g[1].toUpperCase());
}

/**
 * Extract fields từ Mongoose schema
 */
function extractSchemaFields(schema) {
  const fields = {};
  const paths = schema.paths;

  for (const [key, path] of Object.entries(paths)) {
    if (key === '_id' || key === '__v') continue;

    const fieldInfo = {
      type: path.instance || path.constructor.name,
      required: path.isRequired || false,
      default: path.defaultValue,
      enum: path.enumValues || null,
    };

    // Handle nested schemas
    if (path.schema) {
      fieldInfo.nested = extractSchemaFields(path.schema);
    }

    // Handle arrays
    if (path.$isMongooseArray) {
      fieldInfo.isArray = true;
      if (path.$embeddedSchemaType) {
        fieldInfo.arrayType = path.$embeddedSchemaType.instance;
      }
    }

    fields[key] = fieldInfo;
  }

  return fields;
}

/**
 * Extract fields từ Flutter model file
 */
function extractFlutterFields(filePath) {
  try {
    const content = fs.readFileSync(filePath, 'utf8');
    const fields = {};

    // Match: final Type fieldName;
    const fieldRegex = /final\s+(\w+(?:\?)?|\w+<.*?>|\w+\[\])\s+(\w+);/g;
    let match;

    while ((match = fieldRegex.exec(content)) !== null) {
      const type = match[1].trim();
      const name = match[2].trim();
      fields[name] = {
        type: type,
        nullable: type.includes('?'),
      };
    }

    return fields;
  } catch (error) {
    console.error(`❌ Error reading Flutter file: ${error.message}`);
    return {};
  }
}

/**
 * Compare backend và Flutter fields
 */
function compareFields(backendFields, flutterFields, modelName) {
  const issues = [];
  const backendFieldNames = Object.keys(backendFields);
  const flutterFieldNames = Object.keys(flutterFields);

  // Check missing fields in Flutter
  for (const backendField of backendFieldNames) {
    const snakeCase = toSnakeCase(backendField);
    const camelCase = toCamelCase(snakeCase);

    // Check both camelCase và snake_case versions
    if (!flutterFields[camelCase] && !flutterFields[snakeCase] && backendField !== '_id') {
      issues.push({
        type: 'missing_in_flutter',
        field: backendField,
        message: `Field "${backendField}" exists in backend but not in Flutter model`,
      });
    }
  }

  // Check extra fields in Flutter (có thể là computed properties)
  // Skip for now - computed properties are OK

  return issues;
}

/**
 * Check synchronization cho một model
 */
async function checkModelSync(modelName) {
  const mapping = MODEL_MAPPING[modelName];
  if (!mapping) {
    console.error(`❌ Model "${modelName}" not found in mapping`);
    return null;
  }

  console.log(`\n📋 Checking ${modelName}...`);

  // Get backend schema
  let Model;
  try {
    Model = require(mapping.backendPath);
  } catch (error) {
    console.error(`❌ Error loading backend model: ${error.message}`);
    return null;
  }

  const backendFields = extractSchemaFields(Model.schema);
  console.log(`   Backend fields: ${Object.keys(backendFields).length}`);

  // Get Flutter fields
  const flutterPath = path.resolve(__dirname, mapping.flutterPath);
  const flutterFields = extractFlutterFields(flutterPath);
  console.log(`   Flutter fields: ${Object.keys(flutterFields).length}`);

  // Compare
  const issues = compareFields(backendFields, flutterFields, modelName);

  if (issues.length === 0) {
    console.log(`   ✅ ${modelName} is synchronized`);
    return { model: modelName, synced: true, issues: [] };
  } else {
    console.log(`   ⚠️  Found ${issues.length} issues:`);
    issues.forEach((issue) => {
      console.log(`      - ${issue.message}`);
    });
    return { model: modelName, synced: false, issues };
  }
}

/**
 * Main function
 */
async function main() {
  const args = process.argv.slice(2);
  const command = args[0] || 'check';

  // Connect to MongoDB
  try {
    await mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/ecommerce');
    console.log('✅ Connected to MongoDB');
  } catch (error) {
    console.error('❌ MongoDB connection error:', error.message);
    process.exit(1);
  }

  if (command === 'check') {
    console.log('🔍 Checking model synchronization...\n');

    const results = [];
    for (const modelName of Object.keys(MODEL_MAPPING)) {
      const result = await checkModelSync(modelName);
      if (result) {
        results.push(result);
      }
    }

    console.log('\n📊 Summary:');
    const synced = results.filter((r) => r.synced).length;
    const total = results.length;
    console.log(`   Synchronized: ${synced}/${total}`);

    if (synced < total) {
      console.log('\n⚠️  Some models are not synchronized. Please update Flutter models.');
      process.exit(1);
    } else {
      console.log('\n✅ All models are synchronized!');
    }
  } else if (command === 'generate') {
    const modelName = args[1];
    if (!modelName) {
      console.error('❌ Please specify model name: node sync-models.js --generate Product');
      process.exit(1);
    }
    console.log(`📝 Generating Flutter model for ${modelName}...`);
    // TODO: Implement model generation
    console.log('⚠️  Model generation not implemented yet');
  } else {
    console.error(`❌ Unknown command: ${command}`);
    console.log('Usage:');
    console.log('  node sync-models.js [--check]');
    console.log('  node sync-models.js --generate <ModelName>');
    process.exit(1);
  }

  await mongoose.disconnect();
}

// Run
main().catch(console.error);
