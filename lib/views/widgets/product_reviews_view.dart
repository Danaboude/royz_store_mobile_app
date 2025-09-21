import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../theme/app_theme.dart';
import '../../models/review.dart';
import '../../services/review_service.dart';
import '../../services/auth_service.dart';

class ProductReviewsView extends StatefulWidget {
  final int productId;
  const ProductReviewsView({super.key, required this.productId});

  @override
  State<ProductReviewsView> createState() => _ProductReviewsViewState();
}

class _ProductReviewsViewState extends State<ProductReviewsView> {
  int _tab = 0; // 0: summary, 1: list
  List<Review> _reviews = [];
  bool _loading = true;
  String? _error;
  int _userRating = 0;
  String _userComment = '';
  bool _submitting = false;
  bool _isLoggedIn = false;
  bool _hasPurchased = false;
  bool _alreadyReviewed = false;
  String? _userName;

  final ReviewService _reviewService = ReviewService();

  @override
  void initState() {
    super.initState();
    _fetchReviews();
    _checkUserState();
  }

  Future<void> _fetchReviews() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reviews = await _reviewService.fetchReviews(widget.productId);
            setState(() {
        _reviews = reviews;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _checkUserState() async {
    final authService = AuthService();
    final token = await authService.getToken();
    final isLoggedIn = token != null && token.isNotEmpty;
    setState(() {
      _isLoggedIn = isLoggedIn;
      // TODO: Implement real purchase and review checks
      // _hasPurchased = ...
      // _alreadyReviewed = ...
      // _userName = ...
    });
  }

  Future<void> _submitReview() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      // TODO: Get token from your auth provider
      String? token;
      await _reviewService.submitReview(
        productId: widget.productId,
        rating: _userRating,
        comment: _userComment,
        token: token,
      );
      setState(() {
        _userRating = 0;
        _userComment = '';
        _alreadyReviewed = true;
      });
      await _fetchReviews();
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('already reviewed')) {
        errorMsg = 'product.alreadyReviewed'.tr();
        setState(() { _alreadyReviewed = true; });
      } else if (errorMsg.contains('only review products you have purchased')) {
        errorMsg = 'product.mustPurchase'.tr();
        setState(() { _hasPurchased = false; });
      } else if (errorMsg.contains('Unauthorized')) {
        errorMsg = 'Please login to add a review.'.tr();
        setState(() { _isLoggedIn = false; });
      }
      setState(() { _error = errorMsg; });
    } finally {
      setState(() { _submitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final cardPadding = EdgeInsets.all(isSmallScreen ? 10 : 18);
    final tabFontSize = isSmallScreen ? 14.0 : 16.0;
    final tabPadding = EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 14);
    final starSize = isSmallScreen ? 18.0 : 22.0;
    final reviewFontSize = isSmallScreen ? 12.0 : 15.0;
    final titleFontSize = isSmallScreen ? 16.0 : 20.0;
    final subtitleFontSize = isSmallScreen ? 11.0 : 14.0;
    final buttonFontSize = isSmallScreen ? 14.0 : 16.0;
    final inputFontSize = isSmallScreen ? 13.0 : 15.0;
    final verticalGap = isSmallScreen ? 10.0 : 16.0;
    final horizontalGap = isSmallScreen ? 8.0 : 16.0;
    final totalReviews = _reviews.length;
    final averageRating = totalReviews > 0 ? _reviews.map((r) => r.rating).reduce((a, b) => a + b) / totalReviews : 0.0;
    final ratingCounts = [5, 4, 3, 2, 1].map((star) => _reviews.where((r) => r.rating == star).length).toList();
        return Card(
      color: kWhite,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tab bar
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = 0),
                    child: Container(
                      padding: tabPadding,
                      decoration: BoxDecoration(
                        color: _tab == 0 ? kAccentColor.withOpacity(0.12) : Colors.transparent,
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                      ),
                      alignment: Alignment.center,
                      child: Text('Reviews & Ratings'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: _tab == 0 ? kPrimaryColor : kDark.withOpacity(0.5), fontSize: tabFontSize)),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = 1),
                    child: Container(
                      padding: tabPadding,
                      decoration: BoxDecoration(
                        color: _tab == 1 ? kAccentColor.withOpacity(0.12) : Colors.transparent,
                        borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
                      ),
                      alignment: Alignment.center,
                      child: Text('User Reviews'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: _tab == 1 ? kPrimaryColor : kDark.withOpacity(0.5), fontSize: tabFontSize)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: verticalGap),
            if (_tab == 0)
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        Text(averageRating.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.bold, fontSize: titleFontSize, color: kPrimaryColor)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) => Icon(Icons.star_rounded, color: averageRating >= i + 1 ? kSecondaryColor : kDark.withOpacity(0.2), size: starSize)),
                        ),
                        Text('${'common.basedOn'.tr()} $totalReviews ${'common.reviewsCount'.tr()}', style: TextStyle(fontSize: subtitleFontSize, color: kDark.withOpacity(0.5))),
                        Row(
                          children: [
                            // Rating breakdown
                            Expanded(
                              child: Column(
                                children: List.generate(5, (i) {
                                  final star = 5 - i;
                                  final percent = totalReviews > 0 ? (ratingCounts[i] / totalReviews) * 100 : 0.0;
                                  return Row(
                                    children: [
                                      SizedBox(width: 32, child: Text('${percent.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: reviewFontSize))),
                                      Expanded(
                                        child: Container(
                                          height: 8,
                                          margin: EdgeInsets.symmetric(horizontal: horizontalGap/2),
                                          decoration: BoxDecoration(color: kAccentColor.withOpacity(0.18), borderRadius: BorderRadius.circular(8)),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Container(
                                              height: 8,
                                              width: percent > 0 ? percent : 2,
                                              decoration: BoxDecoration(color: kPrimaryColor, borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: horizontalGap/2),
                                      Icon(Icons.star_rounded, color: kPrimaryColor, size: starSize * 0.7),
                                      Text('$star', style: TextStyle(fontWeight: FontWeight.bold, fontSize: reviewFontSize)),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: verticalGap),
                        // Add review form
                        if (_isLoggedIn && _hasPurchased && !_alreadyReviewed)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Add Your Review'.tr(), style: TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor, fontSize: titleFontSize)),
                              SizedBox(height: verticalGap/2),
                              Row(
                                children: List.generate(5, (i) => IconButton(
                                  icon: Icon(Icons.star_rounded, color: _userRating > i ? kSecondaryColor : kDark.withOpacity(0.2), size: starSize),
                                  onPressed: () => setState(() => _userRating = i + 1),
                                )),
                              ),
                              TextField(
                                minLines: 2,
                                maxLines: 4,
                                style: TextStyle(fontSize: inputFontSize),
                                decoration: InputDecoration(
                                  hintText: 'Write your review...'.tr(),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onChanged: (v) => _userComment = v,
                                enabled: !_submitting,
                              ),
                              SizedBox(height: verticalGap/2),
                              if (_error != null)
                                Text(_error!, style: TextStyle(color: Colors.red, fontSize: reviewFontSize)),
                              ElevatedButton(
                                onPressed: _submitting || _userRating == 0 || _userComment.trim().isEmpty ? null : _submitReview,
                                style: ElevatedButton.styleFrom(
                                  textStyle: TextStyle(fontSize: buttonFontSize, fontWeight: FontWeight.bold),
                                  padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 14, horizontal: isSmallScreen ? 16 : 24),
                                ),
                                child: _submitting ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text('Submit Review'.tr()),
                              ),
                            ],
                          )
                        else if (!_isLoggedIn)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: verticalGap/2),
                            child: Text('pleaseLoginToAddReview'.tr(), style: TextStyle(color: Colors.red, fontSize: reviewFontSize)),
                          )
                        else if (!_hasPurchased)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: verticalGap/2),
                            child: Text('You can only review products you have purchased and received.'.tr(), style: TextStyle(color: Colors.red, fontSize: reviewFontSize)),
                          )
                        else if (_alreadyReviewed)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: verticalGap/2),
                            child: Text('No reviews yet.'.tr(), style: TextStyle(color: Colors.red, fontSize: reviewFontSize)),
                          ),
                      ],
                    ),
            if (_tab == 1)
              _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _reviews.isEmpty
                      ? Center(child: Text('No reviews yet.'.tr(), style: TextStyle(color: kDark.withOpacity(0.5), fontSize: reviewFontSize)))
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _reviews.length,
                          separatorBuilder: (_, __) => Divider(height: verticalGap),
                          itemBuilder: (context, i) {
                            final r = _reviews[i];
                            return ListTile(
                              title: Text(r.customerName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: titleFontSize)),
                              subtitle: Text(r.comment, style: TextStyle(fontSize: reviewFontSize)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(5, (j) => Icon(Icons.star_rounded, color: r.rating > j ? kSecondaryColor : kDark.withOpacity(0.2), size: starSize * 0.8)),
                              ),
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Text('${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year}', style: TextStyle(fontSize: subtitleFontSize, color: kDark.withOpacity(0.5))),
                            );
                          },
                        ),
          ],
        ),
      ),
    );
  }
}
