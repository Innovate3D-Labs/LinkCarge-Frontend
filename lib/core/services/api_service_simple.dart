import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/app_config.dart';
import '../models/charger_model.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/community_post_model.dart';

/// Simple REST API client for LinkCarge backend (without Retrofit)
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  // User endpoints
  Future<User> getCurrentUser() async {
    final response = await _dio.get('/users/me');
    return User.fromJson(response.data);
  }

  Future<User> updateUser(Map<String, dynamic> data) async {
    final response = await _dio.put('/users/me', data: data);
    return User.fromJson(response.data);
  }

  // Charger endpoints
  Future<List<Charger>> getChargers({
    double? latitude,
    double? longitude,
    double? radiusKm,
    double? minPrice,
    double? maxPrice,
    String? chargerType,
  }) async {
    final response = await _dio.get('/chargers', queryParameters: {
      if (latitude != null) 'lat': latitude,
      if (longitude != null) 'lng': longitude,
      if (radiusKm != null) 'radius': radiusKm,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (chargerType != null) 'charger_type': chargerType,
    });
    return (response.data as List).map((e) => Charger.fromJson(e)).toList();
  }

  Future<Charger> getCharger(String id) async {
    final response = await _dio.get('/chargers/$id');
    return Charger.fromJson(response.data);
  }

  Future<Charger> createCharger(Map<String, dynamic> data) async {
    final response = await _dio.post('/chargers', data: data);
    return Charger.fromJson(response.data);
  }

  Future<Charger> updateCharger(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/chargers/$id', data: data);
    return Charger.fromJson(response.data);
  }

  Future<void> deleteCharger(String id) async {
    await _dio.delete('/chargers/$id');
  }

  // Booking endpoints
  Future<List<Booking>> getBookings({String? status, String? type}) async {
    final response = await _dio.get('/bookings', queryParameters: {
      if (status != null) 'status': status,
      if (type != null) 'type': type,
    });
    return (response.data as List).map((e) => Booking.fromJson(e)).toList();
  }

  Future<Booking> getBooking(String id) async {
    final response = await _dio.get('/bookings/$id');
    return Booking.fromJson(response.data);
  }

  Future<Booking> createBooking(Map<String, dynamic> data) async {
    final response = await _dio.post('/bookings', data: data);
    return Booking.fromJson(response.data);
  }

  Future<Booking> cancelBooking(String id, Map<String, dynamic> reason) async {
    final response = await _dio.put('/bookings/$id/cancel', data: reason);
    return Booking.fromJson(response.data);
  }

  Future<Booking> startSession(String id) async {
    final response = await _dio.post('/bookings/$id/session/start');
    return Booking.fromJson(response.data);
  }

  Future<Booking> endSession(String id) async {
    final response = await _dio.post('/bookings/$id/session/end');
    return Booking.fromJson(response.data);
  }

  // Review endpoints
  Future<List<Review>> getChargerReviews(String chargerId) async {
    final response = await _dio.get('/chargers/$chargerId/reviews');
    return (response.data as List).map((e) => Review.fromJson(e)).toList();
  }

  Future<Review> createReview(String bookingId, Map<String, dynamic> data) async {
    final response = await _dio.post('/bookings/$bookingId/review', data: data);
    return Review.fromJson(response.data);
  }

  // Community endpoints
  Future<List<CommunityPost>> getCommunityPosts({int? page, int? limit}) async {
    final response = await _dio.get('/community/posts', queryParameters: {
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
    });
    return (response.data as List).map((e) => CommunityPost.fromJson(e)).toList();
  }

  Future<CommunityPost> createPost(Map<String, dynamic> data) async {
    final response = await _dio.post('/community/posts', data: data);
    return CommunityPost.fromJson(response.data);
  }

  Future<void> likePost(String postId) async {
    await _dio.post('/community/posts/$postId/like');
  }

  Future<void> unlikePost(String postId) async {
    await _dio.delete('/community/posts/$postId/like');
  }

  Future<List<Achievement>> getAchievements() async {
    final response = await _dio.get('/community/achievements');
    return (response.data as List).map((e) => Achievement.fromJson(e)).toList();
  }

  // Payment endpoints
  Future<Map<String, dynamic>> createPaymentIntent(Map<String, dynamic> data) async {
    final response = await _dio.post('/payments/create-intent', data: data);
    return response.data;
  }

  Future<void> confirmPayment(Map<String, dynamic> data) async {
    await _dio.post('/payments/confirm', data: data);
  }
}

/// Create configured Dio instance
Dio createDio(String? authToken) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConfig.connectionTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      },
    ),
  );

  // Add logging interceptor
  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
  ));

  // Error handling interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        // Handle errors globally
        if (error.response?.statusCode == 401) {
          // Token expired - trigger refresh
        }
        return handler.next(error);
      },
    ),
  );

  return dio;
}

