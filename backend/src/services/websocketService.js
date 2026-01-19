const { Server } = require('socket.io');

/**
 * WebSocket Service
 * 
 * Quản lý WebSocket connections và broadcast stock updates real-time
 */
class WebSocketService {
  constructor() {
    this.io = null;
    this.connectedClients = new Map(); // Map<socketId, {userId, variantIds}>
  }

  /**
   * Initialize WebSocket server
   * 
   * @param {Object} httpServer - HTTP server instance
   */
  initialize(httpServer) {
    this.io = new Server(httpServer, {
      cors: {
        origin: process.env.CLIENT_URL || '*',
        methods: ['GET', 'POST'],
        credentials: true,
      },
      transports: ['websocket', 'polling'],
    });

    this.io.on('connection', (socket) => {
      console.log(`Client connected: ${socket.id}`);

      // Handle subscription to variant stock updates
      socket.on('subscribe:variant', (variantId) => {
        if (!this.connectedClients.has(socket.id)) {
          this.connectedClients.set(socket.id, {
            userId: null,
            variantIds: new Set(),
          });
        }
        const client = this.connectedClients.get(socket.id);
        client.variantIds.add(variantId);
        socket.join(`variant:${variantId}`);
        console.log(`Client ${socket.id} subscribed to variant ${variantId}`);
      });

      // Handle unsubscription from variant stock updates
      socket.on('unsubscribe:variant', (variantId) => {
        const client = this.connectedClients.get(socket.id);
        if (client) {
          client.variantIds.delete(variantId);
          socket.leave(`variant:${variantId}`);
          console.log(`Client ${socket.id} unsubscribed from variant ${variantId}`);
        }
      });

      // Handle authentication
      socket.on('authenticate', (token) => {
        // TODO: Verify JWT token và lưu userId
        // For now, just acknowledge
        const client = this.connectedClients.get(socket.id);
        if (client) {
          // client.userId = userId;
        }
        socket.emit('authenticated', { success: true });
      });

      // Handle disconnection
      socket.on('disconnect', () => {
        console.log(`Client disconnected: ${socket.id}`);
        this.connectedClients.delete(socket.id);
      });
    });

    console.log('WebSocket service initialized');
  }

  /**
   * Emit stock update event
   * 
   * @param {String} variantId - ID của variant
   * @param {Object} stockData - Stock data {stock, reservedStock, availableStock}
   */
  emitStockUpdate(variantId, stockData) {
    if (!this.io) {
      console.warn('WebSocket server not initialized');
      return;
    }

    this.io.to(`variant:${variantId}`).emit('stock:updated', {
      variantId,
      ...stockData,
      timestamp: new Date().toISOString(),
    });

    console.log(`Stock update emitted for variant ${variantId}`);
  }

  /**
   * Emit low stock warning
   * 
   * @param {String} variantId - ID của variant
   * @param {Object} stockData - Stock data
   */
  emitLowStock(variantId, stockData) {
    if (!this.io) {
      console.warn('WebSocket server not initialized');
      return;
    }

    this.io.to(`variant:${variantId}`).emit('stock:low', {
      variantId,
      ...stockData,
      timestamp: new Date().toISOString(),
    });

    console.log(`Low stock warning emitted for variant ${variantId}`);
  }

  /**
   * Emit out of stock event
   * 
   * @param {String} variantId - ID của variant
   * @param {Object} stockData - Stock data
   */
  emitOutOfStock(variantId, stockData) {
    if (!this.io) {
      console.warn('WebSocket server not initialized');
      return;
    }

    this.io.to(`variant:${variantId}`).emit('stock:out', {
      variantId,
      ...stockData,
      timestamp: new Date().toISOString(),
    });

    console.log(`Out of stock event emitted for variant ${variantId}`);
  }

  /**
   * Broadcast to all connected clients
   * 
   * @param {String} event - Event name
   * @param {Object} data - Event data
   */
  broadcast(event, data) {
    if (!this.io) {
      console.warn('WebSocket server not initialized');
      return;
    }

    this.io.emit(event, {
      ...data,
      timestamp: new Date().toISOString(),
    });
  }

  /**
   * Get connected clients count
   */
  getConnectedClientsCount() {
    return this.connectedClients.size;
  }
}

module.exports = new WebSocketService();
