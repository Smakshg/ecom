import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> products;

  Future<List<Product>> fetchProducts() async {
    final res = await http.get(Uri.parse('https://fakestoreapi.com/products'));
    final data = json.decode(res.body);
    return (data as List).map((e) => Product.fromJson(e)).toList();
  }

  @override
  void initState() {
    products = fetchProducts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Demo'),
        actions: [
          Semantics(
            label: 'Go to cart. ${cart.cartItems.length} items',
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  tooltip: 'Go to cart',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CartScreen()),
                    );
                  },
                ),
                if (cart.cartItems.isNotEmpty)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.red,
                      child: Text(
                        '${cart.cartItems.length}',
                        style: const TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = constraints.maxWidth < 600 ? 2 : 4;
              double childAspectRatio = constraints.maxWidth < 600 ? 0.65 : 0.75;
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 24,
                  crossAxisSpacing: 24,
                  childAspectRatio: childAspectRatio,
                ),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final product = snapshot.data![index];
                  final cartItem = cart.cartItems[product.id];

                  return Semantics(
                    label: 'Product: ${product.title}, price \$${product.price}',
                    child: Card(
                      elevation: 6,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Hero(
                                  tag: product.id,
                                  child: Image.network(
                                    product.image,
                                    fit: BoxFit.contain,
                                    semanticLabel: product.title,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.teal.shade700,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) => ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                                child: cartItem == null
                                    ? SizedBox(
                                        key: const ValueKey('add_button'),
                                        width: double.infinity,
                                        height: 40,
                                        child: TextButton.icon(
                                          icon: const Icon(Icons.add_shopping_cart),
                                          label: const Text('Add to Cart'),
                                          style: TextButton.styleFrom(
                                            backgroundColor: Colors.teal,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12)),
                                          ),
                                          onPressed: () {
                                            cart.addToCart(product);
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                              content: Text('${product.title} added to cart'),
                                              duration: const Duration(seconds: 1),
                                            ));
                                          },
                                        ),
                                      )
                                    : Row(
                                        key: ValueKey('quantity_controls_${product.id}'),
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          IconButton(
                                            onPressed: () => cart.removeFromCart(product.id),
                                            icon: const Icon(Icons.remove_circle_outline),
                                            color: Colors.redAccent,
                                            tooltip: 'Decrease quantity',
                                          ),
                                          Text(
                                            '${cartItem.quantity}',
                                            style: const TextStyle(
                                                fontSize: 16, fontWeight: FontWeight.bold),
                                          ),
                                          IconButton(
                                            onPressed: () => cart.addToCart(product),
                                            icon: const Icon(Icons.add_circle_outline),
                                            color: Colors.green,
                                            tooltip: 'Increase quantity',
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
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
