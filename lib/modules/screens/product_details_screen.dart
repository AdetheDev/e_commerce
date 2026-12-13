import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/utils/colors.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_screen_controller.dart';
import 'package:e_commerce_2/modules/home/controllers/home_screen_controller.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // product is passed from the home screen: Get.toNamed(Routes.productDetails, arguments: product)
    final Products? product = Get.arguments;
    final RxInt quantity = 1.obs;

    final double price = product?.price?.toDouble() ?? 9.99;
    final double discount = product?.discountPercentage?.toDouble() ?? 10;
    final double salePrice = price - (price * discount / 100);
    final List<String> images = product?.images ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Details',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 280,
              width: double.infinity,
              color: AppColors.thumbPink,
              child: images.isEmpty
                  ? const Icon(Icons.image_outlined, size: 60, color: AppColors.primary)
                  : PageView.builder(
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        return Image.network(images[index], fit: BoxFit.contain);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${product?.brand ?? 'Essence'} · ${product?.category ?? 'beauty'}'.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                      color: AppColors.subtitle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product?.title ?? 'Essence Mascara Lash Princess',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: product?.rating?.toDouble() ?? 2.6,
                        itemBuilder: (context, index) =>
                            const Icon(Icons.star, color: AppColors.accent),
                        itemCount: 5,
                        itemSize: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${product?.rating ?? 2.6} · ${product?.reviews?.length ?? 3} reviews',
                        style: const TextStyle(color: AppColors.subtitle, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '\$${salePrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              '\$${price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.subtitle,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.sale,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '-${discount.round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${product?.stock ?? 99} in stock',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product?.description ??
                        'The Essence Mascara Lash Princess is a popular mascara known for its volumizing and lengthening effects.',
                    style: const TextStyle(color: AppColors.subtitle, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Shipping', product?.shippingInformation ?? 'Ships in 3-5 business days'),
                  _buildInfoRow('Warranty', product?.warrantyInformation ?? '1 week warranty'),
                  _buildInfoRow('Returns', product?.returnPolicy ?? 'No return policy'),
                  const SizedBox(height: 12),
                  const Text(
                    'Reviews',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (product?.reviews == null || product!.reviews!.isEmpty)
                    const Text('No reviews yet', style: TextStyle(color: AppColors.subtitle))
                  else
                    for (final review in product.reviews!)
                      _buildReview(review),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.cardBorder),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Obx(() => Row(
                  children: [
                    _buildQuantityButton(
                      Icons.remove,
                      // greyed out at 1, the lowest quantity
                      enabled: quantity.value > 1,
                      onTap: () => quantity.value--,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${quantity.value}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    _buildQuantityButton(
                      Icons.add,
                      onTap: () => quantity.value++,
                    ),
                  ],
                )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      if (product == null) return;
                      Get.find<CartScreenController>().addToCart(product, quantity: quantity.value);
                      Get.back();                                   // close the details page
                      Get.find<HomeScreenController>().changeTab(1); // 1 = Cart tab
                    },
                    icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                    label: const Text(
                      'Add to cart',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityButton(IconData icon, {required VoidCallback onTap, bool enabled = true}) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.primary : AppColors.cardBorder,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.subtitle)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReview(Reviews review) {
    final name = review.reviewerName ?? 'Customer';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.cardBorder,
            child: Text(
              name[0],
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                    Text(
                      '${review.rating ?? 0} / 5',
                      style: const TextStyle(fontSize: 12, color: AppColors.subtitle),
                    ),
                  ],
                ),
                if (review.comment != null)
                  Text(review.comment!, style: const TextStyle(color: AppColors.subtitle)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
