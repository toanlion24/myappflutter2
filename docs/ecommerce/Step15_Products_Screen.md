# Bước 15: Danh Sách Sản phẩm ✅

Đã hoàn thành triển khai ProductsScreen với đầy đủ tính năng:
- Grid/List view toggle
- Filter sidebar (danh mục, giá, rating)
- Sort options (giá, tên, mới nhất)
- Search bar với debounce
- Pagination/infinite scroll
- Error handling và loading states
- Responsive design

## 📦 Files Đã Tạo/Cập Nhật

### `lib/features/products/screens/products_screen.dart` (cập nhật)

ProductsScreen với:
- Search bar với debounce (500ms)
- Filter button mở drawer
- Sort dropdown
- View mode toggle (grid/list)
- Error handling
- Loading states
- Empty states

### `lib/features/products/widgets/product_grid.dart` (đã có)

Product Grid Widget với:
- Grid/List view toggle
- Responsive grid (2-4 cột)
- Infinite scroll với pagination
- Loading indicator ở cuối
- Product list item cho list view

### `lib/features/products/widgets/filter_sidebar.dart` (cập nhật)

Filter Sidebar Widget với:
- Category filter (radio buttons)
- Price range filter (RangeSlider)
- Rating filter (radio buttons)
- Reset button
- Responsive drawer

### `lib/features/products/widgets/sort_dropdown.dart` (đã có)

Sort Dropdown Widget với:
- Sort options: latest, price_asc, price_desc, name
- Compact mode (popup menu)
- Normal mode (dropdown)

### `lib/features/products/providers/product_provider.dart` (cập nhật)

Product Provider với:
- Price filter support
- Rating filter support
- Search với debounce
- Category filter
- Sort options

---

## 🎯 Tính Năng

### 1. Search Bar

✅ **Debounce** - Search sau 500ms khi user ngừng gõ  
✅ **Clear Button** - Button xóa search  
✅ **Submit** - Search khi nhấn Enter  
✅ **Real-time** - Cập nhật UI khi đang gõ  

### 2. Filter Sidebar

✅ **Category Filter** - Filter theo danh mục  
✅ **Price Range Filter** - Filter theo khoảng giá (RangeSlider)  
✅ **Rating Filter** - Filter theo rating tối thiểu  
✅ **Reset Button** - Xóa tất cả filters  
✅ **Drawer** - Mở drawer trên mobile, sidebar trên desktop  

### 3. Sort Options

✅ **Latest** - Sắp xếp mới nhất  
✅ **Price Ascending** - Giá tăng dần  
✅ **Price Descending** - Giá giảm dần  
✅ **Name A-Z** - Tên A-Z  
✅ **Compact Mode** - Popup menu cho mobile  

### 4. View Modes

✅ **Grid View** - Hiển thị dạng grid (2-4 cột)  
✅ **List View** - Hiển thị dạng list (horizontal)  
✅ **Toggle** - Chuyển đổi giữa grid và list  
✅ **Responsive** - Tự động điều chỉnh số cột  

### 5. Pagination

✅ **Infinite Scroll** - Tự động load thêm khi scroll đến cuối  
✅ **Loading Indicator** - Hiển thị loading ở cuối danh sách  
✅ **Load More** - Load thêm sản phẩm khi cần  

### 6. Error Handling

✅ **Error Widget** - Hiển thị lỗi với retry button  
✅ **Empty State** - Hiển thị empty state khi không có sản phẩm  
✅ **Loading States** - Loading indicator khi đang tải  

---

## 📝 API

### ProductsScreen

```dart
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
}
```

**State:**
- `_searchController` - TextEditingController cho search bar
- `_viewMode` - 'grid' hoặc 'list'
- `_searchDebounce` - Timer cho debounce

**Methods:**
- `_loadData()` - Load categories và products
- `_buildToolbar()` - Build toolbar với search và controls
- `_buildFilterDrawer()` - Build filter drawer
- `_performSearch()` - Perform search với debounce

### ProductGrid

```dart
ProductGrid({
  Key? key,
  required List<Product> products,
  bool isLoading = false,
  bool isLoadingMore = false,
  VoidCallback? onLoadMore,
  String viewMode = 'grid',
  ValueChanged<String>? onViewModeChanged,
  int desktopColumns = 4,
  int tabletColumns = 3,
  int mobileColumns = 2,
  Widget? emptyWidget,
})
```

**Parameters:**
- `products` (required) - Danh sách sản phẩm
- `isLoading` (optional) - Loading state (default: false)
- `isLoadingMore` (optional) - Loading more state (default: false)
- `onLoadMore` (optional) - Callback khi scroll đến cuối
- `viewMode` (optional) - 'grid' hoặc 'list' (default: 'grid')
- `onViewModeChanged` (optional) - Callback khi thay đổi view mode
- `desktopColumns` (optional) - Số cột trên desktop (default: 4)
- `tabletColumns` (optional) - Số cột trên tablet (default: 3)
- `mobileColumns` (optional) - Số cột trên mobile (default: 2)
- `emptyWidget` (optional) - Widget hiển thị khi empty

### FilterSidebar

```dart
FilterSidebar({
  Key? key,
  required List<Category> categories,
  String? selectedCategoryId,
  required ValueChanged<String?> onCategoryChanged,
  double? minPrice,
  double? maxPrice,
  ValueChanged<RangeValues>? onPriceChanged,
  double? minRating,
  ValueChanged<double?>? onRatingChanged,
  VoidCallback? onReset,
})
```

**Parameters:**
- `categories` (required) - Danh sách danh mục
- `selectedCategoryId` (optional) - Category đang được chọn
- `onCategoryChanged` (required) - Callback khi chọn category
- `minPrice` (optional) - Giá tối thiểu
- `maxPrice` (optional) - Giá tối đa
- `onPriceChanged` (optional) - Callback khi thay đổi giá
- `minRating` (optional) - Rating tối thiểu
- `onRatingChanged` (optional) - Callback khi thay đổi rating
- `onReset` (optional) - Callback khi reset filters

### SortDropdown

```dart
SortDropdown({
  Key? key,
  required String currentSort,
  required ValueChanged<String> onSortChanged,
  bool compact = false,
})
```

**Parameters:**
- `currentSort` (required) - Sort option hiện tại
- `onSortChanged` (required) - Callback khi thay đổi sort
- `compact` (optional) - Compact mode (default: false)

**Sort Options:**
- `'latest'` - Mới nhất
- `'price_asc'` - Giá tăng dần
- `'price_desc'` - Giá giảm dần
- `'name'` - Tên A-Z

### ProductProvider

**New Methods:**
- `filterByPrice(double? minPrice, double? maxPrice)` - Filter theo khoảng giá
- `filterByRating(double? minRating)` - Filter theo rating tối thiểu

**New Getters:**
- `minPrice` - Giá tối thiểu
- `maxPrice` - Giá tối đa
- `minRating` - Rating tối thiểu

---

## 💻 Ví Dụ Sử Dụng

### ProductsScreen

ProductsScreen được sử dụng như một route:

```dart
// Navigate với category filter
Navigator.pushNamed(
  context,
  AppRoutes.products,
  arguments: {'categoryId': 'cat_1'},
);

// Navigate với filter
Navigator.pushNamed(
  context,
  AppRoutes.products,
  arguments: {'filter': 'featured'},
);
```

### ProductGrid

```dart
ProductGrid(
  products: productProvider.products,
  isLoading: productProvider.isLoading,
  isLoadingMore: productProvider.isLoadingMore,
  onLoadMore: () {
    productProvider.loadMore();
  },
  viewMode: 'grid',
  onViewModeChanged: (mode) {
    setState(() {
      _viewMode = mode;
    });
  },
)
```

### FilterSidebar

```dart
FilterSidebar(
  categories: productProvider.categories,
  selectedCategoryId: productProvider.selectedCategoryId,
  minPrice: productProvider.minPrice,
  maxPrice: productProvider.maxPrice,
  minRating: productProvider.minRating,
  onCategoryChanged: (categoryId) {
    productProvider.filterByCategory(categoryId);
  },
  onPriceChanged: (rangeValues) {
    productProvider.filterByPrice(
      rangeValues.start,
      rangeValues.end,
    );
  },
  onRatingChanged: (rating) {
    productProvider.filterByRating(rating);
  },
  onReset: () {
    productProvider.clearFilters();
  },
)
```

### SortDropdown

```dart
SortDropdown(
  currentSort: productProvider.sortBy,
  onSortChanged: (sortBy) {
    productProvider.sortProducts(sortBy);
  },
  compact: true,
)
```

---

## 🎨 UI Features

### Layout Structure

```
┌─────────────────────────────────────┐
│         AppNavBar                   │
├─────────────────────────────────────┤
│  [Search Bar]              [Filter] │
│  [Sort] [Grid/List Toggle]          │
├─────────────────────────────────────┤
│                                     │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ P │ │ P │ │ P │ │ P │          │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
│  ┌───┐ ┌───┐ ┌───┐ ┌───┐          │
│  │ P │ │ P │ │ P │ │ P │          │
│  └───┘ └───┘ └───┘ └───┘          │
│                                     │
│         [Loading...]                │
│                                     │
└─────────────────────────────────────┘
```

### Filter Drawer

```
┌─────────────────────┐
│ Bộ lọc    [Đặt lại] │
├─────────────────────┤
│                     │
│ Danh mục            │
│ ○ Điện thoại        │
│ ● Laptop & Tablet   │
│ ○ Tai nghe          │
│                     │
│ Khoảng giá          │
│ [━━━━━━━━━━━━━━]    │
│ 0đ        10,000,000đ│
│                     │
│ Đánh giá            │
│ ○ ⭐⭐⭐⭐⭐ 5 sao   │
│ ○ ⭐⭐⭐⭐ 4 sao    │
│ ○ ⭐⭐⭐ 3 sao      │
│                     │
└─────────────────────┘
```

### List View

```
┌─────────────────────────────────────┐
│ ┌─────┐                             │
│ │ IMG │ Product Name                 │
│ │     │ Description...               │
│ │     │ $100                        │
│ └─────┘                             │
├─────────────────────────────────────┤
│ ┌─────┐                             │
│ │ IMG │ Product Name                 │
│ │     │ Description...               │
│ │     │ $200                        │
│ └─────┘                             │
└─────────────────────────────────────┘
```

---

## 🔧 Integration với Providers

### ProductProvider

ProductsScreen sử dụng ProductProvider để:
- Load products: `productProvider.loadProducts(refresh: true)`
- Load more: `productProvider.loadMore()`
- Search: `productProvider.searchProducts(query)`
- Filter by category: `productProvider.filterByCategory(categoryId)`
- Filter by price: `productProvider.filterByPrice(minPrice, maxPrice)`
- Filter by rating: `productProvider.filterByRating(minRating)`
- Sort: `productProvider.sortProducts(sortBy)`
- Clear filters: `productProvider.clearFilters()`

```dart
Consumer<ProductProvider>(
  builder: (context, productProvider, child) {
    // Loading state
    if (productProvider.isLoading && productProvider.products.isEmpty) {
      return const LoadingWidget(message: 'Đang tải sản phẩm...');
    }

    // Error state
    if (productProvider.errorMessage != null && 
        productProvider.products.isEmpty) {
      return ErrorWidget(
        message: productProvider.errorMessage!,
        onRetry: () {
          productProvider.loadProducts(refresh: true);
        },
      );
    }

    // Empty state
    if (productProvider.products.isEmpty && !productProvider.isLoading) {
      return EmptyStatePresets.products(
        onAction: () {
          productProvider.clearFilters();
          productProvider.loadProducts(refresh: true);
        },
      );
    }

    // Products grid/list
    return ProductGrid(
      products: productProvider.products,
      isLoading: productProvider.isLoading,
      isLoadingMore: productProvider.isLoadingMore,
      onLoadMore: () {
        productProvider.loadMore();
      },
    );
  },
)
```

---

## 📱 Responsive Design

### Breakpoints

- **Desktop** (> 1200px): 4 cột grid
- **Tablet** (600-1200px): 3 cột grid
- **Mobile** (< 600px): 2 cột grid

### Grid Responsive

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

### Filter Drawer

- **Mobile**: Drawer từ bên phải
- **Desktop**: Sidebar cố định (có thể implement sau)

---

## 🎯 Use Cases

### 1. Search Products

User gõ vào search bar:
1. Debounce 500ms
2. Search products theo query
3. Hiển thị kết quả
4. Clear button để xóa search

### 2. Filter by Category

User click vào category:
1. Filter products theo category
2. Reload products với filter
3. Update UI

### 3. Filter by Price

User kéo RangeSlider:
1. Update min/max price
2. Filter products theo price range
3. Update UI

### 4. Filter by Rating

User chọn rating:
1. Filter products có rating >= selected rating
2. Update UI

### 5. Sort Products

User chọn sort option:
1. Sort products theo option
2. Update UI

### 6. View Mode Toggle

User click grid/list toggle:
1. Chuyển đổi giữa grid và list view
2. Update UI

### 7. Infinite Scroll

User scroll đến cuối:
1. Detect scroll position
2. Load more products
3. Hiển thị loading indicator
4. Append products vào list

---

## ✅ Hoàn Thành

✅ **ProductsScreen** - Màn hình danh sách sản phẩm với đầy đủ tính năng  
✅ **Search Bar** - Search với debounce  
✅ **Filter Sidebar** - Filter theo category, price, rating  
✅ **Sort Dropdown** - Sort options  
✅ **View Mode Toggle** - Grid/List view  
✅ **Product Grid** - Grid view responsive  
✅ **Product List** - List view  
✅ **Infinite Scroll** - Pagination với infinite scroll  
✅ **Error Handling** - Error handling với retry  
✅ **Loading States** - Loading states  
✅ **Empty States** - Empty states  
✅ **Responsive Design** - Responsive cho tất cả screen sizes  

**Files:**
- `lib/features/products/screens/products_screen.dart` ✅ (cập nhật)
- `lib/features/products/widgets/product_grid.dart` ✅ (đã có)
- `lib/features/products/widgets/filter_sidebar.dart` ✅ (cập nhật)
- `lib/features/products/widgets/sort_dropdown.dart` ✅ (đã có)
- `lib/features/products/providers/product_provider.dart` ✅ (cập nhật)

---

## 🚀 Bước Tiếp Theo

Sau khi hoàn thành Bước 15, tiếp tục với:
- [ ] **Bước 16:** Chi Tiết Sản phẩm - ProductDetailScreen
- [ ] **Bước 17:** Giỏ Hàng - CartScreen
- [ ] **Bước 18:** Thanh Toán - CheckoutScreen

---

## 📝 Notes

1. **Search Debounce**: Debounce 500ms để tránh search quá nhiều lần
2. **Filter Integration**: Price và rating filter được tích hợp vào ProductProvider
3. **Infinite Scroll**: Tự động load thêm khi scroll đến cuối
4. **Responsive**: Tự động điều chỉnh số cột theo screen size
5. **Performance**: Filter và sort được thực hiện trên client side

---

## 🔍 Best Practices

### 1. Search Debounce

- Debounce 500ms để tránh search quá nhiều lần
- Cancel timer khi user tiếp tục gõ
- Search khi user nhấn Enter

### 2. Filter Management

- Mỗi filter có state riêng trong ProductProvider
- Apply filters khi thay đổi
- Clear filters khi reset

### 3. Infinite Scroll

- Detect scroll position chính xác
- Chỉ load more khi không đang loading
- Hiển thị loading indicator ở cuối

### 4. Error Handling

- Hiển thị error với retry button
- Không block UI khi có lỗi
- Clear error khi retry thành công

### 5. Performance

- Filter và sort trên client side
- Lazy load images
- Cache products khi có thể

---

**Cập nhật lần cuối:** 2025-01-17
