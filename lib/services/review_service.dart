import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/review_model.dart';

class ReviewService {
  static const String _localKey = 'local_reviews';

  static Future<List<ReviewModel>> fetchReviews(String listingId) async {
    try {
      final response = await Supabase.instance.client
          .from('reviews')
          .select()
          .eq('listing_id', listingId)
          .order('created_at', ascending: false);
      final list = (response as List)
          .map((m) => ReviewModel.fromMap(m as Map<String, dynamic>))
          .toList();
      await _cacheLocally(listingId, list);
      return list;
    } catch (_) {
      return await _fetchLocal(listingId);
    }
  }

  static Future<bool> submitReview({
    required String listingId,
    required double rating,
    String? comment,
  }) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      final userId = user?.id ?? 'anonymous';
      final reviewerName = user?.userMetadata?['name']?.toString() ??
          user?.userMetadata?['full_name']?.toString() ??
          (user?.email?.split('@').first) ??
          'Anonymous';
      final data = {
        'listing_id': listingId,
        'reviewer_id': userId,
        'reviewer_name': reviewerName,
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
        'created_at': DateTime.now().toIso8601String(),
      };
      await Supabase.instance.client.from('reviews').insert(data);
      final localReview = ReviewModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        listingId: listingId,
        reviewerId: userId,
        reviewerName: reviewerName,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
      await _appendLocal(listingId, localReview);
      return true;
    } catch (_) {
      try {
        final user = Supabase.instance.client.auth.currentUser;
        final localReview = ReviewModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          listingId: listingId,
          reviewerId: user?.id ?? 'anonymous',
          reviewerName: user?.userMetadata?['name']?.toString() ?? 'You',
          rating: rating,
          comment: comment,
          createdAt: DateTime.now(),
        );
        await _appendLocal(listingId, localReview);
        return true;
      } catch (_) {
        return false;
      }
    }
  }

  static Future<double> getAverageRating(String listingId) async {
    final reviews = await fetchReviews(listingId);
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold(0.0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }

  static Future<List<ReviewModel>> _fetchLocal(String listingId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('${_localKey}_$listingId');
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((m) => ReviewModel.fromMap(m as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _cacheLocally(
      String listingId, List<ReviewModel> reviews) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = reviews.map((r) => r.toMap()).toList();
      await prefs.setString('${_localKey}_$listingId', jsonEncode(data));
    } catch (_) {}
  }

  static Future<void> _appendLocal(
      String listingId, ReviewModel review) async {
    try {
      final existing = await _fetchLocal(listingId);
      final updated = [review, ...existing];
      await _cacheLocally(listingId, updated);
    } catch (_) {}
  }
}
