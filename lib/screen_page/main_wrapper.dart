import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:shoes_app/core/providers/locale_provider.dart';
import 'package:shoes_app/core/providers/cart_provider.dart';
import 'package:shoes_app/core/providers/shoe_provider.dart';
import 'package:provider/provider.dart';


class MainWrapper extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  const MainWrapper({super.key, required this.navigationShell});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 20),
          child: GNav(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            color: Colors.grey, // Inactive icon color
            activeColor: Theme.of(context).colorScheme.onPrimary, // Text/Icon inside pill
            tabBackgroundColor: Theme.of(context).primaryColor, // Pill background
            gap: 8,
            padding: const EdgeInsets.all(16),
            onTabChange: (index) {
              widget.navigationShell.goBranch(
                index,
                initialLocation: index == widget.navigationShell.currentIndex,
              );
            },
            tabs: [
              GButton(
                icon: Icons.home_outlined,
                text: context.watch<LocaleProvider>().translate('home'),
              ),
              GButton(
                icon: Icons.shopping_bag_outlined,
                text: context.watch<LocaleProvider>().translate('cart'),
                leading: context.watch<CartProvider>().items.isNotEmpty 
                  ? Badge(
                      backgroundColor: Colors.red,
                      child: Icon(
                        Icons.shopping_bag_outlined, 
                        color: widget.navigationShell.currentIndex == 1 
                          ? Theme.of(context).colorScheme.onPrimary 
                          : Colors.grey
                      ),
                    )
                  : null,
              ),
              GButton(
                icon: Icons.favorite_border,
                text: context.watch<LocaleProvider>().translate('favorite'),
                leading: context.watch<ShoeProvider>().favoriteShoes.isNotEmpty
                  ? Badge(
                      backgroundColor: Colors.red,
                      child: Icon(
                        Icons.favorite_border,
                        color: widget.navigationShell.currentIndex == 2
                          ? Theme.of(context).colorScheme.onPrimary
                          : Colors.grey,
                      ),
                    )
                  : null,
              ),
              GButton(
                icon: Icons.search,
                text: context.watch<LocaleProvider>().translate('search'),
              ),
              GButton(
                icon: Icons.settings_outlined,
                text: context.watch<LocaleProvider>().translate('settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
