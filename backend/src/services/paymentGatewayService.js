/**
 * Payment Gateway Service
 * 
 * Abstract service cho payment gateways với implementations cho:
 * - Momo
 * - VNPay
 * - ZaloPay
 * - Stripe
 * - COD (Cash on Delivery)
 */

/**
 * Abstract Payment Gateway Class
 */
class PaymentGateway {
  constructor(config = {}) {
    this.config = config;
  }

  /**
   * Create payment request
   * 
   * @param {Object} order - Order object
   * @param {Number} amount - Amount to pay
   * @returns {Promise<Object>} - Payment response với payment URL hoặc transaction ID
   */
  async createPayment(order, amount) {
    throw new Error('createPayment method must be implemented');
  }

  /**
   * Verify payment
   * 
   * @param {String} paymentId - Payment ID hoặc transaction ID
   * @returns {Promise<Object>} - Payment verification result
   */
  async verifyPayment(paymentId) {
    throw new Error('verifyPayment method must be implemented');
  }

  /**
   * Refund payment
   * 
   * @param {String} paymentId - Payment ID hoặc transaction ID
   * @param {Number} amount - Amount to refund (optional, nếu null thì refund toàn bộ)
   * @returns {Promise<Object>} - Refund result
   */
  async refundPayment(paymentId, amount = null) {
    throw new Error('refundPayment method must be implemented');
  }
}

/**
 * Momo Payment Gateway
 */
class MomoGateway extends PaymentGateway {
  constructor(config) {
    super(config);
    this.apiUrl = config.apiUrl || 'https://test-payment.momo.vn/v2/gateway/api/create';
    this.partnerCode = config.partnerCode;
    this.accessKey = config.accessKey;
    this.secretKey = config.secretKey;
  }

  async createPayment(order, amount) {
    // TODO: Implement Momo API integration
    // For now, return mock response
    const transactionId = `MOMO_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    return {
      success: true,
      transactionId,
      paymentUrl: `https://payment.momo.vn/pay/${transactionId}`,
      qrCode: `https://payment.momo.vn/qr/${transactionId}`,
      gateway: 'momo',
    };
  }

  async verifyPayment(paymentId) {
    // TODO: Implement Momo verification
    return {
      success: true,
      status: 'paid',
      transactionId: paymentId,
    };
  }

  async refundPayment(paymentId, amount = null) {
    // TODO: Implement Momo refund
    return {
      success: true,
      refundId: `REFUND_${Date.now()}`,
      amount: amount,
    };
  }
}

/**
 * VNPay Payment Gateway
 */
class VNPayGateway extends PaymentGateway {
  constructor(config) {
    super(config);
    this.apiUrl = config.apiUrl || 'https://sandbox.vnpayment.vn/paymentv2/vpcpay.html';
    this.tmnCode = config.tmnCode;
    this.secretKey = config.secretKey;
  }

  async createPayment(order, amount) {
    // TODO: Implement VNPay API integration
    const transactionId = `VNP_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    return {
      success: true,
      transactionId,
      paymentUrl: `${this.apiUrl}?vnp_TxnRef=${transactionId}&vnp_Amount=${amount}&vnp_OrderInfo=${order.orderNumber}`,
      gateway: 'vnpay',
    };
  }

  async verifyPayment(paymentId) {
    // TODO: Implement VNPay verification
    return {
      success: true,
      status: 'paid',
      transactionId: paymentId,
    };
  }

  async refundPayment(paymentId, amount = null) {
    // TODO: Implement VNPay refund
    return {
      success: true,
      refundId: `REFUND_${Date.now()}`,
      amount: amount,
    };
  }
}

/**
 * ZaloPay Payment Gateway
 */
class ZaloPayGateway extends PaymentGateway {
  constructor(config) {
    super(config);
    this.apiUrl = config.apiUrl || 'https://sandbox.zalopay.com.vn/v001/tpe/createorder';
    this.appId = config.appId;
    this.key1 = config.key1;
    this.key2 = config.key2;
  }

  async createPayment(order, amount) {
    // TODO: Implement ZaloPay API integration
    const transactionId = `ZLP_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    return {
      success: true,
      transactionId,
      paymentUrl: `zalopay://payment?order=${transactionId}`,
      qrCode: `https://payment.zalopay.vn/qr/${transactionId}`,
      gateway: 'zalopay',
    };
  }

  async verifyPayment(paymentId) {
    // TODO: Implement ZaloPay verification
    return {
      success: true,
      status: 'paid',
      transactionId: paymentId,
    };
  }

  async refundPayment(paymentId, amount = null) {
    // TODO: Implement ZaloPay refund
    return {
      success: true,
      refundId: `REFUND_${Date.now()}`,
      amount: amount,
    };
  }
}

/**
 * Stripe Payment Gateway
 */
class StripeGateway extends PaymentGateway {
  constructor(config) {
    super(config);
    this.apiKey = config.apiKey;
    this.secretKey = config.secretKey;
    // Stripe SDK sẽ được require khi cần
  }

  async createPayment(order, amount) {
    // TODO: Implement Stripe API integration
    // const stripe = require('stripe')(this.secretKey);
    // const paymentIntent = await stripe.paymentIntents.create({...});
    
    const transactionId = `STRIPE_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    return {
      success: true,
      transactionId,
      clientSecret: `pi_${transactionId}_secret`,
      gateway: 'stripe',
    };
  }

  async verifyPayment(paymentId) {
    // TODO: Implement Stripe verification
    return {
      success: true,
      status: 'paid',
      transactionId: paymentId,
    };
  }

  async refundPayment(paymentId, amount = null) {
    // TODO: Implement Stripe refund
    return {
      success: true,
      refundId: `REFUND_${Date.now()}`,
      amount: amount,
    };
  }
}

/**
 * COD (Cash on Delivery) Payment
 */
class CODPayment extends PaymentGateway {
  async createPayment(order, amount) {
    // COD không cần tạo payment request
    return {
      success: true,
      transactionId: `COD_${order.orderNumber}`,
      gateway: 'cod',
      requiresPayment: false,
    };
  }

  async verifyPayment(paymentId) {
    // COD luôn được coi là "paid" khi order được delivered
    return {
      success: true,
      status: 'paid',
      transactionId: paymentId,
    };
  }

  async refundPayment(paymentId, amount = null) {
    // COD không thể refund
    throw new Error('COD payments cannot be refunded');
  }
}

/**
 * Payment Gateway Factory
 */
class PaymentGatewayFactory {
  static createGateway(gatewayType, config = {}) {
    switch (gatewayType.toLowerCase()) {
      case 'momo':
        return new MomoGateway(config);
      case 'vnpay':
        return new VNPayGateway(config);
      case 'zalopay':
        return new ZaloPayGateway(config);
      case 'stripe':
        return new StripeGateway(config);
      case 'cod':
        return new CODPayment(config);
      default:
        throw new Error(`Unsupported payment gateway: ${gatewayType}`);
    }
  }
}

module.exports = {
  PaymentGateway,
  MomoGateway,
  VNPayGateway,
  ZaloPayGateway,
  StripeGateway,
  CODPayment,
  PaymentGatewayFactory,
};
