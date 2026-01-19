/**
 * Shipping Provider Service
 * 
 * Abstract service cho shipping providers với implementations cho:
 * - GHN (Giao Hàng Nhanh)
 * - GHTK (Giao Hàng Tiết Kiệm)
 * - Custom Shipping (tính phí theo khoảng cách/trọng lượng)
 */

/**
 * Abstract Shipping Provider Class
 */
class ShippingProvider {
  constructor(config = {}) {
    this.config = config;
  }

  /**
   * Calculate shipping fee
   * 
   * @param {Object} fromAddress - Địa chỉ gửi
   * @param {Object} toAddress - Địa chỉ nhận
   * @param {Number} weight - Trọng lượng (kg)
   * @param {Object} dimensions - Kích thước (length, width, height) - optional
   * @returns {Promise<Object>} - Shipping fee và estimated delivery date
   */
  async calculateShippingFee(fromAddress, toAddress, weight, dimensions = {}) {
    throw new Error('calculateShippingFee method must be implemented');
  }

  /**
   * Create shipment
   * 
   * @param {Object} order - Order object
   * @param {Object} fromAddress - Địa chỉ gửi
   * @param {Object} toAddress - Địa chỉ nhận
   * @param {Number} weight - Trọng lượng
   * @param {Object} dimensions - Kích thước
   * @returns {Promise<Object>} - Shipment info với tracking number
   */
  async createShipment(order, fromAddress, toAddress, weight, dimensions = {}) {
    throw new Error('createShipment method must be implemented');
  }

  /**
   * Track shipment
   * 
   * @param {String} trackingNumber - Tracking number
   * @returns {Promise<Object>} - Tracking info với history
   */
  async trackShipment(trackingNumber) {
    throw new Error('trackShipment method must be implemented');
  }

  /**
   * Cancel shipment
   * 
   * @param {String} trackingNumber - Tracking number
   * @returns {Promise<Object>} - Cancellation result
   */
  async cancelShipment(trackingNumber) {
    throw new Error('cancelShipment method must be implemented');
  }
}

/**
 * GHN (Giao Hàng Nhanh) Service
 */
class GHNService extends ShippingProvider {
  constructor(config) {
    super(config);
    this.apiUrl = config.apiUrl || 'https://dev-online-gateway.ghn.vn/shiip/public-api/v2';
    this.token = config.token;
    this.shopId = config.shopId;
  }

  async calculateShippingFee(fromAddress, toAddress, weight, dimensions = {}) {
    // TODO: Implement GHN API integration
    // For now, return mock response
    const baseFee = 30000; // 30k base fee
    const feePerKg = 5000; // 5k per kg
    const fee = baseFee + (weight * feePerKg);
    
    return {
      fee: Math.round(fee),
      estimatedDays: {
        min: 1,
        max: 3,
      },
      estimatedDeliveryDate: this._calculateEstimatedDate(1, 3),
    };
  }

  async createShipment(order, fromAddress, toAddress, weight, dimensions = {}) {
    // TODO: Implement GHN API integration
    const trackingNumber = `GHN${Date.now()}${Math.random().toString(36).substr(2, 6).toUpperCase()}`;
    
    return {
      trackingNumber,
      fee: await this.calculateShippingFee(fromAddress, toAddress, weight, dimensions).then(r => r.fee),
      estimatedDeliveryDate: this._calculateEstimatedDate(1, 3),
      providerData: {
        ghn_order_id: `GHN_${Date.now()}`,
      },
    };
  }

  async trackShipment(trackingNumber) {
    // TODO: Implement GHN tracking API
    return {
      status: 'in_transit',
      currentLocation: 'Trung tâm phân phối Hà Nội',
      history: [
        {
          status: 'created',
          location: 'Kho hàng',
          description: 'Đơn hàng đã được tạo',
          timestamp: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000),
        },
        {
          status: 'picked_up',
          location: 'Kho hàng',
          description: 'Đã lấy hàng',
          timestamp: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000),
        },
        {
          status: 'in_transit',
          location: 'Trung tâm phân phối Hà Nội',
          description: 'Đang vận chuyển',
          timestamp: new Date(),
        },
      ],
    };
  }

  async cancelShipment(trackingNumber) {
    // TODO: Implement GHN cancellation API
    return {
      success: true,
      message: 'Shipment cancelled successfully',
    };
  }

  _calculateEstimatedDate(minDays, maxDays) {
    const minDate = new Date();
    minDate.setDate(minDate.getDate() + minDays);
    
    const maxDate = new Date();
    maxDate.setDate(maxDate.getDate() + maxDays);
    
    return {
      min: minDate,
      max: maxDate,
    };
  }
}

/**
 * GHTK (Giao Hàng Tiết Kiệm) Service
 */
class GHTKService extends ShippingProvider {
  constructor(config) {
    super(config);
    this.apiUrl = config.apiUrl || 'https://services.giaohangtietkiem.vn/services';
    this.token = config.token;
  }

  async calculateShippingFee(fromAddress, toAddress, weight, dimensions = {}) {
    // TODO: Implement GHTK API integration
    const baseFee = 25000; // 25k base fee
    const feePerKg = 4000; // 4k per kg
    const fee = baseFee + (weight * feePerKg);
    
    return {
      fee: Math.round(fee),
      estimatedDays: {
        min: 2,
        max: 5,
      },
      estimatedDeliveryDate: this._calculateEstimatedDate(2, 5),
    };
  }

  async createShipment(order, fromAddress, toAddress, weight, dimensions = {}) {
    // TODO: Implement GHTK API integration
    const trackingNumber = `GHTK${Date.now()}${Math.random().toString(36).substr(2, 6).toUpperCase()}`;
    
    return {
      trackingNumber,
      fee: await this.calculateShippingFee(fromAddress, toAddress, weight, dimensions).then(r => r.fee),
      estimatedDeliveryDate: this._calculateEstimatedDate(2, 5),
      providerData: {
        ghtk_order_id: `GHTK_${Date.now()}`,
      },
    };
  }

  async trackShipment(trackingNumber) {
    // TODO: Implement GHTK tracking API
    return {
      status: 'in_transit',
      currentLocation: 'Trung tâm phân phối TP.HCM',
      history: [
        {
          status: 'created',
          location: 'Kho hàng',
          description: 'Đơn hàng đã được tạo',
          timestamp: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000),
        },
        {
          status: 'picked_up',
          location: 'Kho hàng',
          description: 'Đã lấy hàng',
          timestamp: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000),
        },
        {
          status: 'in_transit',
          location: 'Trung tâm phân phối TP.HCM',
          description: 'Đang vận chuyển',
          timestamp: new Date(),
        },
      ],
    };
  }

  async cancelShipment(trackingNumber) {
    // TODO: Implement GHTK cancellation API
    return {
      success: true,
      message: 'Shipment cancelled successfully',
    };
  }

  _calculateEstimatedDate(minDays, maxDays) {
    const minDate = new Date();
    minDate.setDate(minDate.getDate() + minDays);
    
    const maxDate = new Date();
    maxDate.setDate(maxDate.getDate() + maxDays);
    
    return {
      min: minDate,
      max: maxDate,
    };
  }
}

/**
 * Custom Shipping Service
 * Tính phí theo khoảng cách và trọng lượng
 */
class CustomShippingService extends ShippingProvider {
  constructor(config) {
    super(config);
    this.baseFee = config.baseFee || 20000;
    this.feePerKm = config.feePerKm || 2000;
    this.feePerKg = config.feePerKg || 3000;
  }

  async calculateShippingFee(fromAddress, toAddress, weight, dimensions = {}) {
    // Calculate distance (simplified - in real app, use Google Maps API or similar)
    const distance = this._calculateDistance(fromAddress, toAddress);
    
    const fee = this.baseFee + (distance * this.feePerKm) + (weight * this.feePerKg);
    
    // Estimate delivery days based on distance
    let minDays = 1;
    let maxDays = 3;
    if (distance > 100) {
      minDays = 2;
      maxDays = 5;
    } else if (distance > 50) {
      minDays = 2;
      maxDays = 4;
    }
    
    return {
      fee: Math.round(fee),
      estimatedDays: {
        min: minDays,
        max: maxDays,
      },
      estimatedDeliveryDate: this._calculateEstimatedDate(minDays, maxDays),
      distance: Math.round(distance),
    };
  }

  async createShipment(order, fromAddress, toAddress, weight, dimensions = {}) {
    const trackingNumber = `CUSTOM${Date.now()}${Math.random().toString(36).substr(2, 6).toUpperCase()}`;
    const feeInfo = await this.calculateShippingFee(fromAddress, toAddress, weight, dimensions);
    
    return {
      trackingNumber,
      fee: feeInfo.fee,
      estimatedDeliveryDate: feeInfo.estimatedDeliveryDate,
      providerData: {
        distance: feeInfo.distance,
      },
    };
  }

  async trackShipment(trackingNumber) {
    // Custom tracking - simplified
    return {
      status: 'in_transit',
      currentLocation: 'Đang vận chuyển',
      history: [
        {
          status: 'created',
          location: 'Kho hàng',
          description: 'Đơn hàng đã được tạo',
          timestamp: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000),
        },
        {
          status: 'in_transit',
          location: 'Đang vận chuyển',
          description: 'Đơn hàng đang được vận chuyển',
          timestamp: new Date(),
        },
      ],
    };
  }

  async cancelShipment(trackingNumber) {
    return {
      success: true,
      message: 'Shipment cancelled successfully',
    };
  }

  /**
   * Calculate distance between two addresses (simplified)
   * In production, use Google Maps Distance Matrix API or similar
   */
  _calculateDistance(fromAddress, toAddress) {
    // Simplified calculation - same city = 10km, different city = 100km+
    if (fromAddress.city === toAddress.city) {
      return 10 + Math.random() * 20; // 10-30km
    }
    return 100 + Math.random() * 200; // 100-300km
  }

  _calculateEstimatedDate(minDays, maxDays) {
    const minDate = new Date();
    minDate.setDate(minDate.getDate() + minDays);
    
    const maxDate = new Date();
    maxDate.setDate(maxDate.getDate() + maxDays);
    
    return {
      min: minDate,
      max: maxDate,
    };
  }
}

/**
 * Shipping Provider Factory
 */
class ShippingProviderFactory {
  static createProvider(providerType, config = {}) {
    switch (providerType.toLowerCase()) {
      case 'ghn':
        return new GHNService(config);
      case 'ghtk':
        return new GHTKService(config);
      case 'custom':
        return new CustomShippingService(config);
      default:
        throw new Error(`Unsupported shipping provider: ${providerType}`);
    }
  }
}

module.exports = {
  ShippingProvider,
  GHNService,
  GHTKService,
  CustomShippingService,
  ShippingProviderFactory,
};
