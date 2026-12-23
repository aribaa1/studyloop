import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _service = ProductService();
  late final Stream<List<Product>> _productsStream = _service.allProducts();
  late final Stream<Set<String>> _favStream = _service.favouriteIds();
  final _searchController = TextEditingController();

  String _search = '';
  String _category = 'All';
  String _sort = 'Newest';
  double _maxPrice = 0; // 0 means any price
  String _department = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _apply(List<Product> all) {
    var list = all.where((p) => !p.isSold).toList();
    if (_category != 'All') {
      list = list.where((p) => p.category == _category).toList();
    }
    if (_department != 'All') {
      list = list.where((p) => p.sellerDepartment == _department).toList();
    }
    if (_maxPrice > 0) {
      list = list.where((p) => p.price <= _maxPrice).toList();
    }
    if (_search.isNotEmpty) {
      list = list.where((p) {
        final text =
            '${p.title} ${p.description} ${p.semester}'.toLowerCase();
        return text.contains(_search);
      }).toList();
    }
    if (_sort == 'Price: Low to High') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sort == 'Price: High to Low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  Widget _dropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.loop, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Text('StudyLoop', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search books, notes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final c in ['All', 'Books', 'Notes'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _productsStream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Could not load ads.\n${snap.error}',
                          textAlign: TextAlign.center),
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = snap.data!;
                final departments = <String>{
                  for (final p in all)
                    if (p.sellerDepartment.isNotEmpty) p.sellerDepartment
                }.toList()
                  ..sort();
                final dept =
                    departments.contains(_department) ? _department : 'All';
                final products = _apply(all);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _dropdown<String>(
                              value: _sort,
                              items: const [
                                DropdownMenuItem(
                                    value: 'Newest', child: Text('Newest')),
                                DropdownMenuItem(
                                    value: 'Price: Low to High',
                                    child: Text('Price: Low to High')),
                                DropdownMenuItem(
                                    value: 'Price: High to Low',
                                    child: Text('Price: High to Low')),
                              ],
                              onChanged: (v) =>
                                  setState(() => _sort = v ?? 'Newest'),
                            ),
                            _dropdown<double>(
                              value: _maxPrice,
                              items: const [
                                DropdownMenuItem(
                                    value: 0, child: Text('Any price')),
                                DropdownMenuItem(
                                    value: 500, child: Text('Under Rs. 500')),
                                DropdownMenuItem(
                                    value: 1000,
                                    child: Text('Under Rs. 1000')),
                                DropdownMenuItem(
                                    value: 2000,
                                    child: Text('Under Rs. 2000')),
                                DropdownMenuItem(
                                    value: 5000,
                                    child: Text('Under Rs. 5000')),
                              ],
                              onChanged: (v) =>
                                  setState(() => _maxPrice = v ?? 0),
                            ),
                            _dropdown<String>(
                              value: dept,
                              items: [
                                const DropdownMenuItem(
                                    value: 'All', child: Text('All departments')),
                                for (final d in departments)
                                  DropdownMenuItem(value: d, child: Text(d)),
                              ],
                              onChanged: (v) =>
                                  setState(() => _department = v ?? 'All'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: products.isEmpty
                          ? const Center(
                              child: Text('No ads found.\nTry changing the filters or post one!',
                                  textAlign: TextAlign.center))
                          : StreamBuilder<Set<String>>(
                              stream: _favStream,
                              builder: (context, favSnap) {
                                final favs = favSnap.data ?? <String>{};
                                return GridView.builder(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 4, 12, 90),
                                  gridDelegate:
                                      const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 220,
                                    childAspectRatio: 0.72,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                  ),
                                  itemCount: products.length,
                                  itemBuilder: (context, i) {
                                    final p = products[i];
                                    final isFav = favs.contains(p.id);
                                    return ProductCard(
                                      product: p,
                                      isFav: isFav,
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ProductDetailScreen(product: p),
                                        ),
                                      ),
                                      onFavTap: () =>
                                          _service.toggleFavourite(p.id, isFav),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
