# Bước 14: Trang Chủ (Home) ✅

Đã hoàn thành cập nhật HomeScreen với đầy đủ tính năng:
- Hero Banner/Slider
- Danh mục sản phẩm nổi bật
- Sản phẩm mới nhất
- Sản phẩm bán chạy
- Error handling và loading states
- Responsive grid layout

## 📦 Files Đã Tạo/Cập Nhật

### `lib/features/home/screens/home_screen.dart` (cập nhật)

HomeScreen với:
- Hero Banner với carousel support
- Category Grid responsive
- Featured Products Section
- Latest Products Section
- Best Selling Products Section
- Error handling cho từng section
- Loading states
- Retry functionality

### `lib/features/home/widgets/hero_banner.dart` (đã có)

Hero Banner Widget với:
- Single banner hoặc carousel
- Click để navigate
- Responsive design
- Placeholder khi không có ảnh

### `lib/features/home/widgets/category_grid.dart` (đã có)

Category Grid Widget với:
- Grid layout responsive
- Click để filter sản phẩm theo danh mục
- Icon và tên danh mục
- Default icons dựa trên tên category

### `lib/features/home/widgets/featured_products_section.dart` (đã có)

Featured Products Section Widget với:
- Horizontal scrollable list
- Loading state
- Empty state
- "Xem tất cả" button

---

## 🎯 Tính Năng

### 1. Hero Banner

✅ **Carousel Support** - Hỗ trợ nhiều banners với PageView  
✅ **Single Banner** - Hiển thị đơn giản khi chỉ có 1 banner  
✅ **Placeholder** - Gradient background khi không có ảnh  
✅ **Overlay Text** - Text overlay trên ảnh  
✅ **Click Navigation** - Navigate khi click vào banner  

### 2. Category Grid

✅ **Responsive Grid** - Tự động điều chỉnh số cột theo screen size  
✅ **Category Cards** - Card với icon và tên  
✅ **Default Icons** - Icon mặc định dựa trên tên category  
✅ **Product Count** - Hiển thị số lượng sản phẩm (nếu có)  
✅ **Navigation** - Navigate đến products page với filter  

### 3. Featured Products Section

✅ **Horizontal Scroll** - Scroll ngang để xem nhiều sản phẩm  
✅ **Loading State** - Hiển thị loading khi đang tải  
✅ **Empty State** - Hiển thị empty state khi không có sản phẩm  
✅ **See All Button** - Button "Xem tất cả" để navigate  
✅ **Product Cards** - Sử dụng ProductCard widget  

### 4. Error Handling

✅ **Per-Section Errors** - Mỗi section có error state riêng  
✅ **Error Widget** - Sử dụng ErrorWidget từ bước 13  
✅ **Retry Functionality** - Retry button cho từng section  
✅ **Non-Blocking** - Lỗi một section không block các section khác  

### 5. Loading States

✅ **Per-Section Loading** - Mỗi section có loading state riêng  
✅ **Loading Widget** - Sử dụng LoadingWidget từ bước 13  
✅ **Independent Loading** - Các section load độc lập  

---

## 📝 API

### HomeScreen

```dart
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
}
```

**State Management:**
- `_featuredProducts` - Danh sách sản phẩm nổi bật
- `_latestProducts` - Danh sách sản phẩm mới nhất
- `_bestSellingProducts` - Danh sách sản phẩm bán chạy
- `_isLoadingFeatured` - Loading state cho featured products
- `_isLoadingLatest` - Loading state cho latest products
- `_isLoadingBestSelling` - Loading state cho best selling products
- `_errorFeatured` - Error message cho featured products
- `_errorLatest` - Error message cho latest products
- `_errorBestSelling` - Error message cho best selling products

**Methods:**
- `_loadData()` - Load tất cả dữ liệu
- `_loadFeaturedProducts()` - Load featured products riêng
- `_loadLatestProducts()` - Load latest products riêng
- `_loadBestSellingProducts()` - Load best selling products riêng
- `_buildProductsSection()` - Build products section với error handling
- `_buildHeroBanner()` - Build hero banner

### HeroBanner

```dart
HeroBanner({
  Key? key,
  required List<BannerItem> banners,
  double height = 300,
  bool autoPlay = true,
  Duration autoPlayInterval = const Duration(seconds: 5),
})
```

**Parameters:**
- `banners` (required) - Danh sách banners
- `height` (optional) - Chiều cao banner (default: 300)
- `autoPlay` (optional) - Auto play carousel (default: true)
- `autoPlayInterval` (optional) - Duration giữa các slide (default: 5s)

### CategoryGrid

```dart
CategoryGrid({
  Key? key,
  required List<Category> categories,
  int desktopColumns = 4,
  int tabletColumns = 3,
  int mobileColumns = 2,
  void Function(Category)? onCategoryTap,
})
```

**Parameters:**
- `categories` (required) - Danh sách danh mục
- `desktopColumns` (optional) - Số cột trên desktop (default: 4)
- `tabletColumns` (optional) - Số cột trên tablet (default: 3)
- `mobileColumns` (optional) - Số cột trên mobile (default: 2)
- `onCategoryTap` (optional) - Callback khi click vào category

### FeaturedProductsSection

```dart
FeaturedProductsSection({
  Key? key,
  required String title,
  required List<Product> products,
  bool isLoading = false,
  VoidCallback? onSeeAll,
  String? seeAllRoute,
  Map<String, dynamic>? seeAllArguments,
  double cardHeight = 280,
  int? maxItems,
})
```

**Parameters:**
- `title` (required) - Tiêu đề section
- `products` (required) - Danh sách sản phẩm
- `isLoading` (optional) - Loading state (default: false)
- `onSeeAll` (optional) - Callback khi click "Xem tất cả"
- `seeAllRoute` (optional) - Route để navigate
- `seeAllArguments` (optional) - Arguments cho route
- `cardHeight` (optional) - Chiều cao card (default: 280)
- `maxItems` (optional) - Số lượng sản phẩm tối đa hiển thị

---

## 💻 Ví Dụ Sử Dụng

### HomeScreen

HomeScreen được sử dụng như một route trong app:

```dart
// Trong app_routes.dart
routes: {
  AppRoutes.home: (context) => const HomeScreen(),
  // ...
}
```

### Hero Banner

```dart
final banners = [
  BannerItem(
    title: 'Chào Mừng Đến Với Cửa Hàng',
    subtitle: 'Khám phá hàng ngàn sản phẩm chất lượng',
    icon: Icons.shopping_bag,
    onTap: () {
      Navigator.pushNamed(context, AppRoutes.products);
    },
  ),
  BannerItem(
    imageUrl: 'https://example.com/banner.jpg',
    title: 'Giảm Giá Lên Đến 50%',
    subtitle: 'Ưu đãi đặc biệt cho khách hàng mới',
    onTap: () {
      Navigator.pushNamed(context, AppRoutes.products);
    },
  ),
];

HeroBanner(
  banners: banners,
  height: 300,
)
```

### Category Grid

```dart
CategoryGrid(
  categories: productProvider.categories,
  onCategoryTap: (category) {
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: {'categoryId': category.id},
    );
  },
)
```

### Featured Products Section

```dart
FeaturedProductsSection(
  title: 'Sản Phẩm Nổi Bật',
  products: featuredProducts,
  isLoading: isLoading,
  seeAllRoute: AppRoutes.products,
  seeAllArguments: {'filter': 'featured'},
)
```

---

## 🎨 UI Features

### Layout Structure

```
┌─────────────────────────────────────┐
│         AppNavBar                   │
├─────────────────────────────────────┤
│                                     │
│      Hero Banner (Carousel)         │
│                                     │
├─────────────────────────────────────┤
│                                     │
│      Category Grid (2-4 columns)    │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  Sản Phẩm Nổi Bật    [Xem tất cả]  │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ P │ │ P │ │ P │ │ P │ →        │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  Sản Phẩm Mới Nhất    [Xem tất cả]  │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ P │ │ P │ │ P │ │ P │ →        │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  Sản Phẩm Bán Chạy    [Xem tất cả]  │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ P │ │ P │ │ P │ │ P │ →        │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
└─────────────────────────────────────┘
```

### Error State

```
┌─────────────────────────────────────┐
│  Sản Phẩm Nổi Bật                   │
│                                     │
│         ⚠️                          │
│  Không thể tải sản phẩm nổi bật     │
│                                     │
│      [🔄 Thử lại]                   │
│                                     │
└─────────────────────────────────────┘
```

### Loading State

```
┌─────────────────────────────────────┐
│  Sản Phẩm Nổi Bật                   │
│                                     │
│         ⭕                          │
│                                     │
└─────────────────────────────────────┘
```

---

## 🔧 Integration với Providers

### ProductProvider

HomeScreen sử dụng ProductProvider để:
- Load categories: `productProvider.loadCategories()`
- Load featured products: `productProvider.loadFeaturedProducts(limit: 10)`
- Load latest products: `productProvider.loadLatestProducts(limit: 10)`

```dart
final productProvider = Provider.of<ProductProvider>(context, listen: false);

// Load categories
await productProvider.loadCategories();

// Load featured products
final featured = await productProvider.loadFeaturedProducts(limit: 10);

// Load latest products
final latest = await productProvider.loadLatestProducts(limit: 10);
```

---

## 📱 Responsive Design

### Breakpoints

- **Desktop** (> 1200px): 4 cột category grid
- **Tablet** (600-1200px): 3 cột category grid
- **Mobile** (< 600px): 2 cột category grid

### Category Grid Responsive

```dart
int _getCrossAxisCount(double screenWidth) {
  if (screenWidth > 1200) {
    return desktopColumns; // 4
  } else if (screenWidth > 600) {
    return tabletColumns; // 3
  } else {
    return mobileColumns; // 2
  }
}
```

### Products Section Responsive

- Horizontal scroll trên tất cả screen sizes
- Card width cố định (200px) với margin
- Responsive padding

---

## 🎯 Use Cases

### 1. Initial Load

Khi user mở trang chủ:
1. Load categories
2. Load featured products
3. Load latest products
4. Load best selling products
5. Hiển thị tất cả sections

### 2. Error Handling

Khi một section bị lỗi:
1. Hiển thị ErrorWidget với message
2. Hiển thị retry button
3. User có thể retry section đó
4. Các section khác vẫn hoạt động bình thường

### 3. Pull to Refresh

User có thể pull to refresh để reload tất cả data:
```dart
RefreshIndicator(
  onRefresh: _loadData,
  child: SingleChildScrollView(...),
)
```

### 4. Category Navigation

Khi user click vào category:
1. Navigate đến products page
2. Filter products theo category
3. Hiển thị products của category đó

### 5. See All Navigation

Khi user click "Xem tất cả":
1. Navigate đến products page
2. Filter theo type (featured, latest, bestselling)
3. Hiển thị tất cả products của type đó

---

## ✅ Hoàn Thành

✅ **HomeScreen** - Màn hình chính với đầy đủ tính năng  
✅ **Hero Banner** - Banner carousel với navigation  
✅ **Category Grid** - Grid responsive với categories  
✅ **Featured Products** - Section sản phẩm nổi bật  
✅ **Latest Products** - Section sản phẩm mới nhất  
✅ **Best Selling Products** - Section sản phẩm bán chạy  
✅ **Error Handling** - Error handling cho từng section  
✅ **Loading States** - Loading states cho từng section  
✅ **Retry Functionality** - Retry cho từng section  
✅ **Responsive Design** - Responsive cho tất cả screen sizes  
✅ **Pull to Refresh** - Refresh toàn bộ data  

**Files:**
- `lib/features/home/screens/home_screen.dart` ✅ (cập nhật)
- `lib/features/home/widgets/hero_banner.dart` ✅ (đã có)
- `lib/features/home/widgets/category_grid.dart` ✅ (đã có)
- `lib/features/home/widgets/featured_products_section.dart` ✅ (đã có)

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 14, tiếp tục với:
- [ ] **Bước 15:** Danh Sách Sản phẩm - ProductsScreen với filter, sort, search
- [ ] **Bước 16:** Chi Tiết Sản phẩm - ProductDetailScreen
- [ ] **Bước 17:** Giỏ Hàng - CartScreen

---

## 📝 Notes

1. **Error Handling**: Mỗi section có error handling riêng, không block các section khác
2. **Loading States**: Mỗi section có loading state riêng, load độc lập
3. **Retry**: User có thể retry từng section riêng biệt
4. **Responsive**: Tất cả widgets tự động adapt với screen size
5. **Performance**: Load data song song để tối ưu performance

---

## 🔍 Best Practices

### 1. Error Handling

- Mỗi section có error state riêng
- Error không block toàn bộ screen
- Cung cấp retry button cho user
- Hiển thị error message rõ ràng

### 2. Loading States

- Mỗi section có loading state riêng
- Load data song song khi có thể
- Hiển thị loading indicator rõ ràng
- Không block UI khi loading

### 3. Data Loading

- Load categories trước
- Load products sections song song
- Cache data khi có thể
- Refresh khi user pull down

### 4. Navigation

- Navigate với arguments để filter
- Preserve state khi có thể
- Clear filters khi cần

---

**Cập nhật lần cuối:** 2025-01-17
