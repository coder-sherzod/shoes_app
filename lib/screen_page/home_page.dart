
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math; // Transform uchun

import 'package:shoes_app/core/providers/shoe_provider.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showCarousel = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ShoeProvider>().fetchShoes();
      
      // Fix for Hot Restart error: Delay carousel rendering slightly
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _showCarousel = true;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    // Kategoriya ro'yxati
    final categories = ["all", "running", "lifestyle", "jordan", "sneakers"];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Image.asset("assets/logo/logo-nike.png", height: 30, width: 60, color: Theme.of(context).iconTheme.color),
        centerTitle: true,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: Theme.of(context).iconTheme.color),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<ShoeProvider>(
        builder: (context, provider, child) {
          if (provider.status == ShoeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(child: Text(provider.errorMessage!));
          }

          // Asosiy ro'yxat (Carousel)
          final allShoes = provider.shoes;
          // Filtrlangan ro'yxat (Grid)
          final filteredShoes = provider.filteredShoes;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: CustomScrollView(
              slivers: [
                // Header Text
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      localeProvider.translate('new_collection'),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                
                // Categories (Dynamic)
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((category) {
                        final isSelected = provider.selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: GestureDetector(
                            onTap: () {
                               provider.setCategory(category);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.black : const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                localeProvider.translate(category),
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                
                const SliverPadding(padding: EdgeInsets.only(top: 20)),

                // Carousel (Main Collection)
                if (allShoes.isNotEmpty && _showCarousel)
                  SliverToBoxAdapter(
                    child: CarouselSlider(
                      items: allShoes.take(5).map((shoe) {
                        return Builder(
                          builder: (BuildContext context) {
                            return GestureDetector(
                              onTap: () => context.push('/product/${shoe.id}'),
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                margin: const EdgeInsets.symmetric(horizontal: 5.0),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(28),
                                  child: Stack(
                                    children: [
                                      // Background Decorative Text
                                      Positioned(
                                        top: -20,
                                        right: -20,
                                        child: Text(
                                          "NIKE",
                                          style: TextStyle(
                                            fontSize: 100,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.grey.withOpacity(0.05),
                                          ),
                                        ),
                                      ),
                                      // Content Row
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        child: Row(
                                          children: [
                                            // Text Info
                                            Expanded(
                                              flex: 3,
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.centerLeft,
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: const Text(
                                                      "NEW",
                                                      style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    shoe.name,
                                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    shoe.category,
                                                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    "\$${shoe.price.toStringAsFixed(0)}",
                                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ),
                                            // Shoe Image
                                            Expanded(
                                              flex: 4,
                                              child: _FloatingShoe(
                                                imageUrl: shoe.imageUrl,
                                                rotation: shoe.rotation,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                      options: CarouselOptions(
                        height: 200.0,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 4),
                        autoPlayAnimationDuration: const Duration(milliseconds: 1000),
                        autoPlayCurve: Curves.easeInOutBack,
                        enlargeCenterPage: true,
                        viewportFraction: 0.9,
                      ),
                    ),
                  ),

                const SliverPadding(padding: EdgeInsets.only(top: 20)),
                
                // Grid Title with Count
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          provider.selectedCategory == 'All' ? "Popular Shoes" : "${provider.selectedCategory} Shoes", 
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)
                        ),
                        Text(
                          "${filteredShoes.length} items", 
                          style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500)
                        ),
                      ],
                    ),
                  ),
                ),

                // Grid View (FILTERED + TRANSFORM)
                filteredShoes.isEmpty 
                ? SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(40), 
                        child: Text(localeProvider.translate('no_items_category'))
                      )
                    )
                  )
                : SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    childAspectRatio: 0.75, // Biroz kengroq
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final shoe = filteredShoes[index];
                      return GestureDetector(
                        onTap: () {
                          context.push('/product/${shoe.id}');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Rasm
                              Expanded(
                                flex: 3,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.secondaryContainer,
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                  ),
                                  child: Transform.rotate(
                                    angle: shoe.rotation, // Dynamic Rotation
                                    child: Image.asset(
                                      shoe.imageUrl,
                                      fit: BoxFit.contain, 
                                    ),
                                  ),
                                ),
                              ),
                              // Info
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            shoe.name,
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            shoe.category,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "\$${shoe.price.toStringAsFixed(0)}",
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              context.read<ShoeProvider>().toggleFavorite(shoe.id);
                                            },
                                            child: Icon(
                                              shoe.isFavorite ? Icons.favorite : Icons.favorite_border,
                                              color: shoe.isFavorite ? Colors.red : Colors.grey,
                                              size: 22,
                                            ),
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: filteredShoes.length,
                  ),
                ),
                
                const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FloatingShoe extends StatefulWidget {
  final String imageUrl;
  final double rotation;
  const _FloatingShoe({required this.imageUrl, required this.rotation});

  @override
  State<_FloatingShoe> createState() => _FloatingShoeState();
}

class _FloatingShoeState extends State<_FloatingShoe> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = math.sin(_controller.value * 2 * math.pi) * 10;
        return Transform.translate(
          offset: Offset(0, offset),
          child: Transform.rotate(
            angle: widget.rotation,
            child: Image.asset(
              widget.imageUrl,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }
}
