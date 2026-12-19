import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/app_store.dart';
import '../widgets/product_card.dart';

class ShopScreen extends ConsumerStatefulWidget {
  final String? initialCategory;
  final String? initialGender;
  final bool saleOnly;
  const ShopScreen({super.key, this.initialCategory, this.initialGender, this.saleOnly = false});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  String _query = '';
  String? _category;
  String? _gender;
  String _sort = 'Featured';

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _gender = widget.initialGender;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStoreProvider);
    var products = state.products.where((p) {
      if (widget.saleOnly && p.salePrice == null) return false;
      if (_category != null && p.category != _category) return false;
      if (_gender != null && p.gender != _gender && p.gender != 'Unisex') return false;
      if (_query.isNotEmpty &&
          !p.name.toLowerCase().contains(_query.toLowerCase()) &&
          !p.category.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    switch (_sort) {
      case 'Price: Low to High':
        products.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
      case 'Price: High to Low':
        products.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
      case 'Name':
        products.sort((a, b) => a.name.compareTo(b.name));
      default:
        products.sort((a, b) =>
            (b.featured ? 1 : 0).compareTo(a.featured ? 1 : 0));
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.saleOnly ? 'Sale' : (_category ?? 'Shop'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in state.categories) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ],
                const SizedBox(width: 16),
                for (final g in ['Men', 'Women']) ...[
                  ChoiceChip(
                    label: Text(g),
                    selected: _gender == g,
                    onSelected: (sel) => setState(() => _gender = sel ? g : null),
                  ),
                  const SizedBox(width: 8),
                ],
                DropdownButton<String>(
                  value: _sort,
                  underline: const SizedBox.shrink(),
                  items: const [
                    'Featured', 'Price: Low to High', 'Price: High to Low', 'Name'
                  ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _sort = v ?? 'Featured'),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const Center(child: Text('No products found.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.62,
                    ),
                    itemCount: products.length,
                    itemBuilder: (_, i) => ProductCard(product: products[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
