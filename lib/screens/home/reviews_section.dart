import 'package:flutter/material.dart';
import '../../models/review_model.dart';
import '../../services/review_service.dart';

const Color _kBackground = Color(0xFF0D0D0D);
const Color _kSurface = Color(0xFF1A1717);
const Color _kGold = Color(0xFFCBA35C);
const Color _kBorder = Color(0xFF2A2626);
const Color _kMutedText = Color(0xFF9B9B9B);
const Color _kMaroon = Color(0xFF7A1F35);

class ReviewsSection extends StatefulWidget {
  final String listingId;
  const ReviewsSection({super.key, required this.listingId});

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  List<ReviewModel> _reviews = [];
  double _avgRating = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final reviews = await ReviewService.fetchReviews(widget.listingId);
      final avg = await ReviewService.getAverageRating(widget.listingId);
      if (mounted) {
        setState(() {
          _reviews = reviews;
          _avgRating = avg;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 10),
          child: Row(
            children: [
              const Text(
                'Reviews',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _openWriteReview,
                icon: const Icon(Icons.rate_review_outlined, color: _kGold, size: 16),
                label: const Text(
                  'Write a Review',
                  style: TextStyle(color: _kGold, fontSize: 12),
                ),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
              ),
            ],
          ),
        ),
        if (_loading)
          const Center(child: CircularProgressIndicator(color: _kGold))
        else ...([
          _buildAverageRow(),
          const SizedBox(height: 10),
          if (_reviews.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _kSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kBorder),
              ),
              child: const Text(
                'No reviews yet. Be the first to review!',
                style: TextStyle(color: _kMutedText, fontSize: 12.5),
              ),
            )
          else
            ..._reviews.map(_buildReviewCard),
        ]),
      ],
    );
  }

  Widget _buildAverageRow() {
    return Row(
      children: [
        Text(
          _avgRating.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStars(_avgRating, size: 16),
            const SizedBox(height: 2),
            Text(
              '${_reviews.length} ${_reviews.length == 1 ? 'review' : 'reviews'}',
              style: const TextStyle(color: _kMutedText, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReviewCard(ReviewModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _kMaroon.withValues(alpha: 0.3),
                child: Text(
                  (r.reviewerName?.isNotEmpty == true)
                      ? r.reviewerName![0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: _kGold, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.reviewerName ?? 'Anonymous',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    _buildStars(r.rating, size: 12),
                  ],
                ),
              ),
              if (r.createdAt != null)
                Text(
                  _formatDate(r.createdAt!),
                  style: const TextStyle(color: _kMutedText, fontSize: 10.5),
                ),
            ],
          ),
          if (r.comment != null && r.comment!.isNotEmpty) ...([
            const SizedBox(height: 8),
            Text(
              r.comment!,
              style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildStars(double rating, {double size = 14}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating.floor();
        final half = !filled && i < rating;
        return Icon(
          filled ? Icons.star : (half ? Icons.star_half : Icons.star_border),
          color: _kGold,
          size: size,
        );
      }),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  void _openWriteReview() {
    int _selectedStars = 0;
    final commentController = TextEditingController();
    bool _submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Write a Review',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: _kMutedText),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('Rating', style: TextStyle(color: _kMutedText, fontSize: 12)),
              const SizedBox(height: 6),
              Row(
                children: List.generate(5, (i) {
                  return GestureDetector(
                    onTap: () => setModal(() => _selectedStars = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        i < _selectedStars ? Icons.star : Icons.star_border,
                        color: _kGold,
                        size: 32,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Share your experience (optional)...',
                  hintStyle: const TextStyle(color: _kMutedText, fontSize: 12.5),
                  filled: true,
                  fillColor: _kBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _kBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _kBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _kGold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting
                      ? null
                      : () async {
                          if (_selectedStars == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please select a rating')),
                            );
                            return;
                          }
                          setModal(() => _submitting = true);
                          final ok = await ReviewService.submitReview(
                            listingId: widget.listingId,
                            rating: _selectedStars.toDouble(),
                            comment: commentController.text.trim().isEmpty
                                ? null
                                : commentController.text.trim(),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (ok) {
                            _load();
                          } else {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to submit review')),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kGold,
                    foregroundColor: _kBackground,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0D0D0D)),
                        )
                      : const Text('Submit Review', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
