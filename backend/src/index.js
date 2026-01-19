const http = require('http');
const app = require('./server');
const connectDB = require('./config/database');
const websocketService = require('./services/websocketService');

const PORT = process.env.PORT || 3000;

// Connect to database
connectDB();

// Create HTTP server
const httpServer = http.createServer(app);

// Initialize WebSocket service
websocketService.initialize(httpServer);

// Start server
httpServer.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`WebSocket server initialized`);
});
