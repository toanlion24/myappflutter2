/**
 * Test Script for Auth API Endpoints
 * 
 * Usage: node scripts/test-auth-api.js
 */

const http = require('http');

const BASE_URL = 'http://localhost:3000/api';
const TEST_EMAIL = `test_${Date.now()}@example.com`;
const TEST_PASSWORD = '123456';
const TEST_FULL_NAME = 'Test User';

let authToken = null;
let userId = null;

/**
 * Make HTTP request
 */
function makeRequest(method, path, data = null, token = null) {
  return new Promise((resolve, reject) => {
    const url = new URL(path, BASE_URL);
    const options = {
      method: method,
      headers: {
        'Content-Type': 'application/json',
      },
    };

    if (token) {
      options.headers['Authorization'] = `Bearer ${token}`;
    }

    const req = http.request(url, options, (res) => {
      let body = '';
      res.on('data', (chunk) => {
        body += chunk;
      });
      res.on('end', () => {
        try {
          const parsed = JSON.parse(body);
          resolve({
            status: res.statusCode,
            data: parsed,
          });
        } catch (e) {
          resolve({
            status: res.statusCode,
            data: body,
          });
        }
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    if (data) {
      req.write(JSON.stringify(data));
    }

    req.end();
  });
}

/**
 * Test Health Check
 */
async function testHealthCheck() {
  console.log('\n📋 Test 1: Health Check');
  console.log('─'.repeat(50));
  try {
    const response = await makeRequest('GET', '/health');
    if (response.status === 200 && response.data.success) {
      console.log('✅ Health check passed');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Health check failed');
      console.log('   Status:', response.status);
      console.log('   Response:', response.data);
      return false;
    }
  } catch (error) {
    console.log('❌ Health check error:', error.message);
    console.log('   ⚠️  Make sure backend server is running: npm run dev');
    return false;
  }
}

/**
 * Test Register API
 */
async function testRegister() {
  console.log('\n📋 Test 2: Register API');
  console.log('─'.repeat(50));
  console.log(`   Email: ${TEST_EMAIL}`);
  console.log(`   Password: ${TEST_PASSWORD}`);
  console.log(`   Full Name: ${TEST_FULL_NAME}`);

  try {
    const response = await makeRequest('POST', '/auth/register', {
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      fullName: TEST_FULL_NAME,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 201 && response.data.success) {
      console.log('✅ Register successful');
      
      // Extract token and user data
      if (response.data.data) {
        authToken = response.data.data.token;
        userId = response.data.data.user?.id;
        console.log('   Token:', authToken ? '✓ Received' : '✗ Missing');
        console.log('   User ID:', userId || '✗ Missing');
        console.log('   User Data:', JSON.stringify(response.data.data.user, null, 2));
      } else {
        console.log('   ⚠️  Response format unexpected');
        console.log('   Response:', JSON.stringify(response.data, null, 2));
      }
      return true;
    } else {
      console.log('❌ Register failed');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Register error:', error.message);
    return false;
  }
}

/**
 * Test Register with Duplicate Email
 */
async function testRegisterDuplicate() {
  console.log('\n📋 Test 3: Register with Duplicate Email');
  console.log('─'.repeat(50));
  console.log(`   Email: ${TEST_EMAIL} (already exists)`);

  try {
    const response = await makeRequest('POST', '/auth/register', {
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
      fullName: TEST_FULL_NAME,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 409) {
      console.log('✅ Duplicate email correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 409 for duplicate email');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Register with Invalid Email
 */
async function testRegisterInvalidEmail() {
  console.log('\n📋 Test 4: Register with Invalid Email');
  console.log('─'.repeat(50));
  console.log('   Email: invalid-email (not a valid email)');

  try {
    const response = await makeRequest('POST', '/auth/register', {
      email: 'invalid-email',
      password: TEST_PASSWORD,
      fullName: TEST_FULL_NAME,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 400) {
      console.log('✅ Invalid email correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 400 for invalid email');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Register with Short Password
 */
async function testRegisterShortPassword() {
  console.log('\n📋 Test 5: Register with Short Password');
  console.log('─'.repeat(50));
  console.log('   Password: 12345 (less than 6 characters)');

  try {
    const response = await makeRequest('POST', '/auth/register', {
      email: `test_${Date.now()}@example.com`,
      password: '12345',
      fullName: TEST_FULL_NAME,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 400) {
      console.log('✅ Short password correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 400 for short password');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Login API
 */
async function testLogin() {
  console.log('\n📋 Test 6: Login API');
  console.log('─'.repeat(50));
  console.log(`   Email: ${TEST_EMAIL}`);
  console.log(`   Password: ${TEST_PASSWORD}`);

  try {
    const response = await makeRequest('POST', '/auth/login', {
      email: TEST_EMAIL,
      password: TEST_PASSWORD,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 200 && response.data.success) {
      console.log('✅ Login successful');
      
      // Extract token
      if (response.data.data) {
        authToken = response.data.data.token;
        console.log('   Token:', authToken ? '✓ Received' : '✗ Missing');
        console.log('   User Data:', JSON.stringify(response.data.data.user, null, 2));
      }
      return true;
    } else {
      console.log('❌ Login failed');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Login error:', error.message);
    return false;
  }
}

/**
 * Test Login with Wrong Password
 */
async function testLoginWrongPassword() {
  console.log('\n📋 Test 7: Login with Wrong Password');
  console.log('─'.repeat(50));
  console.log(`   Email: ${TEST_EMAIL}`);
  console.log('   Password: wrongpassword');

  try {
    const response = await makeRequest('POST', '/auth/login', {
      email: TEST_EMAIL,
      password: 'wrongpassword',
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 401) {
      console.log('✅ Wrong password correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 401 for wrong password');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Login with Non-existent Email
 */
async function testLoginNonExistent() {
  console.log('\n📋 Test 8: Login with Non-existent Email');
  console.log('─'.repeat(50));
  console.log('   Email: nonexistent@example.com');

  try {
    const response = await makeRequest('POST', '/auth/login', {
      email: 'nonexistent@example.com',
      password: TEST_PASSWORD,
    });

    console.log(`   Status: ${response.status}`);

    if (response.status === 401) {
      console.log('✅ Non-existent email correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 401 for non-existent email');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Get Profile API (requires authentication)
 */
async function testGetProfile() {
  console.log('\n📋 Test 9: Get Profile API (Authenticated)');
  console.log('─'.repeat(50));

  if (!authToken) {
    console.log('⚠️  Skipping: No auth token available');
    return false;
  }

  try {
    const response = await makeRequest('GET', '/auth/profile', null, authToken);

    console.log(`   Status: ${response.status}`);

    if (response.status === 200 && response.data.success) {
      console.log('✅ Get profile successful');
      console.log('   User Data:', JSON.stringify(response.data.data, null, 2));
      return true;
    } else {
      console.log('❌ Get profile failed');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Get profile error:', error.message);
    return false;
  }
}

/**
 * Test Get Profile without Token
 */
async function testGetProfileUnauthorized() {
  console.log('\n📋 Test 10: Get Profile without Token');
  console.log('─'.repeat(50));

  try {
    const response = await makeRequest('GET', '/auth/profile');

    console.log(`   Status: ${response.status}`);

    if (response.status === 401) {
      console.log('✅ Unauthorized access correctly rejected');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return true;
    } else {
      console.log('❌ Should return 401 for unauthorized access');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Test error:', error.message);
    return false;
  }
}

/**
 * Test Update Profile API
 */
async function testUpdateProfile() {
  console.log('\n📋 Test 11: Update Profile API');
  console.log('─'.repeat(50));

  if (!authToken) {
    console.log('⚠️  Skipping: No auth token available');
    return false;
  }

  const updatedName = 'Updated Test User';
  console.log(`   Updating fullName to: ${updatedName}`);

  try {
    const response = await makeRequest(
      'PUT',
      '/auth/profile',
      {
        fullName: updatedName,
      },
      authToken
    );

    console.log(`   Status: ${response.status}`);

    if (response.status === 200 && response.data.success) {
      console.log('✅ Update profile successful');
      console.log('   Updated User Data:', JSON.stringify(response.data.data, null, 2));
      
      // Verify update
      if (response.data.data.full_name === updatedName) {
        console.log('   ✓ Full name updated correctly');
      } else {
        console.log('   ✗ Full name not updated correctly');
      }
      return true;
    } else {
      console.log('❌ Update profile failed');
      console.log('   Response:', JSON.stringify(response.data, null, 2));
      return false;
    }
  } catch (error) {
    console.log('❌ Update profile error:', error.message);
    return false;
  }
}

/**
 * Main test runner
 */
async function runTests() {
  console.log('🚀 Starting Auth API Tests');
  console.log('═'.repeat(50));
  console.log(`Base URL: ${BASE_URL}`);
  console.log(`Test Email: ${TEST_EMAIL}`);

  const results = [];

  // Run tests
  results.push(await testHealthCheck());
  results.push(await testRegister());
  results.push(await testRegisterDuplicate());
  results.push(await testRegisterInvalidEmail());
  results.push(await testRegisterShortPassword());
  results.push(await testLogin());
  results.push(await testLoginWrongPassword());
  results.push(await testLoginNonExistent());
  results.push(await testGetProfileUnauthorized());
  results.push(await testGetProfile());
  results.push(await testUpdateProfile());

  // Summary
  console.log('\n' + '═'.repeat(50));
  console.log('📊 Test Summary');
  console.log('═'.repeat(50));
  const passed = results.filter((r) => r === true).length;
  const total = results.length;
  console.log(`Passed: ${passed}/${total}`);
  console.log(`Failed: ${total - passed}/${total}`);

  if (passed === total) {
    console.log('\n✅ All tests passed!');
    process.exit(0);
  } else {
    console.log('\n❌ Some tests failed. Please review the output above.');
    process.exit(1);
  }
}

// Run tests
runTests().catch((error) => {
  console.error('Fatal error:', error);
  process.exit(1);
});
