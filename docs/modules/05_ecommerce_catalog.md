# Module 5: E-Commerce & Catalog

## Overview

The E-Commerce & Catalog module provides users with access to DEMIAND's product ecosystem, including air fryers, accessories, and related appliances. The module integrates with external marketplaces (Wildberries, OZON) while also offering direct purchases and digital content such as device manuals and instructional materials.

---

## 1. Feature Requirements

### 1.1 Functional Requirements

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| EC-001 | Product catalog | Browse all DEMIAND products | Must Have |
| EC-002 | Product categories | Filter by category | Must Have |
| EC-003 | Product detail | View full product info | Must Have |
| EC-004 | Accessory compatibility | Show compatible accessories | Must Have |
| EC-005 | Digital manuals | Access device instructions | Must Have |
| EC-006 | Marketplace links | Links to Wildberries/OZON | Must Have |
| EC-007 | Product search | Search by name/features | Should Have |
| EC-008 | Wishlist | Save products for later | Should Have |
| EC-009 | Price alerts | Notify on price drops | Nice to Have |
| EC-010 | In-app purchase | Direct buy (future) | Future |
| EC-011 | Reviews integration | Show marketplace reviews | Nice to Have |
| EC-012 | AR preview | View product in AR | Future |

### 1.2 Product Categories

| Category | Count | Description |
|----------|-------|-------------|
| Аэрогрили | 10+ | Air fryers (main product line) |
| Аксессуары | 56+ | Grills, baskets, skewers, molds |
| Блендеры | 2+ | Heated blenders (DeMixi) |
| Кофеварки | 2+ | Coffee makers with milk tank |
| Мини-печи | 1+ | Compact ovens |

### 1.3 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| EC-NFR-001 | Catalog load time | < 2 seconds |
| EC-NFR-002 | Image optimization | WebP, lazy loading |
| EC-NFR-003 | Offline access | Cached products & manuals |
| EC-NFR-004 | Deep link support | Open specific products |

---

## 2. Data Models

### 2.1 Product Entity

```dart
/// Base product entity
class Product {
  final String id;
  final String sku;                    // Article number (e.g., DK-141)
  final String name;
  final String slug;
  final String description;
  final String fullDescription;
  final ProductCategory category;
  final ProductBrand brand;

  // Pricing
  final Money price;
  final Money? oldPrice;               // For discounts
  final double? discountPercent;

  // Media
  final List<ProductImage> images;
  final String? videoUrl;
  final String? manual3dModelUrl;       // For AR

  // Specifications
  final Map<String, String> specifications;
  final List<String> features;
  final List<String> includedItems;     // What's in the box

  // Availability
  final ProductAvailability availability;
  final List<MarketplaceLink> marketplaceLinks;

  // Relations
  final List<String> compatibleAccessoryIds;
  final List<String> compatibleWithDeviceIds;
  final List<String> relatedProductIds;

  // Ratings
  final double? averageRating;
  final int reviewsCount;

  // Digital content
  final ProductManual? manual;
  final List<VideoTutorial> tutorials;

  // Metadata
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isNew;
  final bool isBestseller;
  final bool isFeatured;

  const Product({...});
}

/// Product category
enum ProductCategory {
  airFryer('Аэрогрили', 'air_fryer', '🍳'),
  accessory('Аксессуары', 'accessory', '🧺'),
  blender('Блендеры', 'blender', '🫙'),
  coffeeMaker('Кофеварки', 'coffee_maker', '☕'),
  oven('Мини-печи', 'oven', '🔥');

  final String displayName;
  final String apiValue;
  final String emoji;
  const ProductCategory(this.displayName, this.apiValue, this.emoji);
}

/// Brand info
class ProductBrand {
  final String id;
  final String name;
  final String? logoUrl;

  const ProductBrand({
    required this.id,
    required this.name,
    this.logoUrl,
  });

  static const demiand = ProductBrand(
    id: 'demiand',
    name: 'DEMIAND',
    logoUrl: 'assets/images/demiand_logo.png',
  );
}

/// Price with currency
class Money {
  final double amount;
  final String currency;

  const Money({
    required this.amount,
    this.currency = 'RUB',
  });

  String get formatted {
    final formatter = NumberFormat.currency(
      locale: 'ru_RU',
      symbol: '₽',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}

/// Product image with variants
class ProductImage {
  final String id;
  final String url;
  final String? thumbnailUrl;
  final String? altText;
  final int order;
  final bool isPrimary;

  const ProductImage({
    required this.id,
    required this.url,
    this.thumbnailUrl,
    this.altText,
    this.order = 0,
    this.isPrimary = false,
  });
}

/// Product availability status
class ProductAvailability {
  final AvailabilityStatus status;
  final int? stockCount;
  final DateTime? restockDate;
  final String? availabilityNote;

  const ProductAvailability({
    required this.status,
    this.stockCount,
    this.restockDate,
    this.availabilityNote,
  });
}

enum AvailabilityStatus {
  inStock('В наличии', Colors.green),
  lowStock('Мало', Colors.orange),
  outOfStock('Нет в наличии', Colors.red),
  preOrder('Предзаказ', Colors.blue),
  discontinued('Снят с производства', Colors.grey);

  final String displayName;
  final Color color;
  const AvailabilityStatus(this.displayName, this.color);
}

/// Link to external marketplace
class MarketplaceLink {
  final Marketplace marketplace;
  final String url;
  final Money? price;                   // Price on marketplace
  final DateTime? priceUpdatedAt;

  const MarketplaceLink({
    required this.marketplace,
    required this.url,
    this.price,
    this.priceUpdatedAt,
  });
}

enum Marketplace {
  wildberries('Wildberries', 'https://wildberries.ru', 'wb_logo.png'),
  ozon('OZON', 'https://ozon.ru', 'ozon_logo.png'),
  yandexMarket('Яндекс Маркет', 'https://market.yandex.ru', 'ym_logo.png'),
  demiandShop('DEMIAND Shop', 'https://demiand.ru', 'demiand_logo.png');

  final String displayName;
  final String baseUrl;
  final String logoAsset;
  const Marketplace(this.displayName, this.baseUrl, this.logoAsset);
}
```

### 2.2 Air Fryer Specific Models

```dart
/// Extended product model for air fryers
class AirFryerProduct extends Product {
  final AirFryerSpecs specs;
  final List<CookingProgram> supportedPrograms;
  final bool hasWifi;
  final bool hasDualHeating;
  final bool hasSteamFunction;
  final int includedAccessoriesCount;

  const AirFryerProduct({
    required super.id,
    required super.name,
    // ... other product fields
    required this.specs,
    required this.supportedPrograms,
    this.hasWifi = false,
    this.hasDualHeating = false,
    this.hasSteamFunction = false,
    this.includedAccessoriesCount = 0,
  });
}

/// Air fryer specifications
class AirFryerSpecs {
  final double capacityLiters;          // e.g., 14.5L
  final int powerWatts;                 // e.g., 1700W
  final int programsCount;              // e.g., 16
  final TemperatureRange tempRange;
  final TimeRange timeRange;
  final Dimensions dimensions;
  final double weightKg;
  final String materialBody;
  final String materialBasket;
  final ControlType controlType;
  final String voltageInfo;

  const AirFryerSpecs({
    required this.capacityLiters,
    required this.powerWatts,
    required this.programsCount,
    required this.tempRange,
    required this.timeRange,
    required this.dimensions,
    required this.weightKg,
    required this.materialBody,
    required this.materialBasket,
    required this.controlType,
    this.voltageInfo = '220-240V, 50Hz',
  });
}

class TemperatureRange {
  final int min;
  final int max;
  final int step;

  const TemperatureRange({
    required this.min,
    required this.max,
    this.step = 1,
  });

  String get formatted => '$min°C - $max°C';
}

class TimeRange {
  final int minMinutes;
  final int maxMinutes;

  const TimeRange({
    required this.minMinutes,
    required this.maxMinutes,
  });

  String get formatted {
    final maxHours = maxMinutes ~/ 60;
    return '$minMinutes мин - $maxHours ч';
  }
}

class Dimensions {
  final double widthCm;
  final double depthCm;
  final double heightCm;

  const Dimensions({
    required this.widthCm,
    required this.depthCm,
    required this.heightCm,
  });

  String get formatted => '${widthCm}×${depthCm}×${heightCm} см';
}

enum ControlType {
  touch('Сенсорная панель'),
  mechanical('Механическое'),
  hybrid('Комбинированное');

  final String displayName;
  const ControlType(this.displayName);
}
```

### 2.3 Accessory Models

```dart
/// Accessory product with compatibility info
class AccessoryProduct extends Product {
  final AccessoryType type;
  final List<String> compatibleModelIds;
  final AccessoryMaterial material;
  final AccessoryDimensions? dimensions;

  const AccessoryProduct({
    required super.id,
    required super.name,
    // ... other fields
    required this.type,
    required this.compatibleModelIds,
    required this.material,
    this.dimensions,
  });

  bool isCompatibleWith(String modelId) {
    return compatibleModelIds.contains(modelId);
  }
}

enum AccessoryType {
  grill('Решётка', '🔲'),
  basket('Корзина', '🧺'),
  skewers('Шампуры', '🍢'),
  skewerHolder('Держатель шампуров', '📍'),
  bakingMold('Форма для выпечки', '🍰'),
  pizzaStone('Камень для пиццы', '🍕'),
  steamerInsert('Вставка для пара', '💨'),
  divider('Разделитель', '➗'),
  siliconeAccessory('Силиконовые аксессуары', '🧤'),
  other('Другое', '📦');

  final String displayName;
  final String emoji;
  const AccessoryType(this.displayName, this.emoji);
}

enum AccessoryMaterial {
  stainlessSteel('Нержавеющая сталь'),
  aluminum('Алюминий'),
  ceramicCoated('Керамическое покрытие'),
  teflonCoated('Тефлоновое покрытие'),
  silicone('Силикон'),
  glass('Стекло');

  final String displayName;
  const AccessoryMaterial(this.displayName);
}

class AccessoryDimensions {
  final double? diameterCm;
  final double? widthCm;
  final double? lengthCm;
  final double? heightCm;

  const AccessoryDimensions({
    this.diameterCm,
    this.widthCm,
    this.lengthCm,
    this.heightCm,
  });
}
```

### 2.4 Manual & Tutorial Models

```dart
/// Digital product manual
class ProductManual {
  final String id;
  final String productId;
  final String title;
  final String pdfUrl;
  final int pageCount;
  final String language;
  final String version;
  final int fileSizeBytes;
  final DateTime updatedAt;
  final List<ManualSection> sections;

  const ProductManual({
    required this.id,
    required this.productId,
    required this.title,
    required this.pdfUrl,
    required this.pageCount,
    this.language = 'ru',
    required this.version,
    required this.fileSizeBytes,
    required this.updatedAt,
    this.sections = const [],
  });

  String get fileSizeFormatted {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class ManualSection {
  final String title;
  final int startPage;
  final int endPage;

  const ManualSection({
    required this.title,
    required this.startPage,
    required this.endPage,
  });
}

/// Video tutorial
class VideoTutorial {
  final String id;
  final String productId;
  final String title;
  final String description;
  final String videoUrl;
  final String thumbnailUrl;
  final Duration duration;
  final TutorialType type;
  final List<String> tags;

  const VideoTutorial({
    required this.id,
    required this.productId,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.duration,
    required this.type,
    this.tags = const [],
  });
}

enum TutorialType {
  unboxing('Распаковка'),
  setup('Настройка'),
  cooking('Приготовление'),
  cleaning('Уход и чистка'),
  troubleshooting('Решение проблем');

  final String displayName;
  const TutorialType(this.displayName);
}
```

### 2.5 Wishlist & Alerts

```dart
/// Wishlist item
class WishlistItem {
  final String id;
  final String userId;
  final String productId;
  final Product product;
  final DateTime addedAt;
  final Money? priceWhenAdded;
  final bool priceAlertEnabled;
  final Money? targetPrice;

  const WishlistItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.product,
    required this.addedAt,
    this.priceWhenAdded,
    this.priceAlertEnabled = false,
    this.targetPrice,
  });

  bool get hasPriceDropped {
    if (priceWhenAdded == null) return false;
    return product.price.amount < priceWhenAdded!.amount;
  }

  double? get priceDifference {
    if (priceWhenAdded == null) return null;
    return priceWhenAdded!.amount - product.price.amount;
  }
}

/// Price alert notification
class PriceAlert {
  final String id;
  final String productId;
  final String productName;
  final Money oldPrice;
  final Money newPrice;
  final Marketplace marketplace;
  final DateTime triggeredAt;
  final bool isRead;

  const PriceAlert({...});

  double get savingsAmount => oldPrice.amount - newPrice.amount;
  double get savingsPercent => (savingsAmount / oldPrice.amount) * 100;
}
```

---

## 3. API Contracts

### 3.1 Product Endpoints

```yaml
# Product Catalog API

# Get all products with filters
GET /api/v1/products
  Query Parameters:
    - category: string (air_fryer|accessory|blender|coffee_maker|oven)
    - search: string
    - min_price: number
    - max_price: number
    - in_stock: bool
    - has_wifi: bool (for air fryers)
    - compatible_with: string (device model ID)
    - sort_by: string (price|name|popularity|newest)
    - sort_order: string (asc|desc)
    - page: int
    - limit: int
  Response: PaginatedResponse<ProductSummary>

# Get single product
GET /api/v1/products/{id}
  Response: Product (full details)

# Get product by SKU
GET /api/v1/products/sku/{sku}
  Response: Product

# Get product categories with counts
GET /api/v1/products/categories
  Response: List<CategoryInfo>

# Get compatible accessories for a device
GET /api/v1/products/{device_id}/accessories
  Response: List<AccessoryProduct>

# Get related products
GET /api/v1/products/{id}/related
  Query Parameters:
    - limit: int (default: 6)
  Response: List<ProductSummary>

# Search products
GET /api/v1/products/search
  Query Parameters:
    - q: string
    - limit: int
  Response: SearchResults

# Get featured/promoted products
GET /api/v1/products/featured
  Response: List<ProductSummary>

# Get bestsellers
GET /api/v1/products/bestsellers
  Query Parameters:
    - category: string?
    - limit: int
  Response: List<ProductSummary>

# Get new arrivals
GET /api/v1/products/new
  Query Parameters:
    - limit: int
  Response: List<ProductSummary>
```

### 3.2 Manual & Content Endpoints

```yaml
# Digital Content API

# Get product manual
GET /api/v1/products/{id}/manual
  Response: ProductManual

# Download manual PDF
GET /api/v1/manuals/{id}/download
  Response: Binary (PDF file)

# Get video tutorials for product
GET /api/v1/products/{id}/tutorials
  Query Parameters:
    - type: string?
  Response: List<VideoTutorial>

# Get all manuals (for offline download)
GET /api/v1/manuals
  Response: List<ManualSummary>
```

### 3.3 Wishlist Endpoints

```yaml
# Wishlist API

# Get user's wishlist
GET /api/v1/users/me/wishlist
  Response: List<WishlistItem>

# Add to wishlist
POST /api/v1/users/me/wishlist
  Body:
    product_id: string
    enable_price_alert: bool?
    target_price: number?
  Response: WishlistItem

# Remove from wishlist
DELETE /api/v1/users/me/wishlist/{product_id}
  Response: { success: bool }

# Update price alert
PATCH /api/v1/users/me/wishlist/{product_id}
  Body:
    enable_price_alert: bool
    target_price: number?
  Response: WishlistItem

# Get price alerts
GET /api/v1/users/me/price-alerts
  Query Parameters:
    - unread_only: bool
  Response: List<PriceAlert>

# Mark price alert as read
POST /api/v1/users/me/price-alerts/{id}/read
  Response: { success: bool }
```

### 3.4 Marketplace Integration

```yaml
# Marketplace API

# Get prices from all marketplaces
GET /api/v1/products/{id}/prices
  Response:
    prices: List<MarketplacePrice>
    best_price: MarketplacePrice
    last_updated: datetime

MarketplacePrice:
  marketplace: string
  price: Money
  url: string
  in_stock: bool
  delivery_info: string?

# Track click to marketplace
POST /api/v1/analytics/marketplace-click
  Body:
    product_id: string
    marketplace: string
    price: number
  Response: { tracking_id: string }
```

---

## 4. State Management (BLoC)

### 4.1 Product Catalog BLoC

```dart
// Events
abstract class CatalogEvent {}

class LoadProducts extends CatalogEvent {
  final ProductFilter? filter;
  LoadProducts({this.filter});
}

class LoadMoreProducts extends CatalogEvent {}

class SearchProducts extends CatalogEvent {
  final String query;
  SearchProducts(this.query);
}

class ApplyFilter extends CatalogEvent {
  final ProductFilter filter;
  ApplyFilter(this.filter);
}

class ClearFilters extends CatalogEvent {}

class SelectCategory extends CatalogEvent {
  final ProductCategory? category;
  SelectCategory(this.category);
}

// States
class CatalogState {
  final List<Product> products;
  final ProductFilter activeFilter;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final List<CategoryInfo> categories;

  const CatalogState({
    this.products = const [],
    this.activeFilter = const ProductFilter(),
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.categories = const [],
  });

  CatalogState copyWith({...});
}

class ProductFilter {
  final ProductCategory? category;
  final String? searchQuery;
  final Money? minPrice;
  final Money? maxPrice;
  final bool? inStockOnly;
  final bool? hasWifiOnly;
  final String? compatibleWithDevice;
  final ProductSortBy sortBy;
  final SortOrder sortOrder;

  const ProductFilter({
    this.category,
    this.searchQuery,
    this.minPrice,
    this.maxPrice,
    this.inStockOnly,
    this.hasWifiOnly,
    this.compatibleWithDevice,
    this.sortBy = ProductSortBy.popularity,
    this.sortOrder = SortOrder.descending,
  });

  bool get hasActiveFilters =>
      category != null ||
      searchQuery != null ||
      minPrice != null ||
      maxPrice != null ||
      inStockOnly == true ||
      hasWifiOnly == true;

  ProductFilter copyWith({...});
}

enum ProductSortBy {
  popularity,
  price,
  name,
  newest,
  rating,
}

// BLoC
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final ProductRepository _repository;
  int _currentPage = 1;

  CatalogBloc(this._repository) : super(const CatalogState()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<SearchProducts>(_onSearchProducts);
    on<ApplyFilter>(_onApplyFilter);
    on<ClearFilters>(_onClearFilters);
    on<SelectCategory>(_onSelectCategory);
  }

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<CatalogState> emit,
  ) async {
    _currentPage = 1;
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final filter = event.filter ?? state.activeFilter;
      final categories = await _repository.getCategories();
      final response = await _repository.getProducts(
        filter: filter,
        page: _currentPage,
      );

      emit(state.copyWith(
        products: response.data,
        activeFilter: filter,
        categories: categories,
        hasMore: response.meta.hasMorePages,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;

    emit(state.copyWith(isLoadingMore: true));
    _currentPage++;

    try {
      final response = await _repository.getProducts(
        filter: state.activeFilter,
        page: _currentPage,
      );

      emit(state.copyWith(
        products: [...state.products, ...response.data],
        hasMore: response.meta.hasMorePages,
        isLoadingMore: false,
      ));
    } catch (e) {
      _currentPage--;
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  void _onSelectCategory(
    SelectCategory event,
    Emitter<CatalogState> emit,
  ) {
    add(ApplyFilter(state.activeFilter.copyWith(
      category: event.category,
    )));
  }
}
```

### 4.2 Product Detail BLoC

```dart
// Events
abstract class ProductDetailEvent {}

class LoadProduct extends ProductDetailEvent {
  final String productId;
  LoadProduct(this.productId);
}

class LoadProductBySku extends ProductDetailEvent {
  final String sku;
  LoadProductBySku(this.sku);
}

class LoadAccessories extends ProductDetailEvent {}

class LoadPrices extends ProductDetailEvent {}

class ToggleWishlist extends ProductDetailEvent {}

class DownloadManual extends ProductDetailEvent {}

// States
class ProductDetailState {
  final Product? product;
  final List<AccessoryProduct> accessories;
  final List<Product> relatedProducts;
  final List<MarketplacePrice> prices;
  final bool isLoading;
  final bool isLoadingPrices;
  final bool isInWishlist;
  final String? error;
  final DownloadState? manualDownload;

  const ProductDetailState({
    this.product,
    this.accessories = const [],
    this.relatedProducts = const [],
    this.prices = const [],
    this.isLoading = false,
    this.isLoadingPrices = false,
    this.isInWishlist = false,
    this.error,
    this.manualDownload,
  });

  MarketplacePrice? get bestPrice {
    if (prices.isEmpty) return null;
    return prices.reduce((a, b) =>
        a.price.amount < b.price.amount ? a : b);
  }

  CatalogState copyWith({...});
}

class DownloadState {
  final DownloadStatus status;
  final double progress;
  final String? filePath;
  final String? error;

  const DownloadState({
    required this.status,
    this.progress = 0,
    this.filePath,
    this.error,
  });
}

enum DownloadStatus {
  idle,
  downloading,
  completed,
  failed,
}

// BLoC
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final ProductRepository _repository;
  final WishlistRepository _wishlistRepository;
  final DownloadService _downloadService;

  ProductDetailBloc({
    required ProductRepository repository,
    required WishlistRepository wishlistRepository,
    required DownloadService downloadService,
  }) : _repository = repository,
       _wishlistRepository = wishlistRepository,
       _downloadService = downloadService,
       super(const ProductDetailState()) {
    on<LoadProduct>(_onLoadProduct);
    on<LoadProductBySku>(_onLoadProductBySku);
    on<LoadAccessories>(_onLoadAccessories);
    on<LoadPrices>(_onLoadPrices);
    on<ToggleWishlist>(_onToggleWishlist);
    on<DownloadManual>(_onDownloadManual);
  }

  Future<void> _onLoadProduct(
    LoadProduct event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final product = await _repository.getProduct(event.productId);
      final isInWishlist = await _wishlistRepository.isInWishlist(event.productId);
      final related = await _repository.getRelatedProducts(event.productId);

      emit(state.copyWith(
        product: product,
        relatedProducts: related,
        isInWishlist: isInWishlist,
        isLoading: false,
      ));

      // Load accessories and prices in background
      add(LoadAccessories());
      add(LoadPrices());
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onLoadPrices(
    LoadPrices event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state.product == null) return;

    emit(state.copyWith(isLoadingPrices: true));

    try {
      final prices = await _repository.getMarketplacePrices(state.product!.id);
      emit(state.copyWith(prices: prices, isLoadingPrices: false));
    } catch (e) {
      emit(state.copyWith(isLoadingPrices: false));
    }
  }

  Future<void> _onDownloadManual(
    DownloadManual event,
    Emitter<ProductDetailState> emit,
  ) async {
    final manual = state.product?.manual;
    if (manual == null) return;

    emit(state.copyWith(
      manualDownload: const DownloadState(status: DownloadStatus.downloading),
    ));

    try {
      final filePath = await _downloadService.downloadPdf(
        manual.pdfUrl,
        'manual_${state.product!.sku}.pdf',
        onProgress: (progress) {
          emit(state.copyWith(
            manualDownload: DownloadState(
              status: DownloadStatus.downloading,
              progress: progress,
            ),
          ));
        },
      );

      emit(state.copyWith(
        manualDownload: DownloadState(
          status: DownloadStatus.completed,
          filePath: filePath,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        manualDownload: DownloadState(
          status: DownloadStatus.failed,
          error: e.toString(),
        ),
      ));
    }
  }
}
```

### 4.3 Wishlist BLoC

```dart
// Events
abstract class WishlistEvent {}

class LoadWishlist extends WishlistEvent {}

class AddToWishlist extends WishlistEvent {
  final String productId;
  final bool enablePriceAlert;
  final Money? targetPrice;
  AddToWishlist(this.productId, {
    this.enablePriceAlert = false,
    this.targetPrice,
  });
}

class RemoveFromWishlist extends WishlistEvent {
  final String productId;
  RemoveFromWishlist(this.productId);
}

class UpdatePriceAlert extends WishlistEvent {
  final String productId;
  final bool enabled;
  final Money? targetPrice;
  UpdatePriceAlert(this.productId, {
    required this.enabled,
    this.targetPrice,
  });
}

// States
class WishlistState {
  final List<WishlistItem> items;
  final Set<String> productIds;
  final bool isLoading;
  final String? error;

  const WishlistState({
    this.items = const [],
    this.productIds = const {},
    this.isLoading = false,
    this.error,
  });

  bool contains(String productId) => productIds.contains(productId);

  WishlistState copyWith({...});
}

// BLoC
class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final WishlistRepository _repository;

  WishlistBloc(this._repository) : super(const WishlistState()) {
    on<LoadWishlist>(_onLoadWishlist);
    on<AddToWishlist>(_onAddToWishlist);
    on<RemoveFromWishlist>(_onRemoveFromWishlist);
    on<UpdatePriceAlert>(_onUpdatePriceAlert);
  }

  Future<void> _onAddToWishlist(
    AddToWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    // Optimistic update
    emit(state.copyWith(
      productIds: {...state.productIds, event.productId},
    ));

    try {
      final item = await _repository.addToWishlist(
        productId: event.productId,
        enablePriceAlert: event.enablePriceAlert,
        targetPrice: event.targetPrice,
      );

      emit(state.copyWith(
        items: [...state.items, item],
      ));
    } catch (e) {
      // Revert on error
      emit(state.copyWith(
        productIds: state.productIds.difference({event.productId}),
        error: e.toString(),
      ));
    }
  }
}
```

---

## 5. UI Components

### 5.1 Screen Structure

```
ecommerce/
├── pages/
│   ├── catalog_page.dart            # Main product catalog
│   ├── product_detail_page.dart     # Product details
│   ├── category_page.dart           # Products by category
│   ├── search_page.dart             # Product search
│   ├── wishlist_page.dart           # User's wishlist
│   ├── manual_viewer_page.dart      # PDF manual viewer
│   ├── video_tutorial_page.dart     # Video player
│   └── accessory_finder_page.dart   # Find accessories for device
├── widgets/
│   ├── product/
│   │   ├── product_card.dart        # Product in grid
│   │   ├── product_list_tile.dart   # Product in list
│   │   ├── product_image_gallery.dart
│   │   ├── price_display.dart       # Price with discount
│   │   ├── availability_badge.dart  # Stock status
│   │   ├── specs_table.dart         # Specifications
│   │   ├── features_list.dart       # Feature bullets
│   │   └── rating_display.dart      # Stars + count
│   ├── marketplace/
│   │   ├── marketplace_button.dart  # Buy on WB/OZON
│   │   ├── price_comparison.dart    # Compare prices
│   │   └── best_price_banner.dart   # Lowest price highlight
│   ├── catalog/
│   │   ├── category_chips.dart      # Category filter
│   │   ├── filter_sheet.dart        # Full filter options
│   │   ├── sort_dropdown.dart       # Sort selector
│   │   └── catalog_header.dart      # Search + filter
│   ├── manual/
│   │   ├── manual_card.dart         # Manual download card
│   │   ├── tutorial_card.dart       # Video tutorial
│   │   └── download_button.dart     # Download with progress
│   └── wishlist/
│       ├── wishlist_button.dart     # Add/remove toggle
│       ├── wishlist_item.dart       # Item in wishlist
│       └── price_alert_config.dart  # Set price alert
└── bloc/
    ├── catalog_bloc.dart
    ├── product_detail_bloc.dart
    └── wishlist_bloc.dart
```

### 5.2 Key Widget Specifications

#### Product Card Widget
```dart
/// Product card for grid display
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onWishlistTap;
  final bool isInWishlist;

  // Structure:
  // ┌─────────────────────────┐
  // │  ┌─────────────────┐    │
  // │  │                 │ ♡  │  <- Wishlist button
  // │  │     [Image]     │    │
  // │  │                 │    │
  // │  └─────────────────┘    │
  // │                         │
  // │  [NEW] [WiFi]           │  <- Badges
  // │                         │
  // │  DEMIAND TISON          │  <- Name
  // │  DK-141                  │  <- SKU
  // │                         │
  // │  ████████░░ 4.8 (125)   │  <- Rating
  // │                         │
  // │  ̶1̶5̶ ̶9̶9̶0̶ ̶₽̶             │  <- Old price
  // │  12 990 ₽               │  <- Current price
  // │                         │
  // │  ● В наличии            │  <- Availability
  // └─────────────────────────┘

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with wishlist button
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: product.images.first.url,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: WishlistButton(
                    isActive: isInWishlist,
                    onTap: onWishlistTap,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges
                  if (product.isNew || product is AirFryerProduct)
                    _buildBadges(),
                  SizedBox(height: 8),
                  // Name & SKU
                  Text(
                    product.name,
                    style: TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    product.sku,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  SizedBox(height: 8),
                  // Rating
                  if (product.averageRating != null)
                    RatingDisplay(
                      rating: product.averageRating!,
                      reviewsCount: product.reviewsCount,
                    ),
                  SizedBox(height: 8),
                  // Price
                  PriceDisplay(
                    price: product.price,
                    oldPrice: product.oldPrice,
                  ),
                  SizedBox(height: 4),
                  // Availability
                  AvailabilityBadge(status: product.availability.status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### Price Comparison Widget
```dart
/// Compare prices across marketplaces
class PriceComparison extends StatelessWidget {
  final List<MarketplacePrice> prices;
  final VoidCallback Function(MarketplacePrice) onMarketplaceTap;

  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  Где купить                             │
  // ├─────────────────────────────────────────┤
  // │  [WB logo]  Wildberries    12 990 ₽  → │  <- Best price highlighted
  // │             ✓ В наличии                 │
  // ├─────────────────────────────────────────┤
  // │  [OZ logo]  OZON           13 490 ₽  → │
  // │             ✓ В наличии                 │
  // ├─────────────────────────────────────────┤
  // │  [DM logo]  DEMIAND Shop   14 990 ₽  → │
  // │             Доставка 1-2 дня            │
  // └─────────────────────────────────────────┘

  @override
  Widget build(BuildContext context) {
    final sortedPrices = [...prices]
      ..sort((a, b) => a.price.amount.compareTo(b.price.amount));
    final bestPrice = sortedPrices.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Где купить',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: 12),
        ...sortedPrices.map((price) => MarketplaceTile(
          price: price,
          isBestPrice: price == bestPrice,
          onTap: () => onMarketplaceTap(price),
        )),
      ],
    );
  }
}

class MarketplaceTile extends StatelessWidget {
  final MarketplacePrice price;
  final bool isBestPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isBestPrice ? Colors.green.withOpacity(0.1) : null,
          border: Border(
            bottom: BorderSide(color: Colors.grey[200]!),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/logos/${price.marketplace.logoAsset}',
              width: 40,
              height: 40,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        price.marketplace.displayName,
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      if (isBestPrice) ...[
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Лучшая цена',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 2),
                  Text(
                    price.inStock ? '✓ В наличии' : 'Нет в наличии',
                    style: TextStyle(
                      color: price.inStock ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price.price.formatted,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isBestPrice ? Colors.green[700] : null,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
```

---

## 6. Deep Linking

```dart
/// Deep link routes for products
class ProductDeepLinks {
  static const String productScheme = 'demiand://product/';
  static const String categoryScheme = 'demiand://category/';
  static const String accessoriesScheme = 'demiand://accessories/';

  /// Generate deep link for product
  static String productLink(String productId) {
    return '$productScheme$productId';
  }

  /// Generate deep link for SKU
  static String productSkuLink(String sku) {
    return '${productScheme}sku/$sku';
  }

  /// Parse deep link and navigate
  static void handleDeepLink(String uri, BuildContext context) {
    final parsedUri = Uri.parse(uri);

    if (parsedUri.scheme == 'demiand') {
      switch (parsedUri.host) {
        case 'product':
          final productId = parsedUri.pathSegments.isNotEmpty
              ? parsedUri.pathSegments.first
              : null;
          if (productId != null) {
            if (parsedUri.pathSegments.length > 1 &&
                parsedUri.pathSegments[0] == 'sku') {
              // Navigate by SKU
              Navigator.pushNamed(
                context,
                '/product',
                arguments: {'sku': parsedUri.pathSegments[1]},
              );
            } else {
              // Navigate by ID
              Navigator.pushNamed(
                context,
                '/product',
                arguments: {'id': productId},
              );
            }
          }
          break;

        case 'category':
          final category = parsedUri.pathSegments.isNotEmpty
              ? parsedUri.pathSegments.first
              : null;
          if (category != null) {
            Navigator.pushNamed(
              context,
              '/catalog',
              arguments: {'category': category},
            );
          }
          break;

        case 'accessories':
          final deviceId = parsedUri.pathSegments.isNotEmpty
              ? parsedUri.pathSegments.first
              : null;
          if (deviceId != null) {
            Navigator.pushNamed(
              context,
              '/accessories',
              arguments: {'deviceId': deviceId},
            );
          }
          break;
      }
    }
  }
}
```

---

## 7. Localization

```dart
abstract class CatalogStrings {
  // Catalog
  static const String catalog = 'Каталог';
  static const String allProducts = 'Все товары';
  static const String categories = 'Категории';
  static const String search = 'Поиск товаров';
  static const String filters = 'Фильтры';
  static const String sort = 'Сортировка';
  static const String clearFilters = 'Сбросить фильтры';

  // Sort options
  static const String sortByPopularity = 'По популярности';
  static const String sortByPrice = 'По цене';
  static const String sortByName = 'По названию';
  static const String sortByNewest = 'По новизне';
  static const String sortByRating = 'По рейтингу';

  // Product
  static const String description = 'Описание';
  static const String specifications = 'Характеристики';
  static const String included = 'В комплекте';
  static const String accessories = 'Аксессуары';
  static const String relatedProducts = 'Похожие товары';
  static const String whereToBuy = 'Где купить';
  static const String bestPrice = 'Лучшая цена';

  // Availability
  static const String inStock = 'В наличии';
  static const String lowStock = 'Мало';
  static const String outOfStock = 'Нет в наличии';
  static const String preOrder = 'Предзаказ';

  // Wishlist
  static const String wishlist = 'Избранное';
  static const String addToWishlist = 'В избранное';
  static const String removeFromWishlist = 'Убрать из избранного';
  static const String emptyWishlist = 'В избранном пока пусто';
  static const String priceAlert = 'Уведомить о снижении цены';
  static const String setTargetPrice = 'Желаемая цена';

  // Manual
  static const String manual = 'Инструкция';
  static const String download = 'Скачать';
  static const String downloading = 'Загрузка...';
  static const String openManual = 'Открыть инструкцию';
  static const String videoTutorials = 'Видеоинструкции';
}
```

---

**Previous Module:** [04_iot_device_control.md](./04_iot_device_control.md)
**Next Module:** [06_user_profile.md](./06_user_profile.md)
