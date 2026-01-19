const ShippingMethod = require('../models/ShippingMethod');
const Shipment = require('../models/Shipment');
const Order = require('../models/Order');
const { ShippingProviderFactory } = require('./shippingProviderService');

/**
 * Shipping Service
 * 
 * Service để quản lý shipping methods và shipments
 */
class ShippingService {
  /**
   * Get available shipping methods
   * 
   * @param {String} province - Province/City name
   * @returns {Promise<Array>} - List of available shipping methods
   */
  async getAvailableShippingMethods(province = null) {
    try {
      const query = { isActive: true };
      
      // Filter by province if provided
      if (province) {
        query.$or = [
          { supportedProvinces: { $size: 0 } }, // All provinces
          { supportedProvinces: province },
        ];
      }
      
      const methods = await ShippingMethod.find(query).sort({ baseFee: 1 });
      return methods.map((m) => m.toJSON());
    } catch (error) {
      throw new Error(`Get available shipping methods error: ${error.message}`);
    }
  }

  /**
   * Calculate shipping fee
   * 
   * @param {String} shippingMethodId - Shipping method ID
   * @param {Object} fromAddress - From address
   * @param {Object} toAddress - To address
   * @param {Number} weight - Weight in kg
   * @param {Object} dimensions - Dimensions (optional)
   * @returns {Promise<Object>} - Shipping fee và estimated delivery
   */
  async calculateShippingFee(
    shippingMethodId,
    fromAddress,
    toAddress,
    weight,
    dimensions = {}
  ) {
    try {
      const shippingMethod = await ShippingMethod.findById(shippingMethodId);
      if (!shippingMethod) {
        throw new Error('Shipping method not found');
      }

      if (!shippingMethod.isActive) {
        throw new Error('Shipping method is not active');
      }

      // Check if province is supported
      if (
        shippingMethod.supportedProvinces.length > 0 &&
        !shippingMethod.supportedProvinces.includes(toAddress.city)
      ) {
        throw new Error('Shipping method not available in this province');
      }

      // Use shipping method's calculateFee if it's custom
      if (shippingMethod.provider === 'custom') {
        const distance = this._calculateDistance(fromAddress, toAddress);
        const fee = shippingMethod.calculateFee({
          distance,
          weight,
          province: toAddress.city,
        });
        
        const estimatedDelivery = shippingMethod.getEstimatedDeliveryDate();
        
        return {
          fee,
          estimatedDays: shippingMethod.estimatedDays,
          estimatedDeliveryDate: estimatedDelivery,
        };
      }

      // Use provider service for GHN, GHTK, etc.
      const provider = ShippingProviderFactory.createProvider(
        shippingMethod.provider,
        shippingMethod.settings || {}
      );

      const result = await provider.calculateShippingFee(
        fromAddress,
        toAddress,
        weight,
        dimensions
      );

      return {
        fee: result.fee,
        estimatedDays: result.estimatedDays,
        estimatedDeliveryDate: result.estimatedDeliveryDate,
      };
    } catch (error) {
      throw new Error(`Calculate shipping fee error: ${error.message}`);
    }
  }

  /**
   * Create shipment
   * 
   * @param {String} orderId - Order ID
   * @param {String} shippingMethodId - Shipping method ID
   * @param {Object} fromAddress - From address
   * @param {Object} toAddress - To address
   * @param {Number} weight - Weight in kg
   * @param {Object} dimensions - Dimensions (optional)
   * @returns {Promise<Object>} - Shipment object
   */
  async createShipment(
    orderId,
    shippingMethodId,
    fromAddress,
    toAddress,
    weight,
    dimensions = {}
  ) {
    try {
      const order = await Order.findById(orderId);
      if (!order) {
        throw new Error('Order not found');
      }

      const shippingMethod = await ShippingMethod.findById(shippingMethodId);
      if (!shippingMethod) {
        throw new Error('Shipping method not found');
      }

      // Calculate shipping fee
      const feeInfo = await this.calculateShippingFee(
        shippingMethodId,
        fromAddress,
        toAddress,
        weight,
        dimensions
      );

      // Create shipment using provider
      let providerResult;
      if (shippingMethod.provider === 'custom') {
        // Use custom service
        const provider = ShippingProviderFactory.createProvider(
          'custom',
          shippingMethod.settings || {}
        );
        providerResult = await provider.createShipment(
          order,
          fromAddress,
          toAddress,
          weight,
          dimensions
        );
      } else {
        // Use external provider (GHN, GHTK)
        const provider = ShippingProviderFactory.createProvider(
          shippingMethod.provider,
          shippingMethod.settings || {}
        );
        providerResult = await provider.createShipment(
          order,
          fromAddress,
          toAddress,
          weight,
          dimensions
        );
      }

      // Create shipment record
      const shipment = new Shipment({
        orderId: order._id,
        shippingMethodId: shippingMethod._id,
        provider: shippingMethod.provider,
        trackingNumber: providerResult.trackingNumber,
        status: 'created',
        fee: providerResult.fee || feeInfo.fee,
        estimatedDeliveryDate: providerResult.estimatedDeliveryDate?.max || feeInfo.estimatedDeliveryDate?.max,
        fromAddress: {
          fullName: fromAddress.fullName,
          phone: fromAddress.phone,
          addressLine1: fromAddress.addressLine1,
          addressLine2: fromAddress.addressLine2,
          city: fromAddress.city,
          district: fromAddress.district,
          ward: fromAddress.ward,
          postalCode: fromAddress.postalCode,
        },
        toAddress: {
          fullName: toAddress.fullName,
          phone: toAddress.phone,
          addressLine1: toAddress.addressLine1,
          addressLine2: toAddress.addressLine2,
          city: toAddress.city,
          district: toAddress.district,
          ward: toAddress.ward,
          postalCode: toAddress.postalCode,
        },
        weight,
        dimensions: dimensions.length ? dimensions : undefined,
        providerData: providerResult.providerData || {},
      });

      // Add initial tracking event
      shipment.addTrackingEvent({
        status: 'created',
        location: fromAddress.city,
        description: 'Đơn hàng đã được tạo',
      });

      await shipment.save();

      // Update order shipping fee
      order.shippingFee = shipment.fee;
      await order.save();

      return shipment.toJSON();
    } catch (error) {
      throw new Error(`Create shipment error: ${error.message}`);
    }
  }

  /**
   * Track shipment
   * 
   * @param {String} trackingNumber - Tracking number
   * @returns {Promise<Object>} - Tracking info
   */
  async trackShipment(trackingNumber) {
    try {
      const shipment = await Shipment.findOne({ trackingNumber });
      if (!shipment) {
        throw new Error('Shipment not found');
      }

      // Get latest tracking from provider
      const shippingMethod = await ShippingMethod.findById(shipment.shippingMethodId);
      const provider = ShippingProviderFactory.createProvider(
        shippingMethod.provider,
        shippingMethod.settings || {}
      );

      const trackingInfo = await provider.trackShipment(trackingNumber);

      // Update shipment if status changed
      if (trackingInfo.status && trackingInfo.status !== shipment.status) {
        shipment.status = trackingInfo.status;
        if (trackingInfo.history && trackingInfo.history.length > 0) {
          // Add new events
          trackingInfo.history.forEach((event) => {
            const exists = shipment.trackingHistory.some(
              (e) => e.status === event.status && e.timestamp.getTime() === new Date(event.timestamp).getTime()
            );
            if (!exists) {
              shipment.addTrackingEvent(event);
            }
          });
        }
        await shipment.save();
      }

      return {
        ...shipment.toJSON(),
        currentLocation: trackingInfo.currentLocation || shipment.getCurrentLocation(),
      };
    } catch (error) {
      throw new Error(`Track shipment error: ${error.message}`);
    }
  }

  /**
   * Get shipment by order ID
   * 
   * @param {String} orderId - Order ID
   * @returns {Promise<Object>} - Shipment object
   */
  async getShipmentByOrderId(orderId) {
    try {
      const shipment = await Shipment.findOne({ orderId }).populate('shippingMethodId');
      if (!shipment) {
        return null;
      }
      return shipment.toJSON();
    } catch (error) {
      throw new Error(`Get shipment by order ID error: ${error.message}`);
    }
  }

  /**
   * Calculate distance between two addresses (simplified)
   */
  _calculateDistance(fromAddress, toAddress) {
    // Simplified - same city = 10km, different city = 100km+
    if (fromAddress.city === toAddress.city) {
      return 10 + Math.random() * 20;
    }
    return 100 + Math.random() * 200;
  }
}

module.exports = new ShippingService();
