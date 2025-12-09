// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;

import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductsProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShoppeX'),
        actions: [
          Consumer<CartProvider>(
            builder: (ctx, cart, child) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: badges.Badge(
                badgeContent: Text(
                  cart.totalQuantity.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                showBadge: cart.totalQuantity > 0,
                badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red),
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () {
                    // Optional: navigate to cart if needed
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<ProductsProvider>(
        builder: (ctx, productsData, _) {
          if (productsData.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (productsData.error.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(productsData.error),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => productsData.refreshProducts(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final categories = ['All', ...productsData.categories];
          final products = _selectedCategory == 'All'
              ? productsData.products
              : productsData.getProductsByCategory(_selectedCategory);

          return Column(
            children: [
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (ctx, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(categories[i]),
                      selected: _selectedCategory == categories[i],
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedCategory = categories[i]);
                        }
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? const Center(child: Text('No products in this category'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.7,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: products.length,
                        itemBuilder: (ctx, i) => ProductCard(
                          product: products[i],
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: products[i]),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
