import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';

import 'package:e_commerce_2/modules/home/controllers/product_category_controllers.dart';
import 'package:e_commerce_2/modules/home/controllers/product_list_controller.dart';
import 'package:e_commerce_2/modules/home/models/product_category.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';
import 'package:e_commerce_2/widgets/custom_textfield.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';
import 'package:e_commerce_2/modules/home/controllers/home_screen_controller.dart';
import 'package:e_commerce_2/modules/screens/profile_screen.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';
import 'package:e_commerce_2/modules/screens/order/orders_screen.dart';
import 'package:e_commerce_2/routes/app_routes.dart';

List<TabItem> _navItems(int cartCount) => [
  const TabItem(icon: Icons.storefront_outlined, title: 'Shop'),
  TabItem(
    icon: Icons.shopping_cart_outlined,
    title: 'Cart',
    // count = the badge the bar draws on the icon's top-right corner.
    // null when the cart is empty, so no badge is shown.
    count: cartCount == 0 ? null : _cartBadge(cartCount),
  ),
  const TabItem(icon: Icons.receipt_long_outlined, title: 'Orders'),
  const TabItem(icon: Icons.person_outline, title: 'Profile'),
];

// Small red circle with the number in the middle (18 px, the size the bar expects).
Widget _cartBadge(int count) {
  return Container(
    width: 18,
    height: 18,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.danger,
      shape: BoxShape.circle,
    ),
    child: Text(
      count > 9 ? '9+' : '$count',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Products? product = Get.arguments;

  final UserController _userController = Get.put(UserController());
  final ProductListController _productListController = Get.put(ProductListController());
  final CategoryController _categoryController = Get.put(CategoryController());
  final HomeScreenController controller = Get.put(HomeScreenController());
  final CartScreenController _cartController = Get.find<CartScreenController>();
  late final double price = product?.price?.toDouble() ?? 9.99;
  var searchController = TextEditingController();

  @override
  void initState() {
    _userController.getUserProfile(useLocal: true);
    _categoryController.getCategories();
    _productListController.getAllProducts();
    super.initState();
  }

  Future<void> getUser() async {
    LocalStorageHelper storageHelper = LocalStorageHelper();
    var tempUser = await storageHelper.getUser();
  }

  void refreshEverything() {
    _categoryController.getCategories();
    _productListController.getAllProducts();
  }

  Widget _buildHomeTab(ProfileResponse? currentUser) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        buildHeader(currentUser),
        Obx(
              () => Column(
            children: [
              if (_categoryController.isLoading.value)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      SpinKitCircle(
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              if (!_categoryController.isLoading.value)
                SizedBox(
                  height: 60.0,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categoryController.productCategories.length,
                    itemBuilder: (BuildContext context, int index) {
                      ProductCategory category =
                      _categoryController.productCategories[index];
                      return categoryPillWidget(category);
                    },
                  ),
                ),
              SizedBox(
                height: 500,
                child: RefreshIndicator(
                  onRefresh: () async => refreshEverything(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Skeletonizer(
                        enabled: _productListController.isLoading.value,
                        child: GridView.builder(
                          shrinkWrap: true,
                          primary: false,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 15.0,
                            crossAxisSpacing: 15.0,
                            childAspectRatio: 0.60,
                          ),
                          itemCount: _productListController.isLoading.value
                              ? 4
                              : _productListController.products.length,
                          itemBuilder: (BuildContext context, int index) {
                            if (_productListController.isLoading.value) {
                              return productItemWidget();
                            }

                            var product = _productListController.products[index];
                            return GestureDetector(
                              onTap: () => Get.toNamed(Routes.productDetails, arguments: product),
                              child: productItemWidget(product: product),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      var currentUser = _userController.currentUser.value;
      final List<Widget> pages = [
        SingleChildScrollView(child: _buildHomeTab(currentUser)),
        const CartScreen(),
        OrdersScreen(),
        const ProfileScreen(), //links the onTap button in home_screen to route to profile screen and display its contents
      ];
      return Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: BottomBarDefault(
          // Reading items.length inside this Obx makes the bar rebuild
          // (and the badge update) whenever a product is added or removed.
          items: _navItems(_cartController.items.length),
          backgroundColor: Colors.white,
          color: AppColors.text,
          colorSelected: AppColors.inkDark,
          indexSelected: controller.currentIndex.value,
          onTap: controller.changeTab,
        ),
      );
    });
  }

  Container productItemWidget({Products? product}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.all(10),
            height: 150,
            decoration: BoxDecoration(
                color: AppColors.productBg,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                image:product?.thumbnail == null
                    ? null
                    : DecorationImage(
                        image: NetworkImage(product!.thumbnail!),
                        fit: BoxFit.cover,
                ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '-20%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.title ?? "Essence Mascara Lash Princess",
                  style: TextStyle(fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins-Regular'
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product?.category ?? "ESSENCE",
                      style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Poppins-Regular',
                          fontWeight: FontWeight.w500,
                          color: AppColors.subtitle,
                      ),
                    ),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: product?.rating?.toDouble() ?? 3.0,
                          itemBuilder: (context, index) =>
                              Icon(Icons.star, color: Colors.amber),
                          itemCount: 1,
                          itemSize: 12.0,
                        ),
                        SizedBox(width:5),
                        Text("3.0",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height:15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "\$${product?.price}",
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),SizedBox(width:5),
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.subtitle,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.add_circle_rounded,
                    color: AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container buildHeader(ProfileResponse? currentUser) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 40, 20, 20),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hi, ${currentUser?.firstName}",
            style: TextStyle(color: AppColors.text),
          ),
          Text(
            "Find something you love",
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w600,
              fontSize: 25,
            ),
          ),
          SizedBox(height: 18),
          CustomTextField(
            controller: searchController,
            backgroundColor: AppColors.lightBackground,
            hintColor: AppColors.inkDark,
            prefixIcon: CupertinoIcons.search,
            prefixIconColor: AppColors.inkDark,
            borderRadius: 20,
            hintText: "Search products",
          ),
        ],
      ),
    );
  }

  Padding categoryPillWidget(ProductCategory category) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3.0),
      child: Obx(
            () => InkWell(
          onTap: () {
            _categoryController.selectedCategoryName(category.name);
          },
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                color:
                _categoryController.selectedCategoryName.value ==
                    category.name!
                    ? AppColors.primary
                    : Colors.transparent,
                border: Border.all(
                  color:
                  category.name! ==
                      _categoryController.selectedCategoryName.value
                      ? AppColors.primary
                      : Colors.transparent,
                  width: 0.8,
                ),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6.0,
                  horizontal: 18,
                ),
                child: Text(
                  category.name!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color:
                    category.name! ==
                        _categoryController.selectedCategoryName.value
                        ? Colors.white
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
