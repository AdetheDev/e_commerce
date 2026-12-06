import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:e_commerce_2/modules/home/controllers/product_category_controllers.dart';
import 'package:e_commerce_2/modules/home/controllers/product_list_controller.dart';
import 'package:e_commerce_2/modules/home/models/product_category.dart';
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/modules/auth/signin/controllers/user_controller.dart';
import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';
import 'package:e_commerce_2/widgets/custom_textfield.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/utils/helpers/local_storage_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserController _userController = Get.put(UserController());
  var searchController = TextEditingController();

  ProductListController _productListController = Get.put(
    ProductListController(),
  );

  CategoryController _categoryController = Get.put(CategoryController());

  @override
  void initState() {
    _userController.getUserProfile(useLocal: true);
    _categoryController.getCategories();
    _productListController.getAllProducts();
    super.initState();
  }

  getUser() async {
    LocalStorageHelper storageHelper = LocalStorageHelper();
    var tempUser = await storageHelper.getUser();
  }

  refreshEverything() {
    _categoryController.getCategories();
    _productListController.getAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    var currentUser = _userController.currentUser.value;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          buildHeader(currentUser),
          Obx(
                () => Column(
              children: [
                Column(
                  children: [
                    if (_categoryController.isLoading.value)
                      Row(
                        children: [
                          SpinKitCircle(
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ],
                      ),

                    if (!_categoryController.isLoading.value)
                      Container(
                        height: 60.0,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemCount:
                          _categoryController.productCategories.length,
                          itemBuilder: (BuildContext context, int index) {
                            ProductCategory category =
                            _categoryController.productCategories[index];

                            return CategoryPillWidget(category);
                          },
                        ),
                      ),
                    Container(
                      height: 500,
                      child: RefreshIndicator(
                        onRefresh: () => refreshEverything(),
                        child: SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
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
                                itemCount:
                                _productListController.isLoading.value
                                    ? 4
                                    : _productListController.products.length,
                                itemBuilder: (BuildContext context, int index) {
                                  if (_productListController.isLoading.value) {
                                    return productItemWidget();
                                  }

                                  var product =
                                  _productListController.products[index];

                                  return productItemWidget(product: product);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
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
            height: 180,
            decoration: BoxDecoration(
                color: AppColors.productBg,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                image:product?.thumbnail == null ? null : DecorationImage(image: NetworkImage(product!.thumbnail!))
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.category ?? "ESSENCE",
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.productCategoryColor,
                  ),
                ),
                Text(
                  product?.title ?? "Essence Mascara Lash Princess",
                  style: TextStyle(fontSize: 14),
                ),
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: product?.rating?.toDouble() ?? 3.0,
                      itemBuilder: (context, index) =>
                          Icon(Icons.star, color: Colors.amber),
                      itemCount: 5,
                      itemSize: 12.0,
                    ),
                    Text("3.0"),
                  ],
                ),
                Text(
                  "\$${product?.price}",
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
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
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hello, ${currentUser?.firstName}",
            style: TextStyle(color: Colors.white),
          ),
          Text(
            "Find Your next favourite",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 25,
            ),
          ),
          SizedBox(height: 18),
          CustomTextField(
            controller: searchController,
            backgroundColor: AppColors.primary,
            hintColor: Colors.white,
            prefixIcon: CupertinoIcons.search,
            prefixIconColor: Colors.white,
            borderRadius: 20,
            hintText: "Search mascara, serums, perfume...",
          ),
        ],
      ),
    );
  }

  Padding CategoryPillWidget(ProductCategory category) {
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
