import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_search_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import '../theme/app_theme.dart';
import 'product_details_page.dart';

class SearchResultsPage extends StatefulWidget {
  final String query;
  const SearchResultsPage({required this.query, super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late Future<List<Product>> _futureResults;

  @override
  void initState() {
    super.initState();
    final productSearchService = ProductSearchService();
    _futureResults = productSearchService.searchProducts(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('search.resultsFor'.tr(namedArgs: {'query': widget.query})),
      ),
      body: FutureBuilder<List<Product>>(
        future: _futureResults,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final results = snapshot.data ?? [];
          if (results.isEmpty) {
            return const Center(child: Text('No products found.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final p = results[i];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsPage(productId: p.productId),
                      ),
                    );
                  },
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: p.imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Image.asset('assets/ROY.PNG', width: 56, height: 56, fit: BoxFit.cover),
                        errorWidget: (context, url, error) => Image.asset('assets/ROY.PNG', width: 56, height: 56, fit: BoxFit.cover),
                      ),
                    ),
                    title: Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              p.finalPrice.toStringAsFixed(0),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: kSecondaryColor, fontSize: 15),
                            ),
                            if (p.hasActiveDiscount && p.originalPrice != null && p.originalPrice != p.finalPrice) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${p.originalPrice?.toStringAsFixed(0)}',
                                style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: kDark.withOpacity(0.5),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 10),
                              if (p.discountPercentage != null)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: kSecondaryColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '-${p.discountPercentage!.toStringAsFixed(0)}%',
                                    style: const TextStyle(color: kWhite, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: kSecondaryColor, size: 16),
                            const SizedBox(width: 2),
                            Text(p.averageRating.toStringAsFixed(1), style: TextStyle(fontSize: 13)),
                            const SizedBox(width: 6),
                            Text('(${p.reviewCount})', style: TextStyle(fontSize: 12, color: kDark.withOpacity(0.5))),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18, color: kSecondaryColor),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
} 