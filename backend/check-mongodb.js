#!/usr/bin/env node

/**
 * Script kiểm tra MongoDB connection
 * Usage: node check-mongodb.js
 */

require('dotenv').config();
const mongoose = require('mongoose');

async function checkMongoDB() {
  console.log('🔍 Kiểm tra kết nối MongoDB...\n');
  
  const mongoUri = process.env.MONGODB_URI;
  
  if (!mongoUri) {
    console.error('❌ MONGODB_URI không được tìm thấy trong file .env');
    console.log('\n📝 Hãy kiểm tra file backend/.env có chứa:');
    console.log('   MONGODB_URI=mongodb://localhost:27017/ecommerce');
    console.log('\n   Hoặc nếu dùng MongoDB Atlas:');
    console.log('   MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/ecommerce');
    process.exit(1);
  }
  
  console.log(`📡 Đang kết nối đến: ${mongoUri.replace(/\/\/.*@/, '//***:***@')}\n`);
  
  try {
    await mongoose.connect(mongoUri, {
      useNewUrlParser: true,
      useUnifiedTopology: true,
      serverSelectionTimeoutMS: 5000, // Timeout sau 5 giây
    });
    
    console.log('✅ Kết nối MongoDB thành công!');
    console.log(`   Host: ${mongoose.connection.host}`);
    console.log(`   Database: ${mongoose.connection.name}`);
    
    // Test ping
    await mongoose.connection.db.admin().ping();
    console.log('✅ Database ping thành công!');
    
    await mongoose.disconnect();
    console.log('\n✅ MongoDB đã sẵn sàng để sử dụng!');
    console.log('\n📋 Bước tiếp theo:');
    console.log('   1. npm run migrate  - Chạy migrations');
    console.log('   2. npm run seed     - Seed dữ liệu mẫu');
    console.log('   3. npm run dev      - Khởi động server');
    
  } catch (error) {
    console.error('\n❌ Không thể kết nối đến MongoDB!');
    console.error(`   Lỗi: ${error.message}\n`);
    
    if (error.message.includes('ECONNREFUSED')) {
      console.log('💡 MongoDB không đang chạy. Hãy:');
      console.log('   - Windows: net start MongoDB');
      console.log('   - Mac: brew services start mongodb-community');
      console.log('   - Linux: sudo systemctl start mongod');
      console.log('   - Hoặc sử dụng MongoDB Atlas (cloud)');
      console.log('\n📖 Xem hướng dẫn chi tiết: docs/SETUP_MONGODB.md');
    } else if (error.message.includes('authentication')) {
      console.log('💡 Lỗi xác thực. Kiểm tra:');
      console.log('   - Username/password trong connection string');
      console.log('   - IP đã được whitelist trong MongoDB Atlas');
      console.log('   - Nếu password có ký tự đặc biệt, cần URL encode');
      console.log('\n📖 Xem hướng dẫn: docs/SETUP_MONGODB_ATLAS.md');
    } else if (error.message.includes('timeout')) {
      console.log('💡 Timeout khi kết nối. Kiểm tra:');
      console.log('   - Internet connection');
      console.log('   - Firewall settings');
      console.log('   - MongoDB Atlas cluster đang hoạt động');
      console.log('   - Vào Atlas dashboard kiểm tra cluster status');
      console.log('\n📖 Xem hướng dẫn: docs/SETUP_MONGODB_ATLAS.md');
    }
    
    process.exit(1);
  }
}

checkMongoDB();
