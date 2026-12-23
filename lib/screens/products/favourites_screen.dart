import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/product_image.dart';
import 'product_detail_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _service = ProductService();
  late final Stream<List<Product>> _products = _service.allProducts();
  late final Stream<Set<String>> _favs = _service.favouriteIds();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Ads')),
      body: StreamBuilder<Set<String>>(
        stream: _favs,
        builder: (context, favSnap) {
          return StreamBuilder<List<Product>>(
            stream: _products,
            builder: (context, prodSnap) {
              if (prodSnap.hasError) {
                return Center(child: Text('Could not load.\n${prodSnap.error}'));
              }
              if (!prodSnap.hasData || !favSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final favIds = favSnap.data!;
              final list =
                  prodSnap.data!.where((p) => favIds.contains(p.id)).toList();
              if (list.isEmpty) {
                return const Center(
                  child: Text("No saved ads yet.\nTap the heart on an ad to save it.",
                      textAlign: TextAlign.center),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final p = list[i];
                  return Card(
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p)),
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: ProductImage(base64: p.imageBase64),
                        ),
                      ),
                      title: Text(p.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        'Rs. ${p.price.toStringAsFixed(0)}'
                        '${p.sellerDepartment.isEmpty ? '' : '\n${p.sellerDepartment}'}'
                        '${p.isSold ? '  (Sold)' : ''}',
                      ),
                      isThreeLine: p.sellerDepartment.isNotEmpty,
                      trailing: IconButton(
                        icon: const Icon(Icons.favorite, color: Colors.red),
                        onPressed: () => _service.toggleFavourite(p.id, true),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
