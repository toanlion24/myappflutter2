---
name: E-Commerce Advanced Modules Plan
overview: "Kế hoạch triển khai 4 module phức tạp: Auth & IAM (phân quyền 3 vai trò), PIM (biến thể sản phẩm + kho hàng real-time), Cart & Checkout (tích hợp cổng thanh toán + logic khuyến mãi), và Logistics (tích hợp API vận chuyển + tính phí ship tự động)."
todos:
  - id: auth-1
    content: "Backend: Cập nhật User model với role và shopId, tạo Shop model"
    status: pending
  - id: auth-2
    content: "Backend: Tạo permission middleware và shop routes/controller"
    status: pending
  - id: auth-3
    content: "Backend: Cập nhật product và order controllers để hỗ trợ shop-based access"
    status: pending
  - id: auth-4
    content: "Frontend: Cập nhật User model và Auth provider, tạo Shop model và provider"
    status: pending
  - id: auth-5
    content: "Frontend: Tạo permission guard và cập nhật routes"
    status: pending
  - id: pim-1
    content: "Backend: Tạo ProductVariant và InventoryTransaction models"
    status: pending
  - id: pim-2
    content: "Backend: Tạo inventory service với reserve/release/deduct stock logic"
    status: pending
  - id: pim-3
    content: "Backend: Cập nhật product controller để hỗ trợ variants, tạo inventory controller"
    status: pending
  - id: pim-4
    content: "Backend: Setup WebSocket service cho real-time stock updates"
    status: pending
  - id: pim-5
    content: "Frontend: Tạo ProductVariant model và cập nhật Product model"
    status: pending
  - id: pim-6
    content: "Frontend: Tạo inventory service và variant selector widget"
    status: pending
  - id: pim-7
    content: "Frontend: Cập nhật cart provider và product detail screen để hỗ trợ variants"
    status: pending
  - id: checkout-1
    content: "Backend: Tạo Promotion và Voucher models"
    status: pending
  - id: checkout-2
    content: "Backend: Tạo payment gateway service với implementations cho Momo, VNPay, ZaloPay, Stripe, COD"
    status: pending
  - id: checkout-3
    content: "Backend: Tạo promotion service với logic chồng chéo promotions/vouchers"
    status: pending
  - id: checkout-4
    content: "Backend: Tạo payment và promotion controllers, cập nhật order controller"
    status: pending
  - id: checkout-5
    content: "Frontend: Tạo Promotion và Payment models"
    status: pending
  - id: checkout-6
    content: "Frontend: Tạo payment và promotion services"
    status: pending
  - id: checkout-7
    content: "Frontend: Tạo checkout provider và cập nhật checkout screen với promotion input và payment method selector"
    status: pending
  - id: logistics-1
    content: "Backend: Tạo shipping provider service với implementations cho GHN, GHTK, Custom"
    status: pending
  - id: logistics-2
    content: "Backend: Tạo Shipping model và shipping controller"
    status: pending
  - id: logistics-3
    content: "Backend: Tạo shipping webhook handlers và cập nhật order controller"
    status: pending
  - id: logistics-4
    content: "Frontend: Tạo Shipping model và shipping service"
    status: pending
  - id: logistics-5
    content: "Frontend: Cập nhật checkout để tính shipping fee và tạo order tracking screen"
    status: pending
  - id: migrations
    content: Tạo database migrations cho tất cả các models mới
    status: pending
  - id: testing
    content: Viết unit tests và integration tests cho các modules
    status: pending
---

# Kế Hoạch Triển Khai 4 Module Phức Tạp

## Tổng Quan

Dự án hiện tại đã có cơ sở hạ tầng cơ bản (Flutter app + Node.js backend). Kế hoạch này mở rộng với 4 module phức tạp:

1. **Auth & IAM**: Phân quyền phức tạp giữa 3 vai trò (Guest/Buyer, Seller, Admin)
2. **PIM**: Biến thể sản phẩm (Màu sắc, Size) + Quản lý kho hàng real-time
3. **Cart & Checkout**: Tích hợp cổng thanh toán + Logic khuyến mãi/voucher chồng chéo
4. **Logistics**: Tích hợp API vận chuyển + Tính phí ship tự động + Theo dõi đơn hàng

---

## Module 1: Auth & IAM - Phân Quyền Phức Tạp

### Mục Tiêu
Triển khai hệ thống phân quyền với 3 vai trò: **Guest/Buyer**, **Seller**, và **Admin**, với các quyền hạn khác nhau cho từng vai trò.

### Backend Changes

#### 1.1 Cập Nhật User Model
**File:** `backend/src/models/User.js`

- Thêm field `role` với enum: `'guest'`, `'buyer'`, `'seller'`, `'admin'`
- Thêm field `shopId` (ObjectId reference) cho Seller để liên kết với shop
- Thêm field `permissions` (array) để lưu permissions tùy chỉnh
- Thêm method `hasPermission(permission)` để kiểm tra quyền
- Thêm method `isSeller()` và `canManageShop(shopId)`

#### 1.2 Tạo Shop Model
**File:** `backend/src/models/Shop.js` (mới)

- Schema: `name`, `slug`, `description`, `logoUrl`, `ownerId` (reference User), `isActive`, `settings`
- Indexes: `ownerId`, `slug`, `isActive`
- Methods: `toJSON()`, `canBeManagedBy(userId)`

#### 1.3 Tạo Permission Middleware
**File:** `backend/src/middleware/permissions.js` (mới)

- `requireRole(roles)` - Yêu cầu role cụ thể
- `requirePermission(permission)` - Yêu cầu permission cụ thể
- `requireShopOwner()` - Yêu cầu là chủ shop
- `requireShopAccess(shopId)` - Yêu cầu quyền truy cập shop

#### 1.4 Cập Nhật Auth Controller
**File:** `backend/src/controllers/authController.js`

- Thêm endpoint `POST /api/auth/register-seller` - Đăng ký tài khoản Seller
- Thêm endpoint `POST /api/auth/create-shop` - Tạo shop (chỉ Seller)
- Cập nhật `register()` để hỗ trợ chọn role
- Thêm endpoint `GET /api/auth/permissions` - Lấy danh sách permissions của user

#### 1.5 Tạo Shop Routes & Controller
**Files:** 
- `backend/src/routes/shopRoutes.js` (mới)
- `backend/src/controllers/shopController.js` (mới)

**Endpoints:**
- `GET /api/shops` - Danh sách shops (public)
- `GET /api/shops/:id` - Chi tiết shop (public)
- `POST /api/shops` - Tạo shop (require Seller role)
- `PUT /api/shops/:id` - Cập nhật shop (require Shop Owner)
- `DELETE /api/shops/:id` - Xóa shop (require Shop Owner hoặc Admin)
- `GET /api/shops/:id/analytics` - Thống kê shop (require Shop Owner)

#### 1.6 Cập Nhật Product Controller
**File:** `backend/src/controllers/productController.js`

- Cập nhật `createProduct()` để gán `shopId` từ Seller
- Cập nhật `updateProduct()` để chỉ cho phép Shop Owner hoặc Admin
- Thêm filter `shopId` trong `getProducts()`
- Thêm endpoint `GET /api/products/shop/:shopId` - Sản phẩm của shop

#### 1.7 Cập Nhật Order Controller
**File:** `backend/src/controllers/orderController.js`

- Cập nhật `getOrders()` để Seller chỉ xem đơn hàng của shop mình
- Cập nhật `updateOrderStatus()` để Seller chỉ cập nhật đơn hàng của shop mình
- Thêm endpoint `GET /api/orders/shop/:shopId` - Đơn hàng của shop

### Frontend Changes

#### 1.8 Cập Nhật User Model
**File:** `lib/models/user.dart`

- Thêm enum `UserRole`: `guest`, `buyer`, `seller`, `admin`
- Thêm field `role` (UserRole)
- Thêm field `shopId` (String?)
- Thêm method `hasRole(role)` và `isSeller()`

#### 1.9 Tạo Shop Model
**File:** `lib/models/shop.dart` (mới)

- Fields: `id`, `name`, `slug`, `description`, `logoUrl`, `ownerId`, `isActive`
- Methods: `fromJson()`, `toJson()`, `copyWith()`

#### 1.10 Cập Nhật Auth Provider
**File:** `lib/features/auth/providers/auth_provider.dart`

- Thêm method `registerAsSeller()` - Đăng ký Seller
- Thêm method `createShop()` - Tạo shop
- Cập nhật `login()` để lưu role và shopId

#### 1.11 Tạo Shop Provider
**File:** `lib/features/shop/providers/shop_provider.dart` (mới)

- Quản lý state của shop (current shop, shop list)
- Methods: `loadShop()`, `createShop()`, `updateShop()`, `loadShopAnalytics()`

#### 1.12 Tạo Permission Guard
**File:** `lib/core/guards/permission_guard.dart` (mới)

- Widget `PermissionGuard` để bảo vệ routes
- Method `requireRole()` và `requirePermission()`

#### 1.13 Cập Nhật Routes
**File:** `lib/routes/app_routes.dart`

- Thêm routes: `/shop/create`, `/shop/:id`, `/shop/:id/analytics`
- Thêm route guards cho Seller routes

---

## Module 2: PIM - Biến Thể Sản Phẩm & Kho Hàng Real-time

### Mục Tiêu
Triển khai hệ thống biến thể sản phẩm (Màu sắc, Size) và quản lý kho hàng real-time để tránh bán quá số lượng.

### Backend Changes

#### 2.1 Tạo Product Variant Model
**File:** `backend/src/models/ProductVariant.js` (mới)

- Schema: `productId`, `sku`, `attributes` (object: `{color: 'red', size: 'M'}`), `price`, `salePrice`, `stock`, `imageUrls`, `isActive`
- Indexes: `productId`, `sku` (unique), `attributes`
- Methods: `toJSON()`, `checkStock(quantity)`, `reserveStock(quantity)`, `releaseStock(quantity)`

#### 2.2 Tạo Inventory Transaction Model
**File:** `backend/src/models/InventoryTransaction.js` (mới)

- Schema: `variantId`, `type` (enum: `'sale'`, `'restock'`, `'adjustment'`, `'reservation'`, `'release'`), `quantity`, `previousStock`, `newStock`, `orderId` (optional), `notes`
- Indexes: `variantId`, `orderId`, `createdAt`
- Methods: `toJSON()`

#### 2.3 Cập Nhật Product Model
**File:** `backend/src/models/Product.js`

- Thêm field `hasVariants` (boolean)
- Thêm field `variantAttributes` (array: `['color', 'size']`)
- Thêm virtual `variants` để populate ProductVariant
- Cập nhật `toJSON()` để include variants

#### 2.4 Tạo Inventory Service
**File:** `backend/src/services/inventoryService.js` (mới)

- `checkStock(variantId, quantity)` - Kiểm tra còn hàng không
- `reserveStock(variantId, quantity, orderId)` - Giữ hàng khi đặt đơn
- `releaseStock(variantId, quantity, orderId)` - Trả hàng khi hủy đơn
- `deductStock(variantId, quantity, orderId)` - Trừ hàng khi thanh toán thành công
- `restock(variantId, quantity, notes)` - Nhập hàng
- `adjustStock(variantId, quantity, reason)` - Điều chỉnh kho

#### 2.5 Cập Nhật Product Controller
**File:** `backend/src/controllers/productController.js`

- Cập nhật `createProduct()` để hỗ trợ tạo variants
- Thêm endpoint `POST /api/products/:id/variants` - Tạo variant
- Thêm endpoint `PUT /api/products/:id/variants/:variantId` - Cập nhật variant
- Thêm endpoint `GET /api/products/:id/variants` - Danh sách variants
- Thêm endpoint `POST /api/products/:id/variants/:variantId/stock` - Cập nhật stock

#### 2.6 Tạo Inventory Controller
**File:** `backend/src/controllers/inventoryController.js` (mới)

- `GET /api/inventory/variants/:variantId` - Chi tiết kho hàng variant
- `GET /api/inventory/variants/:variantId/transactions` - Lịch sử giao dịch kho
- `POST /api/inventory/variants/:variantId/restock` - Nhập hàng
- `POST /api/inventory/variants/:variantId/adjust` - Điều chỉnh kho

#### 2.7 Cập Nhật Order Controller
**File:** `backend/src/controllers/orderController.js`

- Cập nhật `createOrder()` để:
  - Kiểm tra stock của từng variant trước khi tạo đơn
  - Reserve stock khi tạo đơn
  - Deduct stock khi thanh toán thành công
- Cập nhật `cancelOrder()` để release stock
- Cập nhật order schema để lưu `variantId` trong items

#### 2.8 Tạo WebSocket Service (Real-time Updates)
**File:** `backend/src/services/websocketService.js` (mới)

- Sử dụng Socket.io để broadcast stock updates
- Events: `stock:updated`, `stock:low`, `stock:out`
- Kết nối với inventory service để emit events

### Frontend Changes

#### 2.9 Tạo Product Variant Model
**File:** `lib/models/product_variant.dart` (mới)

- Fields: `id`, `productId`, `sku`, `attributes` (Map<String, String>), `price`, `salePrice`, `stock`, `imageUrls`, `isActive`
- Methods: `fromJson()`, `toJson()`, `copyWith()`, `getAttributeValue(String key)`

#### 2.10 Cập Nhật Product Model
**File:** `lib/models/product.dart`

- Thêm field `hasVariants` (bool)
- Thêm field `variantAttributes` (List<String>)
- Thêm field `variants` (List<ProductVariant>?)
- Cập nhật `fromJson()` để parse variants

#### 2.11 Tạo Inventory Service
**File:** `lib/services/inventory_service.dart` (mới)

- `checkStock(variantId, quantity)` - Kiểm tra stock
- `getVariantStock(variantId)` - Lấy stock hiện tại
- `subscribeToStockUpdates(variantId, callback)` - Subscribe real-time updates

#### 2.12 Cập Nhật Product Service
**File:** `lib/services/product_service.dart`

- Thêm method `getProductVariants(productId)`
- Thêm method `createProductVariant(productId, variant)`
- Thêm method `updateProductVariant(variantId, updates)`
- Thêm method `updateVariantStock(variantId, stock)`

#### 2.13 Cập Nhật Cart Provider
**File:** `lib/features/cart/providers/cart_provider.dart`

- Cập nhật `CartItem` để lưu `variantId` và `variantAttributes`
- Cập nhật `addToCart()` để kiểm tra stock của variant
- Thêm method `checkVariantStock(variantId, quantity)` - Kiểm tra stock real-time

#### 2.14 Tạo Variant Selector Widget
**File:** `lib/widgets/products/variant_selector.dart` (mới)

- Widget để chọn màu sắc và size
- Hiển thị stock của từng variant
- Disable variants hết hàng
- Real-time stock updates

#### 2.15 Cập Nhật Product Detail Screen
**File:** `lib/features/products/screens/product_detail_screen.dart`

- Thêm variant selector nếu `product.hasVariants`
- Hiển thị giá và stock theo variant đã chọn
- Cập nhật "Thêm vào giỏ" để gửi variantId

---

## Module 3: Cart & Checkout - Thanh Toán & Khuyến Mãi

### Mục Tiêu
Tích hợp cổng thanh toán (Momo, VNPay, ZaloPay, Stripe, COD) và triển khai logic khuyến mãi/voucher chồng chéo.

### Backend Changes

#### 3.1 Tạo Promotion Model
**File:** `backend/src/models/Promotion.js` (mới)

- Schema: `code`, `name`, `type` (enum: `'percentage'`, `'fixed'`, `'free_shipping'`), `value`, `minPurchase`, `maxDiscount`, `applicableProducts` (array), `applicableCategories` (array), `startDate`, `endDate`, `usageLimit`, `usedCount`, `isActive`
- Indexes: `code` (unique), `isActive`, `startDate`, `endDate`
- Methods: `isValid()`, `calculateDiscount(cartTotal, items)`, `canApply(cartTotal, items)`, `toJSON()`

#### 3.2 Tạo Voucher Model
**File:** `backend/src/models/Voucher.js` (mới)

- Schema: Tương tự Promotion nhưng có thêm `userId` (cho voucher cá nhân), `isSingleUse`
- Methods: `isValid()`, `canBeUsedBy(userId)`, `calculateDiscount()`

#### 3.3 Tạo Payment Gateway Service
**File:** `backend/src/services/paymentGatewayService.js` (mới)

- Abstract class cho payment gateways
- Methods: `createPayment(order, amount)`, `verifyPayment(paymentId)`, `refundPayment(paymentId, amount)`
- Implementations:
  - `MomoGateway` - Tích hợp Momo API
  - `VNPayGateway` - Tích hợp VNPay API
  - `ZaloPayGateway` - Tích hợp ZaloPay API
  - `StripeGateway` - Tích hợp Stripe API
  - `CODPayment` - COD (không cần gateway)

#### 3.4 Tạo Promotion Service
**File:** `backend/src/services/promotionService.js` (mới)

- `findApplicablePromotions(cartItems, cartTotal)` - Tìm promotions áp dụng được
- `calculateBestDiscount(cartItems, cartTotal, promotions, vouchers)` - Tính toán discount tối ưu
- `applyPromotions(cartItems, cartTotal, promotionCodes)` - Áp dụng promotions
- `validatePromotionStacking(promotions)` - Kiểm tra có thể chồng chéo không
- Logic chồng chéo:
  - Percentage discounts: Lấy % cao nhất
  - Fixed discounts: Cộng dồn (có giới hạn)
  - Free shipping: Áp dụng riêng
  - Voucher: Áp dụng sau promotions

#### 3.5 Tạo Payment Controller
**File:** `backend/src/controllers/paymentController.js` (mới)

- `POST /api/payments/create` - Tạo payment request
- `POST /api/payments/verify` - Verify payment (webhook)
- `POST /api/payments/refund` - Hoàn tiền
- `GET /api/payments/:paymentId` - Chi tiết payment

#### 3.6 Tạo Promotion Controller
**File:** `backend/src/controllers/promotionController.js` (mới)

- `GET /api/promotions` - Danh sách promotions (public)
- `GET /api/promotions/:code` - Chi tiết promotion
- `POST /api/promotions/validate` - Validate promotion code
- `POST /api/promotions` - Tạo promotion (Admin)
- `PUT /api/promotions/:id` - Cập nhật promotion (Admin)

#### 3.7 Cập Nhật Order Controller
**File:** `backend/src/controllers/orderController.js`

- Cập nhật `createOrder()` để:
  - Tính toán promotions và vouchers
  - Tạo payment request
  - Lưu `promotionsApplied`, `vouchersApplied`, `discountAmount`
- Thêm endpoint `POST /api/orders/:id/pay` - Thanh toán đơn hàng
- Thêm endpoint `POST /api/orders/:id/cancel` - Hủy đơn (refund nếu đã thanh toán)

#### 3.8 Tạo Payment Model
**File:** `backend/src/models/Payment.js` (mới)

- Schema: `orderId`, `gateway` (enum), `amount`, `status` (enum: `'pending'`, `'processing'`, `'paid'`, `'failed'`, `'refunded'`), `transactionId`, `gatewayResponse`, `paidAt`, `refundedAt`
- Indexes: `orderId`, `transactionId`, `status`
- Methods: `toJSON()`

### Frontend Changes

#### 3.9 Tạo Promotion Model
**File:** `lib/models/promotion.dart` (mới)

- Fields: `id`, `code`, `name`, `type`, `value`, `minPurchase`, `maxDiscount`, `startDate`, `endDate`, `isActive`
- Methods: `fromJson()`, `toJson()`, `isValid()`, `calculateDiscount()`

#### 3.10 Tạo Payment Model
**File:** `lib/models/payment.dart` (mới)

- Fields: `id`, `orderId`, `gateway`, `amount`, `status`, `transactionId`, `paidAt`
- Methods: `fromJson()`, `toJson()`

#### 3.11 Tạo Payment Service
**File:** `lib/services/payment_service.dart` (mới)

- `createPayment(orderId, gateway, amount)` - Tạo payment
- `verifyPayment(paymentId)` - Verify payment
- `getPaymentUrl(paymentId)` - Lấy URL thanh toán (cho web redirect)
- `handlePaymentCallback(url)` - Xử lý callback từ gateway

#### 3.12 Tạo Promotion Service
**File:** `lib/services/promotion_service.dart` (mới)

- `getPromotions()` - Lấy danh sách promotions
- `validatePromotionCode(code, cartTotal)` - Validate code
- `calculateDiscount(cartItems, promotions, vouchers)` - Tính discount

#### 3.13 Tạo Checkout Provider
**File:** `lib/features/checkout/providers/checkout_provider.dart` (mới)

- State: `selectedPaymentMethod`, `selectedPromotions`, `selectedVoucher`, `discountAmount`, `finalTotal`
- Methods: `applyPromotion(code)`, `removePromotion(code)`, `applyVoucher(code)`, `calculateTotal()`, `createOrder()`, `processPayment()`

#### 3.14 Cập Nhật Checkout Screen
**File:** `lib/features/checkout/screens/checkout_screen.dart`

- Thêm section chọn phương thức thanh toán
- Thêm section nhập mã khuyến mãi/voucher
- Hiển thị breakdown: Subtotal, Discount, Shipping, Tax, Total
- Button "Thanh toán" với flow:
  1. Validate promotions
  2. Create order
  3. Create payment
  4. Redirect to payment gateway (web) hoặc open payment app (mobile)

#### 3.15 Tạo Promotion Input Widget
**File:** `lib/widgets/checkout/promotion_input.dart` (mới)

- Input field để nhập mã khuyến mãi
- Button "Áp dụng"
- Hiển thị danh sách promotions đã áp dụng
- Hiển thị discount amount

#### 3.16 Tạo Payment Method Selector
**File:** `lib/widgets/checkout/payment_method_selector.dart` (mới)

- Radio buttons để chọn phương thức thanh toán
- Icons cho từng gateway
- Hiển thị phí (nếu có)

---

## Module 4: Logistics - Vận Chuyển & Theo Dõi Đơn Hàng

### Mục Tiêu
Tích hợp API với các đơn vị vận chuyển (GHN, GHTK, Custom) để tính phí ship tự động và theo dõi hành trình đơn hàng.

### Backend Changes

#### 4.1 Tạo Shipping Provider Service
**File:** `backend/src/services/shippingProviderService.js` (mới)

- Abstract class cho shipping providers
- Methods: `calculateShippingFee(address, weight, dimensions)`, `createShipment(order, address)`, `trackShipment(trackingNumber)`, `cancelShipment(shipmentId)`
- Implementations:
  - `GHNService` - Tích hợp GHN API
  - `GHTKService` - Tích hợp GHTK API
  - `CustomShippingService` - Tính phí theo khoảng cách/trọng lượng

#### 4.2 Tạo Shipping Model
**File:** `backend/src/models/Shipping.js` (mới)

- Schema: `orderId`, `provider` (enum: `'ghn'`, `'ghtk'`, `'custom'`), `trackingNumber`, `status`, `fee`, `estimatedDeliveryDate`, `currentLocation`, `history` (array of tracking events), `addressFrom`, `addressTo`
- Indexes: `orderId`, `trackingNumber`, `status`
- Methods: `toJSON()`, `addTrackingEvent(event)`

#### 4.3 Tạo Shipping Controller
**File:** `backend/src/controllers/shippingController.js` (mới)

- `POST /api/shipping/calculate` - Tính phí ship (trước khi checkout)
- `POST /api/shipping/create` - Tạo shipment (sau khi đặt hàng)
- `GET /api/shipping/:trackingNumber/track` - Theo dõi đơn hàng
- `GET /api/shipping/order/:orderId` - Lấy thông tin shipping của đơn hàng
- `POST /api/shipping/:shipmentId/cancel` - Hủy shipment

#### 4.4 Cập Nhật Order Controller
**File:** `backend/src/controllers/orderController.js`

- Cập nhật `createOrder()` để:
  - Tính shipping fee dựa trên địa chỉ và trọng lượng
  - Tạo shipping record
- Thêm endpoint `POST /api/orders/:id/ship` - Tạo shipment và cập nhật status thành "shipped"
- Thêm endpoint `GET /api/orders/:id/tracking` - Lấy thông tin tracking

#### 4.5 Tạo Shipping Webhook Handler
**File:** `backend/src/controllers/shippingWebhookController.js` (mới)

- `POST /api/webhooks/shipping/ghn` - Webhook từ GHN
- `POST /api/webhooks/shipping/ghtk` - Webhook từ GHTK
- Xử lý events: `shipped`, `in_transit`, `delivered`, `failed`
- Cập nhật order status và shipping status

#### 4.6 Tạo Address Service (Helper)
**File:** `backend/src/services/addressService.js` (mới)

- `parseAddress(addressString)` - Parse địa chỉ thành components
- `calculateDistance(address1, address2)` - Tính khoảng cách (cho custom shipping)
- `getProvinceCode(provinceName)` - Lấy mã tỉnh/thành phố

### Frontend Changes

#### 4.7 Tạo Shipping Model
**File:** `lib/models/shipping.dart` (mới)

- Fields: `id`, `orderId`, `provider`, `trackingNumber`, `status`, `fee`, `estimatedDeliveryDate`, `currentLocation`, `history`
- Methods: `fromJson()`, `toJson()`

#### 4.8 Tạo Shipping Service
**File:** `lib/services/shipping_service.dart` (mới)

- `calculateShippingFee(address, weight)` - Tính phí ship
- `getShippingProviders()` - Lấy danh sách đơn vị vận chuyển
- `trackShipment(trackingNumber)` - Theo dõi đơn hàng
- `getShippingHistory(trackingNumber)` - Lấy lịch sử vận chuyển

#### 4.9 Cập Nhật Checkout Provider
**File:** `lib/features/checkout/providers/checkout_provider.dart`

- Thêm method `calculateShippingFee(address)` - Tính phí ship
- Thêm field `selectedShippingProvider`
- Cập nhật `calculateTotal()` để include shipping fee

#### 4.10 Cập Nhật Checkout Screen
**File:** `lib/features/checkout/screens/checkout_screen.dart`

- Thêm section chọn đơn vị vận chuyển
- Hiển thị phí ship và thời gian dự kiến
- Auto-calculate shipping fee khi chọn địa chỉ

#### 4.11 Tạo Shipping Provider Selector
**File:** `lib/widgets/checkout/shipping_provider_selector.dart` (mới)

- Radio buttons để chọn đơn vị vận chuyển
- Hiển thị phí và thời gian dự kiến
- Logo của từng provider

#### 4.12 Tạo Order Tracking Screen
**File:** `lib/features/orders/screens/order_tracking_screen.dart` (mới)

- Hiển thị trạng thái đơn hàng
- Timeline của hành trình vận chuyển
- Map hiển thị vị trí hiện tại (nếu có)
- Button "Theo dõi chi tiết"

#### 4.13 Cập Nhật Order Detail Screen
**File:** `lib/features/orders/screens/order_detail_screen.dart`

- Thêm section "Thông tin vận chuyển"
- Hiển thị tracking number
- Button "Theo dõi đơn hàng"
- Timeline tracking

---

## Dependencies Cần Thêm

### Backend (`backend/package.json`)
- `socket.io` - WebSocket cho real-time updates
- `axios` - HTTP client cho shipping APIs
- `moment` - Date manipulation
- `stripe` - Stripe payment gateway
- `crypto` - Encryption (built-in)

### Frontend (`pubspec.yaml`)
- `webview_flutter` - WebView cho payment redirects
- `url_launcher` - Mở payment apps
- `socket_io_client` - WebSocket client
- `google_maps_flutter` - Map cho tracking (optional)

---

## Database Migrations

### Migration 1: Add Role & Shop Fields
**File:** `backend/scripts/migrations/002_add_role_and_shop.js`

- Thêm field `role` vào users collection
- Thêm field `shopId` vào users collection
- Tạo shops collection
- Tạo indexes

### Migration 2: Add Product Variants
**File:** `backend/scripts/migrations/003_add_product_variants.js`

- Tạo productvariants collection
- Tạo inventorytransactions collection
- Thêm field `hasVariants` vào products
- Tạo indexes

### Migration 3: Add Promotions & Payments
**File:** `backend/scripts/migrations/004_add_promotions_payments.js`

- Tạo promotions collection
- Tạo vouchers collection
- Tạo payments collection
- Cập nhật orders để thêm promotion fields

### Migration 4: Add Shipping
**File:** `backend/scripts/migrations/005_add_shipping.js`

- Tạo shippings collection
- Cập nhật orders để thêm shipping fields
- Tạo indexes

---

## Testing Strategy

### Unit Tests
- Test inventory service logic
- Test promotion calculation logic
- Test payment gateway integrations (mock)
- Test shipping fee calculation

### Integration Tests
- Test order flow với variants và promotions
- Test payment flow end-to-end
- Test shipping creation và tracking

### E2E Tests
- Test checkout flow hoàn chỉnh
- Test seller shop management
- Test order tracking

---

## Security Considerations

1. **Payment Security**: Không lưu thông tin thẻ tín dụng, chỉ lưu transaction IDs
2. **Role-based Access**: Kiểm tra permissions ở cả backend và frontend
3. **Inventory Race Conditions**: Sử dụng database transactions và locks
4. **Promotion Abuse**: Rate limiting và validation
5. **Shipping API Keys**: Lưu trong environment variables, không commit vào git

---

## Deployment Checklist

- [ ] Setup environment variables cho payment gateways
- [ ] Setup environment variables cho shipping APIs
- [ ] Configure WebSocket server
- [ ] Setup webhook endpoints cho payment và shipping
- [ ] Run database migrations
- [ ] Test payment flows trên staging
- [ ] Test shipping integrations
- [ ] Setup monitoring và logging
- [ ] Configure rate limiting
- [ ] Setup backup strategy

---

## Timeline Ước Tính

- **Module 1 (Auth & IAM)**: 1-2 tuần
- **Module 2 (PIM)**: 2-3 tuần
- **Module 3 (Cart & Checkout)**: 2-3 tuần
- **Module 4 (Logistics)**: 1-2 tuần
- **Testing & Integration**: 1-2 tuần

**Tổng cộng**: 7-12 tuần (tùy vào team size và kinh nghiệm)
