import 'package:flutter/foundation.dart';
import '../models/dish_model.dart';
import '../services/api.dart';
import '../utils/toast_utils.dart';

class DishProvider with ChangeNotifier {
  List<DishModel> _dishes = [];
  List<DishModel> _categories = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _totalDishes = 0;
  String _searchKeyword = '';
  int? _selectedCategoryId;
  String? _errorMessage;

  // Getters
  List<DishModel> get dishes => List.unmodifiable(_dishes);
  List<DishModel> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  bool get isEmpty => _dishes.isEmpty;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalDishes => _totalDishes;
  String get searchKeyword => _searchKeyword;
  int? get selectedCategoryId => _selectedCategoryId;

  // 清除错误信息
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // 重置筛选条件
  void resetFilters() {
    _searchKeyword = '';
    _selectedCategoryId = null;
    _currentPage = 1;
    _hasMore = true;
    _dishes.clear();
    notifyListeners();
  }

  // 设置搜索关键词
  void setSearchKeyword(String keyword) {
    if (_searchKeyword != keyword) {
      _searchKeyword = keyword;
      _currentPage = 1;
      _hasMore = true;
      _dishes.clear();
      notifyListeners();
    }
  }

  // 设置分类筛选
  void setCategoryFilter(int? categoryId) {
    if (_selectedCategoryId != categoryId) {
      _selectedCategoryId = categoryId;
      _currentPage = 1;
      _hasMore = true;
      _dishes.clear();
      notifyListeners();
    }
  }

  // 加载分类列表
  Future<bool> loadCategories() async {
    try {
      final response = await ApiService.getCategories();

      if (response.data['ok'] == true) {
        final List<dynamic> categoriesData = response.data['data'] ?? [];
        _categories = categoriesData
            .map((json) => DishModel.fromJson(json))
            .toList();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '加载分类失败';
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      return false;
    }
  }

  // 加载菜品列表（支持分页、搜索、分类筛选）
  Future<bool> loadDishes({
    bool refresh = false,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      if (refresh) {
        _currentPage = 1;
        _hasMore = true;
        _dishes.clear();
      }

      final response = await ApiService.getDishes(
        page: loadMore ? _currentPage + 1 : page,
        limit: limit,
        kw: _searchKeyword,
        categoryId: _selectedCategoryId,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> dishesData = response.data['data'] ?? [];
        final List<DishModel> newDishes = dishesData
            .map((json) => DishModel.fromJson(json))
            .toList();

        if (loadMore) {
          _dishes.addAll(newDishes);
          _currentPage++;
        } else {
          _dishes = newDishes;
          _currentPage = page;
        }

        _totalDishes = response.data['total'] ?? _dishes.length;
        _hasMore = newDishes.length >= limit && _dishes.length < _totalDishes;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '加载菜品失败';
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 加载更多菜品
  Future<bool> loadMoreDishes() async {
    if (!_hasMore || _isLoading) return false;
    return await loadDishes(loadMore: true);
  }

  // 刷新菜品列表
  Future<bool> refreshDishes() async {
    return await loadDishes(refresh: true);
  }

  // 获取菜品详情
  Future<DishModel?> getDishDetail(int dishId) async {
    try {
      final response = await ApiService.getDishDetail(dishId);

      if (response.data['ok'] == true) {
        return DishModel.fromJson(response.data['data']);
      } else {
        _errorMessage = response.data['message'] ?? '获取菜品详情失败';
        return null;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      return null;
    }
  }

  // 搜索菜品
  Future<bool> searchDishes(String keyword) async {
    setSearchKeyword(keyword);
    return await loadDishes(refresh: true);
  }

  // 按分类筛选菜品
  Future<bool> filterByCategory(int? categoryId) async {
    setCategoryFilter(categoryId);
    return await loadDishes(refresh: true);
  }

  // 管理员：创建菜品
  Future<bool> createDish({
    required String name,
    required double price,
    required String description,
    required int categoryId,
    String? image,
    int stock = 0,
    int status = 1,
    String? availableFrom,
    String? availableTo,
  }) async {
    try {
      final response = await ApiService.createDish({
        'name': name,
        'price': price,
        'description': description,
        'category_id': categoryId,
        if (image != null) 'image': image,
        'stock': stock,
        'status': status,
        if (availableFrom != null) 'available_from': availableFrom,
        if (availableTo != null) 'available_to': availableTo,
      });

      if (response.data['ok'] == true) {
        // 刷新菜品列表
        await refreshDishes();
        ToastUtils.showSuccess('菜品创建成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '创建菜品失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 管理员：更新菜品
  Future<bool> updateDish(
    int dishId, {
    String? name,
    double? price,
    String? description,
    int? categoryId,
    String? image,
    int? stock,
    int? status,
    String? availableFrom,
    String? availableTo,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};

      if (name != null) updateData['name'] = name;
      if (price != null) updateData['price'] = price;
      if (description != null) updateData['description'] = description;
      if (categoryId != null) updateData['category_id'] = categoryId;
      if (image != null) updateData['image'] = image;
      if (stock != null) updateData['stock'] = stock;
      if (status != null) updateData['status'] = status;
      if (availableFrom != null) updateData['available_from'] = availableFrom;
      if (availableTo != null) updateData['available_to'] = availableTo;

      final response = await ApiService.updateDish(dishId, updateData);

      if (response.data['ok'] == true) {
        // 更新本地缓存中的菜品信息
        final index = _dishes.indexWhere((dish) => dish.id == dishId);
        if (index != -1) {
          // 重新获取菜品详情以更新本地缓存
          final updatedDish = await getDishDetail(dishId);
          if (updatedDish != null) {
            _dishes[index] = updatedDish;
          }
        }

        ToastUtils.showSuccess('菜品更新成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '更新菜品失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 管理员：删除菜品
  Future<bool> deleteDish(int dishId) async {
    try {
      final response = await ApiService.deleteDish(dishId);

      if (response.data['ok'] == true) {
        // 从本地缓存中移除菜品
        _dishes.removeWhere((dish) => dish.id == dishId);
        ToastUtils.showSuccess('菜品删除成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '删除菜品失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 管理员：更新菜品状态（上架/下架）
  Future<bool> updateDishStatus(int dishId, int status) async {
    try {
      final response = await ApiService.updateDishStatus(dishId, status);

      if (response.data['ok'] == true) {
        // 更新本地缓存中的菜品状态
        final index = _dishes.indexWhere((dish) => dish.id == dishId);
        if (index != -1) {
          _dishes[index] = _dishes[index].copyWith(status: status);
        }

        ToastUtils.showSuccess(status == 1 ? '菜品已上架' : '菜品已下架');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '更新菜品状态失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 根据ID查找菜品
  DishModel? findDishById(int dishId) {
    try {
      return _dishes.firstWhere((dish) => dish.id == dishId);
    } catch (e) {
      return null;
    }
  }

  // 获取热门菜品
  List<DishModel> getPopularDishes({int limit = 10}) {
    return _dishes.where((dish) => dish.status == 1 && dish.sales > 0).toList()
      ..sort((a, b) => b.sales.compareTo(a.sales))
      ..take(limit);
  }

  // 获取推荐菜品
  List<DishModel> getRecommendedDishes({int limit = 10}) {
    // 这里可以实现推荐算法，目前基于销量和评分
    return _dishes.where((dish) => dish.status == 1).toList()
      ..sort((a, b) {
        // 综合销量和其他因素进行排序
        final scoreA = a.sales * 0.7 + (a.rating ?? 0) * 0.3;
        final scoreB = b.sales * 0.7 + (b.rating ?? 0) * 0.3;
        return scoreB.compareTo(scoreA);
      })
      ..take(limit);
  }

  // 获取分类名称
  String getCategoryName(int categoryId) {
    try {
      final category = _categories.firstWhere((cat) => cat.id == categoryId);
      return category.name;
    } catch (e) {
      return '未分类';
    }
  }

  // 清空缓存
  void clearCache() {
    _dishes.clear();
    _categories.clear();
    _currentPage = 1;
    _hasMore = true;
    _totalDishes = 0;
    _searchKeyword = '';
    _selectedCategoryId = null;
    _errorMessage = null;
  }
}
