/*import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:awesome_bottom_bar/tab_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:e_commerce_2/utils/colors.dart';
//import '../screens/home/home_screen.dart';
//import '../screens/profile/profile_screen.dart';

class BottomNav extends StatefulWidget {
  final int initialIndex;

  const BottomNav({super.key, this.initialIndex = 0});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late int visit = widget.initialIndex;
  double height = 30;

  // Define items as a late variable so we can use translations
  late List<TabItem> items;

  /*List<Widget> pages = [
    HomeScreen(),
    HomeScreen(),
    HomeScreen(),
    ProfileScreen(),
  ];*/

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild the items list when dependencies change (e.g. locale changes)
    items = [
      TabItem(icon: CupertinoIcons.home, title: "Shop"),
      TabItem(icon: CupertinoIcons.heart_fill, title: "Saved"),
      TabItem(icon: CupertinoIcons.cart, title: "Bag"),
      TabItem(icon: CupertinoIcons.person, title: "Profile"),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[visit],
      bottomNavigationBar: BottomBarDefault(
        items: items,
        backgroundColor: AppColors.primary,
        color: Colors.grey,
        indexSelected: visit,
        colorSelected: Colors.purple,
        onTap: (int index) {
          setState(() {
            visit = index;
          });
        },
      ),
    );
  }
}*/
