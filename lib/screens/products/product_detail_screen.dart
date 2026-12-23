import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/product_image.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _service = ProductService();
  late final Stream<Set<String>> _favStream = _service.favouriteIds();

  String _waNumber(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('0')) d = '92${d.substring(1)}';
    return d;
  }

  Future<void> _open(Uri uri) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the app on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ad Details'),
        actions: [
          StreamBuilder<Set<String>>(
            stream: _favStream,
            builder: (context, snap) {
              final isFav = (snap.data ?? <String>{}).contains(p.id);
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : null,
                ),
                onPressed: () => _service.toggleFavourite(p.id, isFav),
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ProductImage(base64: p.imageBase64, fit: BoxFit.contain),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.isSold)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('This item has been sold',
                        style: TextStyle(color: Colors.white)),
                  ),
                Text(p.title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  'Rs. ${p.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(label: Text(p.category)),
                    Chip(label: Text(p.condition)),
                    if (p.semester.isNotEmpty) Chip(label: Text(p.semester)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Description',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(p.description.isEmpty
                    ? 'No description provided.'
                    : p.description),
                const SizedBox(height: 20),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(p.sellerName.isEmpty
                          ? '?'
                          : p.sellerName[0].toUpperCase()),
                    ),
                    title: Text(p.sellerName),
                    subtitle: Text(
                      [p.sellerDepartment, p.university]
                          .where((s) => s.isNotEmpty)
                          .join('\n'),
                    ),
                    isThreeLine:
                        p.sellerDepartment.isNotEmpty && p.university.isNotEmpty,
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: p.isSold
                      ? null
                      : () => _open(Uri(scheme: 'tel', path: p.contactNumber)),
                  icon: const Icon(Icons.call),
                  label: const Text('Call'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A)),
                  onPressed: p.isSold
                      ? null
                      : () => _open(Uri.parse(
                          'https://wa.me/${_waNumber(p.contactNumber)}?text=${Uri.encodeComponent('Hi, I am interested in "${p.title}" on StudyLoop.')}')),
                  icon: const Icon(Icons.chat),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
