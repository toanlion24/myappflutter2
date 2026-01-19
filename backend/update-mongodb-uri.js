#!/usr/bin/env node

/**
 * Script helper để cập nhật MONGODB_URI trong file .env
 * Usage: node update-mongodb-uri.js "your_connection_string"
 */

const fs = require('fs');
const path = require('path');

function updateMongoDBUri(connectionString) {
  const envPath = path.join(__dirname, '.env');
  
  // Đọc file .env
  let envContent = '';
  if (fs.existsSync(envPath)) {
    envContent = fs.readFileSync(envPath, 'utf8');
  } else {
    console.error('❌ File .env không tồn tại!');
    console.log('💡 Tạo file .env từ .env.example');
    process.exit(1);
  }
  
  // Xử lý connection string
  // Thêm /ecommerce trước dấu ? nếu chưa có
  let processedUri = connectionString;
  
  // Kiểm tra xem đã có database name chưa
  if (!processedUri.includes('/ecommerce') && !processedUri.includes('/?') && !processedUri.includes('/&')) {
    // Thêm /ecommerce trước dấu ?
    processedUri = processedUri.replace(/\?/, '/ecommerce?');
  } else if (processedUri.includes('/?') && !processedUri.includes('/ecommerce')) {
    // Có dấu ? nhưng chưa có database name
    processedUri = processedUri.replace('/?', '/ecommerce?');
  }
  
  // Xử lý password có ký tự đặc biệt
  // Nếu password có @ và chưa được encode
  if (processedUri.includes('@@') && !processedUri.includes('%40')) {
    // Thay @@ đầu tiên thành %40@ (encode @ trong password)
    processedUri = processedUri.replace('@@', '%40@');
  }
  
  // Cập nhật hoặc thêm MONGODB_URI
  const lines = envContent.split('\n');
  let found = false;
  const updatedLines = lines.map(line => {
    if (line.trim().startsWith('MONGODB_URI=')) {
      found = true;
      return `MONGODB_URI=${processedUri}`;
    }
    return line;
  });
  
  if (!found) {
    // Thêm MONGODB_URI nếu chưa có
    updatedLines.push(`MONGODB_URI=${processedUri}`);
  }
  
  // Ghi lại file
  fs.writeFileSync(envPath, updatedLines.join('\n'), 'utf8');
  
  console.log('✅ Đã cập nhật MONGODB_URI trong file .env');
  console.log(`\n📝 Connection string đã được xử lý:`);
  console.log(`   ${processedUri.replace(/\/\/.*@/, '//***:***@')}`);
  console.log('\n💡 Lưu ý: Password đã được URL encode nếu có ký tự đặc biệt');
  console.log('\n📋 Bước tiếp theo:');
  console.log('   npm run check:mongodb  - Kiểm tra kết nối');
}

// Lấy connection string từ command line argument
const connectionString = process.argv[2];

if (!connectionString) {
  console.error('❌ Vui lòng cung cấp connection string!');
  console.log('\n📝 Usage:');
  console.log('   node update-mongodb-uri.js "mongodb+srv://user:pass@cluster.mongodb.net/?..."');
  process.exit(1);
}

updateMongoDBUri(connectionString);
