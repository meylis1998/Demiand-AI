import 'package:equatable/equatable.dart';

/// Pagination parameters for list requests
class PaginationParams extends Equatable {
  /// Creates PaginationParams
  const PaginationParams({
    this.page = 1,
    this.limit = 20,
  });

  /// Current page number (1-indexed)
  final int page;

  /// Number of items per page
  final int limit;

  /// Offset for the current page
  int get offset => (page - 1) * limit;

  /// Creates params for the next page
  PaginationParams get nextPage => copyWith(page: page + 1);

  /// Creates params for the previous page
  PaginationParams get previousPage => copyWith(page: page > 1 ? page - 1 : 1);

  /// Creates a copy with updated fields
  PaginationParams copyWith({
    int? page,
    int? limit,
  }) {
    return PaginationParams(
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }

  /// Converts to query parameters map
  Map<String, dynamic> toQueryParams() {
    return {
      'page': page,
      'limit': limit,
    };
  }

  @override
  List<Object?> get props => [page, limit];
}

/// Paginated response wrapper
class PaginatedResponse<T> extends Equatable {
  /// Creates a PaginatedResponse
  const PaginatedResponse({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  /// Creates an empty PaginatedResponse
  const PaginatedResponse.empty()
      : items = const [],
        currentPage = 1,
        totalPages = 0,
        totalItems = 0,
        itemsPerPage = 20;

  /// List of items in the current page
  final List<T> items;

  /// Current page number
  final int currentPage;

  /// Total number of pages
  final int totalPages;

  /// Total number of items across all pages
  final int totalItems;

  /// Number of items per page
  final int itemsPerPage;

  /// Whether there are more pages
  bool get hasNextPage => currentPage < totalPages;

  /// Whether there is a previous page
  bool get hasPreviousPage => currentPage > 1;

  /// Whether this is the first page
  bool get isFirstPage => currentPage == 1;

  /// Whether this is the last page
  bool get isLastPage => currentPage >= totalPages;

  /// Whether the response is empty
  bool get isEmpty => items.isEmpty;

  /// Whether the response is not empty
  bool get isNotEmpty => items.isNotEmpty;

  /// Creates a new response with mapped items
  PaginatedResponse<R> map<R>(R Function(T) mapper) {
    return PaginatedResponse<R>(
      items: items.map(mapper).toList(),
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: totalItems,
      itemsPerPage: itemsPerPage,
    );
  }

  /// Creates a copy with updated fields
  PaginatedResponse<T> copyWith({
    List<T>? items,
    int? currentPage,
    int? totalPages,
    int? totalItems,
    int? itemsPerPage,
  }) {
    return PaginatedResponse<T>(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
    );
  }

  @override
  List<Object?> get props => [
        items,
        currentPage,
        totalPages,
        totalItems,
        itemsPerPage,
      ];
}

/// Type alias for PaginatedResponse for convenience
typedef PaginatedResult<T> = PaginatedResponse<T>;
