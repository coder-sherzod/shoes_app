
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shoes_app/core/providers/cart_provider.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';
import 'package:shoes_app/core/providers/shoe_provider.dart';
import '../component/colors.dart';

class ProductDetailPage extends StatefulWidget {
  final String id;

  const ProductDetailPage({super.key, required this.id});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _selectedSize = 41; // Default size
  final List<int> _sizes = [38, 39, 40, 41, 42, 43, 44, 45];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShoeProvider>().fetchShoeById(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      appBar: AppBar(
        title: Text(localeProvider.translate('detail'), style: Theme.of(context).appBarTheme.titleTextStyle),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Consumer<ShoeProvider>(
            builder: (context, provider, child) {
              final isFav = provider.selectedShoe?.isFavorite ?? false;
              return IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : Colors.black,
                ),
                onPressed: () {
                  if (provider.selectedShoe != null) {
                    provider.toggleFavorite(provider.selectedShoe!.id);
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<ShoeProvider>(
        builder: (context, provider, child) {
          if (provider.status == ShoeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.selectedShoe == null) {
             return Center(child: Text(localeProvider.translate('product_not_found')));
          }
          final shoe = provider.selectedShoe!;

          return Column(
            children: [
              // 1. Katta Rasm (Asosiy) - Image.asset
              Expanded(
                flex: 4,
                child: Hero(
                  tag: shoe.id,
                  child: Image.asset(
                    shoe.imageUrl,
                    fit: BoxFit.contain, // To'liq ko'rinadi
                  ),
                ),
              ),

              // 2. Kichik Rasmlar (Galereya - 4 ta) - Image.asset
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 4, 
                  itemBuilder: (context, index) {
                    return Container(
                      width: 60,
                      margin: const EdgeInsets.only(right: 15),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Image.asset(
                        shoe.imageUrl, // Hozircha bir xil rasm
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 3. Ma'lumotlar Paneli (Oq fon)
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  padding: const EdgeInsets.fromLTRB(25, 30, 25, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nomi va Narxi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shoe.name,
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.1),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  shoe.category,
                                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "\$${shoe.price.toStringAsFixed(0)}",
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 25),
                      
                      // Size Selector
                      Text(localeProvider.translate('size'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _sizes.map((size) {
                            final isSelected = _selectedSize == size;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedSize = size;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 15),
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: isSelected ? Colors.transparent : Theme.of(context).dividerColor),
                                ),
                                child: Center(
                                  child: Text(
                                    size.toString(),
                                    style: TextStyle(
                                      color: isSelected 
                                          ? Theme.of(context).colorScheme.onPrimary 
                                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Description
                      Text(localeProvider.translate('description'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            shoe.description,
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
                          ),
                        ),
                      ),

                      // Add to Cart Button
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          onPressed: () {
                            context.read<CartProvider>().addToCart(shoe, _selectedSize);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${shoe.name} ${localeProvider.translate('added_to_cart')} (Size $_selectedSize)"),
                                backgroundColor: Colors.green,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                            context.pop(); // Qaytish
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               Icon(Icons.shopping_bag_outlined, color: Colors.white),
                              const SizedBox(width: 10),
                              Text(localeProvider.translate('add_to_cart'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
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
