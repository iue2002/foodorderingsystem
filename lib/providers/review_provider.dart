import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/api.dart';
import '../services/auth_service.dart';
import '../utils/toast_utils.dart';

class ReviewModel {
  final int id;
  final int orderId;
  final int userId;
  final int dishId;
  final int score;
  final String content;
  final String? createTime;
  final String? userName;
  final String? dishName;
  final String? dishImage;

  ReviewModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.dishId,
    required this.score,
    required this.content,
    this.createTime,
    this.userName,
    this.dishName,
    this.dishImage,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'user_id': userId,
      'dish_id': dishId,
      'score': score,
      'content': content,
      'create_time': createTime,
      'user_name': userName,
      'dish_name': dishName,
      'dish_image': dishImage,
    };
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      orderId: json['order_id'],
      userId: json['user_id'],
      dishId: json['dish_id'],
      score: json['score'],
      content: json['content'] ?? '',
      createTime: json['create_time'],
      userName: json['user_name'] ?? json['username'],
      dishName: json['dish_name'] ?? json['dish']?['name'],
      dishImage: json['dish_image'] ?? json['dish']?['image'],
    );
  }

  ReviewModel copyWith({
    int? id,
    int? orderId,
    int? userId,
    int? dishId,
    int? score,
    String? content,
    String? createTime,
    String? userName,
    String? dishName,
    String? dishImage,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      dishId: dishId ?? this.dishId,
      score: score ?? this.score,
      content: content ?? this.content,
      createTime: createTime ?? this.createTime,
      userName: userName ?? this.userName,
      dishName: dishName ?? this.dishName,
      dishImage: dishImage ?? this.dishImage,
    );
  }

  // 获取评分星级显示
  String get scoreStars => '⭐' * score;

  // 获取评分描述
  String get scoreDescription {
    switch (score) {
      case 5:
        return '非常满意';
      case 4:
        return '满意';
      case 3:
        return '一般';
      case 2:
        return '不满意';
      case 1:
        return '非常不满意';
      default:
        return '未评分';
    }
  }

  // 是否为好评
  bool get isGoodReview => score >= 4;

  // 是否为差评
  bool get isBadReview => score <= 2;
}

class ReviewProvider with ChangeNotifier {
  List<ReviewModel> _reviews = [];
  List<ReviewModel> _dishReviews = [];
  List<ReviewModel> _orderReviews = [];
  ReviewModel? _currentReview;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isDeleting = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalReviews = 0;
  bool _hasMore = true;
  Map<int, double> _dishAverageScores = {};

  // Getters
  List<ReviewModel> get reviews => List.unmodifiable(_reviews);
  List<ReviewModel> get dishReviews => List.unmodifiable(_dishReviews);
  List<ReviewModel> get orderReviews => List.unmodifiable(_orderReviews);
  ReviewModel? get currentReview => _currentReview;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isDeleting => _isDeleting;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _reviews.isEmpty;
  bool get isNotEmpty => _reviews.isNotEmpty;
  int get currentPage => _currentPage;
  int get totalReviews => _totalReviews;
  bool get hasMore => _hasMore;
  Map<int, double> get dishAverageScores =>
      Map.unmodifiable(_dishAverageScores);

  // 清除错误信息
  void clearError() {
    _errorMessage = null;
  }

  // 重置状态
  void resetState() {
    _reviews.clear();
    _dishReviews.clear();
    _orderReviews.clear();
    _currentReview = null;
    _currentPage = 1;
    _totalReviews = 0;
    _hasMore = true;
    _dishAverageScores.clear();
    _errorMessage = null;
  }

  // 获取当前用户ID
  Future<int?> _getCurrentUserId() async {
    return await AuthService.getCurrentUserId();
  }

  // 创建评价
  Future<bool> createReview({
    required int orderId,
    required int dishId,
    required int score,
    required String content,
  }) async {
    if (_isCreating) return false;

    try {
      _isCreating = true;
      _errorMessage = null;

      final response = await ApiService.createReview({
        'order_id': orderId,
        'dish_id': dishId,
        'score': score,
        'content': content,
      });

      if (response.data['ok'] == true) {
        final newReviewId = response.data['id'];
        final userId = await _getCurrentUserId();

        final newReview = ReviewModel(
          id: newReviewId,
          orderId: orderId,
          userId: userId!,
          dishId: dishId,
          score: score,
          content: content,
          createTime: DateTime.now().toIso8601String(),
        );

        _reviews.insert(0, newReview);
        _currentReview = newReview;

        // 更新菜品平均评分
        _updateDishAverageScore(dishId);

        ToastUtils.showSuccess('评价提交成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '提交评价失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isCreating = false;
    }
  }

  // 获取菜品评价列表
  Future<bool> loadDishReviews(
    int dishId, {
    bool refresh = false,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      final response = await ApiService.getDishReviews(dishId);

      if (response.data['ok'] == true) {
        final List<dynamic> reviewsData = response.data['data'] ?? [];
        final List<ReviewModel> newReviews = reviewsData
            .map((json) => ReviewModel.fromJson(json))
            .toList();

        if (loadMore) {
          _dishReviews.addAll(newReviews);
          _currentPage++;
        } else {
          _dishReviews = newReviews;
          _currentPage = page;
        }

        _totalReviews = response.data['total'] ?? _dishReviews.length;
        _hasMore =
            newReviews.length >= limit && _dishReviews.length < _totalReviews;

        // 计算平均评分
        _calculateDishAverageScore(dishId);

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取评价列表失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // 获取订单评价列表
  Future<bool> loadOrderReviews(int orderId) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      final response = await ApiService.getOrderReviews(orderId);

      if (response.data['ok'] == true) {
        final List<dynamic> reviewsData = response.data['data'] ?? [];
        _orderReviews = reviewsData
            .map((json) => ReviewModel.fromJson(json))
            .toList();

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取订单评价失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // 管理员：获取所有评价
  Future<bool> loadAllReviews({
    bool refresh = false,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      final response = await ApiService.getAllReviews(
        page: loadMore ? _currentPage + 1 : page,
        limit: limit,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> reviewsData = response.data['data'] ?? [];
        final List<ReviewModel> newReviews = reviewsData
            .map((json) => ReviewModel.fromJson(json))
            .toList();

        if (loadMore) {
          _reviews.addAll(newReviews);
          _currentPage++;
        } else {
          _reviews = newReviews;
          _currentPage = page;
        }

        _totalReviews = response.data['total'] ?? _reviews.length;
        _hasMore =
            newReviews.length >= limit && _reviews.length < _totalReviews;

        // 更新所有菜品的平均评分
        for (final review in newReviews) {
          _updateDishAverageScore(review.dishId);
        }

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取评价列表失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // 管理员：删除评价
  Future<bool> deleteReview(int reviewId) async {
    if (_isDeleting) return false;

    try {
      _isDeleting = true;
      _errorMessage = null;

      final response = await ApiService.deleteReview(reviewId);

      if (response.data['ok'] == true) {
        final deletedReview = _reviews.firstWhere(
          (review) => review.id == reviewId,
          orElse: () => ReviewModel(
            id: 0,
            orderId: 0,
            userId: 0,
            dishId: 0,
            score: 0,
            content: '',
          ),
        );

        _reviews.removeWhere((review) => review.id == reviewId);
        _dishReviews.removeWhere((review) => review.id == reviewId);
        _orderReviews.removeWhere((review) => review.id == reviewId);

        if (_currentReview?.id == reviewId) {
          _currentReview = null;
        }

        // 更新菜品平均评分
        _updateDishAverageScore(deletedReview.dishId);

        ToastUtils.showSuccess('评价删除成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '删除评价失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isDeleting = false;
    }
  }

  // 加载更多评价
  Future<bool> loadMoreReviews({bool isDishReviews = false}) async {
    if (!_hasMore || _isLoading) return false;

    if (isDishReviews) {
      // 需要dishId参数，这里暂时不实现
      return false;
    } else {
      return await loadAllReviews(loadMore: true);
    }
  }

  // 刷新评价列表
  Future<bool> refreshReviews({bool isDishReviews = false, int? dishId}) async {
    if (isDishReviews && dishId != null) {
      return await loadDishReviews(dishId, refresh: true);
    } else {
      return await loadAllReviews(refresh: true);
    }
  }

  // 根据评分筛选评价
  List<ReviewModel> getReviewsByScore(int score, {bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    return reviews.where((review) => review.score == score).toList();
  }

  // 获取好评列表
  List<ReviewModel> getGoodReviews({bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    return reviews.where((review) => review.isGoodReview).toList();
  }

  // 获取差评列表
  List<ReviewModel> getBadReviews({bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    return reviews.where((review) => review.isBadReview).toList();
  }

  // 计算菜品平均评分
  void _calculateDishAverageScore(int dishId) {
    final dishReviewList = _dishReviews
        .where((review) => review.dishId == dishId)
        .toList();
    if (dishReviewList.isEmpty) {
      _dishAverageScores[dishId] = 0.0;
      return;
    }

    final totalScore = dishReviewList.fold(
      0,
      (sum, review) => sum + review.score,
    );
    _dishAverageScores[dishId] = totalScore / dishReviewList.length;
  }

  // 更新菜品平均评分
  void _updateDishAverageScore(int dishId) {
    _calculateDishAverageScore(dishId);
  }

  // 获取菜品平均评分
  double getDishAverageScore(int dishId) {
    return _dishAverageScores[dishId] ?? 0.0;
  }

  // 根据ID查找评价
  ReviewModel? findReviewById(int reviewId, {bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    try {
      return reviews.firstWhere((review) => review.id == reviewId);
    } catch (e) {
      return null;
    }
  }

  // 验证评价数据
  String? validateReviewData({required int score, required String content}) {
    if (score < 1 || score > 5) {
      return '评分必须在1-5星之间';
    }

    if (content.trim().isEmpty) {
      return '请输入评价内容';
    }

    if (content.trim().length < 5) {
      return '评价内容至少需要5个字符';
    }

    if (content.trim().length > 500) {
      return '评价内容不能超过500个字符';
    }

    return null; // 验证通过
  }

  // 获取评分统计
  Map<int, int> getScoreStatistics({bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    final Map<int, int> statistics = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (final review in reviews) {
      statistics[review.score] = (statistics[review.score] ?? 0) + 1;
    }

    return statistics;
  }

  // 获取好评率
  double getGoodReviewRate({bool isDishReviews = false}) {
    final reviews = isDishReviews ? _dishReviews : _reviews;
    if (reviews.isEmpty) return 0.0;

    final goodReviews = reviews.where((review) => review.isGoodReview).length;
    return (goodReviews / reviews.length) * 100;
  }

  // 清空当前评价
  void clearCurrentReview() {
    _currentReview = null;
  }

  // 释放资源
  @override
  void dispose() {
    _reviews.clear();
    _dishReviews.clear();
    _orderReviews.clear();
    _currentReview = null;
    _dishAverageScores.clear();
    super.dispose();
  }
}
