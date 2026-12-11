# ShopEase — Making the Static Screens Work

**Goal:** turn the six static screens (product details, cart, checkout, order placed, my orders, order details) into working screens. Each gets its own controller file and, where it has a route, its own binding, following the pattern already used by `signin/`, `signup/`, `forgot_password/` and your new `screens/cart/` folder.

**Written against:** the working copy on 10 Dec 2026, after commit `27991a8`, including your uncommitted `screens/cart/` folder.

> **Update (10 Dec 2026, CL-036):** the code was reverted to before the `screens/cart/` folder existed. Section 2 describes that folder, which is now only in `git stash@{0}`. Start from step 1 and create the folder as shown in 1.1.

**This guide changes no code.** Every snippet is a sample for you to type or adapt. After each step, log it in `docs/project_log/content.js` and rebuild the Word file.

---

## 0. Before you start

1. **Fix the data problems first.** A dynamic screen is only as good as the data it gets:
   - ISS-45 / ISS-49: finish the Home controller fix (assign `response`, one call each, `isLoading(false)` in `finally`). Product details and the cart start from the products Home loads.
   - ISS-46 / ISS-47: the profile must load (remove the fake `body` getter, and give the token to `ApiClient`). Checkout pre-fills the address from it.
2. **Commit** what you have, then branch:
   ```
   git add -A
   git commit -m "Cart folder and home controller fixes"
   git checkout -b feature/dynamic-screens
   ```
3. Do the steps **in order**. Each one leaves the app compiling and runnable.

---

## 1. The pattern

### 1.1 Folder layout

Each feature gets a folder under `lib/modules/screens/` with its screen, controller and binding, like `forgot_password/` and `cart/` already have:

```
lib/modules/screens/
├── cart/
│   ├── cart_screen.dart
│   ├── cart_controller.dart          ← rename of cart_screen_controller.dart (step 2)
│   └── models/cart_item.dart         ← NEW (step 1)
├── product_details/
│   ├── product_details_screen.dart   ← moved here
│   ├── product_details_controller.dart  ← NEW
│   └── product_details_binding.dart  ← NEW
├── checkout/
│   ├── checkout_screen.dart          ← moved here
│   ├── checkout_controller.dart      ← NEW
│   └── checkout_binding.dart         ← NEW
├── orders/
│   ├── orders_screen.dart            ← moved here
│   ├── orders_controller.dart        ← NEW
│   ├── order_details_screen.dart     ← moved here
│   ├── order_success_screen.dart     ← moved here
│   └── models/order.dart             ← NEW
└── profile_screen.dart
lib/data/repository/
└── order_repository.dart             ← NEW
```

Moving a file breaks its imports. Android Studio fixes them if you **drag the file in the Project panel** (Refactor → Move) instead of moving it in Explorer.

### 1.2 Two kinds of controller

This is the most important decision in the guide.

| Kind | Lives | Registered in | Used for |
|---|---|---|---|
| **App-wide** | From app start until the app closes | `main.dart`, `Get.put(..., permanent: true)` or `Get.lazyPut(..., fenix: true)` | Data that several screens share: the **cart** (home, product details, cart tab, checkout, badge) and the **orders** list (checkout adds, Orders tab shows). |
| **Per screen** | Created when the route opens, deleted when it closes | The route's **binding** in `app_pages.dart` | State only that screen needs: the quantity picker on product details, the checkout form. |

**Why it matters for the tabs:** `CartScreen` and `OrdersScreen` are shown as **tabs** inside `HomeScreen` (`pages: [..., const CartScreen(), const OrdersScreen(), ...]`). They are built directly, not opened through a route, so **their bindings never run**. Their controllers must already be registered before Home is shown. That is why they belong in `main.dart`.

### 1.3 How a screen reads its controller

Use `GetView<XController>`, as `SigninScreen` and your new `CartScreen` do. `controller` is then available everywhere in the screen. Wrap only the parts that change in `Obx(() => ...)`.

```dart
class CartScreen extends GetView<CartController> {
  const CartScreen({super.key});
  // controller.items, controller.total, ...
}
```

### 1.4 Where the data comes from

DummyJSON can **read** products and users, but anything you **write** (add to cart, place order) is only simulated and not saved on its server. So the cart and orders are saved **on the phone**, in shared_preferences through `PreferencesHelper`, which already has a `cartKey`.

| Screen | Data | Source | Controller (kind) |
|---|---|---|---|
| Product details | One product | `Get.arguments` from Home (already works) | `ProductDetailsController` (per screen) |
| Cart | Cart items, totals | `PreferencesHelper` (cart key) | `CartController` (app-wide) |
| Checkout | Address, payment, items | `UserController.currentUser` + `CartController` | `CheckoutController` (per screen) |
| Order placed | The new order | `Get.arguments` from checkout | none, reads the argument |
| My orders | All orders | `PreferencesHelper` (new orders key) through `OrderRepository` | `OrdersController` (app-wide) |
| Order details | One order | `Get.arguments` from the orders list | none, reads the argument |
| Profile | Name, email, avatar | `UserController.currentUser` | `UserController` (already app-wide) |

---

## 2. Your current cart controller — what to change and why

You already turned `CartScreen` into a `GetView<CartScreenController>` with working `+` / `−` buttons. That is the right idea. Four problems need fixing before building on it:

| Problem | Where | What happens | Fix |
|---|---|---|---|
| **One `count` for every row** | `cart_screen_controller.dart:10`, used in `_buildCartItem` | All three rows read the same `count`, so tapping `+` on one row changes the number on **all** rows. | Quantity belongs to each **item** (step 3). |
| **Registered three times** | `main.dart` (`Get.put`, permanent), `home_screen.dart` (`Get.put` again), `cart_screen_binding.dart` (`lazyPut`) | `Get.put` of a type that already exists is ignored, so this happens to work, but it is confusing and the binding never runs for the tab anyway. | Register it **once**, in `main.dart`. Delete the `Get.put` line in `home_screen.dart`. Keep the binding only if you also open `/cart` as a route; it can then be empty or just call `Get.find`. |
| **Leftover fields** | `category`, `amountController`, `selectedCategory`; import of `categories.dart` | Copied from another project; the cart does not use categories or an amount box. | Remove them. |
| **Name** | `CartScreenController` | Several screens will use it, not just the cart screen. | Rename to `CartController` (Refactor → Rename, so every use updates). |

`lib/utils/categories.dart` (`kCategories`, `categoryEmojiWidget`) is not used yet. Home already gets the category list from the API. If you want an emoji per category pill, call `categoryEmojiWidget(category.name)` in `categoryPillWidget`. The names in `kCategories` match DummyJSON's `name` field (for example "Home Decoration"), so it works.

---

## 3. Step 1 — The cart item model

`lib/modules/screens/cart/models/cart_item.dart` (NEW). Store only what the cart needs, not the whole product with its reviews:

```dart
import 'package:e_commerce_2/modules/home/models/product_list_response.dart';

class CartItem {
  CartItem({
    required this.productId,
    required this.title,
    required this.price,
    this.brand,
    this.thumbnail,
    this.discountPercentage = 0,
    this.quantity = 1,
  });

  final int productId;
  final String title;
  final double price;
  final String? brand;
  final String? thumbnail;
  final double discountPercentage;
  int quantity;

  double get lineTotal => price * quantity;
  double get lineDiscount => lineTotal * discountPercentage / 100;

  factory CartItem.fromProduct(Products p, {int quantity = 1}) => CartItem(
        productId: p.id!.toInt(),
        title: p.title ?? '',
        price: (p.price ?? 0).toDouble(),
        brand: p.brand,
        thumbnail: p.thumbnail,
        discountPercentage: (p.discountPercentage ?? 0).toDouble(),
        quantity: quantity,
      );

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as int,
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        brand: json['brand'] as String?,
        thumbnail: json['thumbnail'] as String?,
        discountPercentage: (json['discountPercentage'] as num? ?? 0).toDouble(),
        quantity: json['quantity'] as int,
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'title': title,
        'price': price,
        'brand': brand,
        'thumbnail': thumbnail,
        'discountPercentage': discountPercentage,
        'quantity': quantity,
      };
}
```

`toJson` / `fromJson` are what let the cart be saved as text in shared_preferences and read back after the app restarts.

---

## 4. Step 2 — CartController (app-wide)

`lib/modules/screens/cart/cart_controller.dart` (rename of `cart_screen_controller.dart`):

```dart
import 'package:get/get.dart';

import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/utils/helpers/shared_preferences_helper.dart';
import 'models/cart_item.dart';

class CartController extends GetxController {
  CartController({PreferencesHelper? prefs})
      : _prefs = prefs ?? Get.find<PreferencesHelper>();

  final PreferencesHelper _prefs;
  final RxList<CartItem> items = <CartItem>[].obs;

  static const double shippingFee = 4.99;
  static const double freeShippingFrom = 50;

  // ---- totals (read inside Obx, so they update by themselves)
  int get count => items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => items.fold(0.0, (sum, i) => sum + i.lineTotal);
  double get discount => items.fold(0.0, (sum, i) => sum + i.lineDiscount);
  double get shipping =>
      items.isEmpty || subtotal - discount >= freeShippingFrom ? 0 : shippingFee;
  double get total => subtotal - discount + shipping;

  @override
  void onInit() {
    super.onInit();
    items.assignAll(_prefs.readCart().map(CartItem.fromJson));   // restore saved cart
    ever<List<CartItem>>(items, (_) => _save());                 // save on every change
  }

  void add(Products product, {int quantity = 1}) {
    final i = items.indexWhere((c) => c.productId == product.id);
    if (i == -1) {
      items.add(CartItem.fromProduct(product, quantity: quantity));
    } else {
      items[i].quantity += quantity;
      items.refresh();
    }
  }

  void increase(int productId) {
    final i = items.indexWhere((c) => c.productId == productId);
    if (i == -1) return;
    items[i].quantity++;
    items.refresh();
  }

  void decrease(int productId) {
    final i = items.indexWhere((c) => c.productId == productId);
    if (i == -1) return;
    if (items[i].quantity > 1) {
      items[i].quantity--;
      items.refresh();
    } else {
      items.removeAt(i);
    }
  }

  void remove(int productId) => items.removeWhere((c) => c.productId == productId);
  void clear() => items.clear();

  Future<void> _save() => _prefs.saveCart(items.map((c) => c.toJson()).toList());
}
```

**Why `items.refresh()`:** changing `quantity` changes a field *inside* an item. The list itself (which items, in which order) stays the same, so GetX does not notice. `refresh()` tells every `Obx`, and the `ever` save, that something changed.

**Why `ever`:** it runs `_save()` after **every** change to the list. You never have to remember to save.

**Register it once**, in `main.dart`, after `PreferencesHelper`:

```dart
Get.put<CartController>(CartController(), permanent: true);
```

Delete the `Get.put(CartScreenController())` line in `home_screen.dart`, and the `lazyPut` in `cart_screen_binding.dart`.

---

## 5. Step 3 — Cart screen reads the controller

In `cart_screen.dart`, replace the three fixed `_buildCartItem(...)` calls and the fixed totals.

**List of items**, with an empty state:

```dart
Obx(() {
  if (controller.items.isEmpty) {
    return _buildEmptyCart();          // icon + "Your cart is empty" + "Start shopping" button
  }
  return ListView.separated(
    padding: const EdgeInsets.all(16),
    itemCount: controller.items.length,
    separatorBuilder: (_, __) => const SizedBox(height: 12),
    itemBuilder: (_, index) => _buildCartItem(controller.items[index]),
  );
}),
```

**`_buildCartItem` takes a `CartItem`** instead of separate `title`, `price` and `quantity` values:

- Image: `Image.network(item.thumbnail!, fit: BoxFit.cover)` when `thumbnail` is not null. Otherwise keep the coloured box.
- Brand and title: `item.brand`, `item.title`.
- Price: `'\$${item.price.toStringAsFixed(2)}'`.
- `−` button: `onPressed: () => controller.decrease(item.productId)`.
- Number: `Text('${item.quantity}')`. It needs no `Obx` of its own, because the whole list is already inside one.
- `+` button: `onPressed: () => controller.increase(item.productId)`.
- Bin icon (optional): `controller.remove(item.productId)`.

**Title** `My Cart (4)` becomes `Obx(() => Text('My Cart (${controller.count})'))`.

**Summary panel:**

```dart
Obx(() => Column(children: [
  _buildSummaryRow('Subtotal', _money(controller.subtotal)),
  _buildSummaryRow('Discount', '-${_money(controller.discount)}', valueColor: AppColors.sale),
  _buildSummaryRow('Shipping', controller.shipping == 0 ? 'Free' : _money(controller.shipping)),
  _buildSummaryRow('Total', _money(controller.total)),
])),
```

with a small helper `String _money(double v) => '\$${v.toStringAsFixed(2)}';`. Your unused `utils/formatters.dart` is a good home for it, so every screen formats money the same way.

**Proceed to checkout:** only allow it when the cart has items:

```dart
Obx(() => CustomButton(
  buttonText: 'Proceed to checkout',
  onTap: controller.items.isEmpty ? null : () => Get.toNamed(Routes.checkout),
)),
```

`CustomButton.onTap` is a nullable `VoidCallback?`, so passing `null` is allowed. Check that the button also *looks* disabled then (ISS-15 notes it ignores some of its settings).

**Badge on the Cart tab** (`home_screen.dart`). `TabItem` has a `count` widget. Because `_navItems` is `const`, build the list inside `build` instead:

```dart
TabItem(
  icon: Icons.shopping_cart_outlined,
  title: 'Cart',
  count: Obx(() => cart.count == 0
      ? const SizedBox.shrink()
      : Text('${cart.count}', style: const TextStyle(color: Colors.white, fontSize: 9))),
),
```

---

## 6. Step 4 — Product details

### 6.1 Controller

`lib/modules/screens/product_details/product_details_controller.dart` (NEW):

```dart
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

import 'package:e_commerce_2/modules/home/models/product_list_response.dart';
import 'package:e_commerce_2/modules/screens/cart/cart_controller.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';

class ProductDetailsController extends GetxController {
  ProductDetailsController(this._cart);
  final CartController _cart;

  late final Products product;
  final quantity = 1.obs;
  final imageIndex = 0.obs;           // which photo the PageView shows

  int get stock => (product.stock ?? 0).toInt();
  bool get inStock => stock > 0;

  @override
  void onInit() {
    super.onInit();
    product = Get.arguments as Products;   // passed from Home
  }

  void increment() {
    if (quantity.value < stock) quantity.value++;
  }

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  void addToCart() {
    _cart.add(product, quantity: quantity.value);
    showSnackBar(
      title: 'Added to cart',
      message: '${quantity.value} × ${product.title}',
      type: ToastificationType.success,
    );
    quantity.value = 1;
  }
}
```

The quantity stepper on **this** screen is your old `count` / `increment` / `decrement` idea, and this is where it belongs. It is the number you are *about to* add, and it stops at the stock level.

### 6.2 Binding and route

`product_details_binding.dart` (NEW):

```dart
class ProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductDetailsController>(
      () => ProductDetailsController(Get.find<CartController>()),
    );
  }
}
```

In `app_pages.dart`, add `binding: ProductDetailsBinding()` to the `Routes.productDetails` page. Every product opened gets a fresh controller, and it is deleted when you go back.

### 6.3 Screen

- `class ProductDetailsScreen extends GetView<ProductDetailsController>`.
- Replace `final Products? product = Get.arguments;` with `final product = controller.product;`. The `?? 'Essence'` fallbacks can go, because the controller always has a product.
- Bottom bar: the number becomes `Obx(() => Text('${controller.quantity}'))`. The `−` and `+` icons get `onTap: controller.decrement` / `controller.increment` (wrap each `Icon` in an `InkWell` or use `IconButton`).
- "Add to cart": `onPressed: controller.inStock ? controller.addToCart : null`. A null `onPressed` greys the button out when stock is 0.
- Optional dots under the image: `PageView(onPageChanged: (i) => controller.imageIndex.value = i)` and `Obx` around the dots.

### 6.4 Optional — refresh from the API

The product from Home may be up to 30 minutes old (cache). To show live stock, add to `ProductRepository`:

```dart
Future<Products> productById(int id) async =>
    Products.fromJson(await _api.get('${ApiEndpoints.products}/$id'));
```

and in `onInit` show the passed product at once, then replace it when the fresh one arrives. For that, `product` must be an `Rx<Products>` instead of `late final`.

### 6.5 Home card "+" button (optional, matches the UI guide)

In `productItemWidget`, add a small `+` icon that calls `Get.find<CartController>().add(product)`. Wrap it in its own `GestureDetector`, so tapping it does not also open the details page.

---

## 7. Step 5 — Orders: model and storage

### 7.1 Model

`lib/modules/screens/orders/models/order.dart` (NEW):

```dart
import 'package:e_commerce_2/modules/screens/cart/models/cart_item.dart';

class Order {
  Order({
    required this.id,
    required this.placedAt,
    required this.items,
    required this.fullName,
    required this.address,
    required this.city,
    required this.phone,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    this.status = 'Processing',
  });

  final String id;               // e.g. SE-51-48213
  final DateTime placedAt;
  final List<CartItem> items;
  final String fullName, address, city, phone, paymentMethod;
  final double subtotal, discount, shipping;
  final String status;           // Processing / Shipped / Delivered

  double get total => subtotal - discount + shipping;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'],
        placedAt: DateTime.parse(j['placedAt']),
        items: (j['items'] as List).map((e) => CartItem.fromJson(e)).toList(),
        fullName: j['fullName'],
        address: j['address'],
        city: j['city'],
        phone: j['phone'],
        paymentMethod: j['paymentMethod'],
        subtotal: (j['subtotal'] as num).toDouble(),
        discount: (j['discount'] as num).toDouble(),
        shipping: (j['shipping'] as num).toDouble(),
        status: j['status'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'placedAt': placedAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'fullName': fullName,
        'address': address,
        'city': city,
        'phone': phone,
        'paymentMethod': paymentMethod,
        'subtotal': subtotal,
        'discount': discount,
        'shipping': shipping,
        'status': status,
      };
}
```

The items are **copied** into the order. Later changes to the cart (or clearing it) do not change orders that were already placed.

### 7.2 PreferencesHelper — a new key

In `shared_preferences_helper.dart`:

1. Add `static const String ordersKey = 'orders';`.
2. **Add it to `_allKeys`.** `SharedPreferencesWithCache` refuses keys that are not in that set. This is the easiest step to forget.
3. Add `readOrders()` / `saveOrders(...)` methods shaped exactly like `readCart()` / `saveCart(...)`.

### 7.3 Repository

`lib/data/repository/order_repository.dart` (NEW). The screens never touch storage directly, the same rule as for products:

```dart
class OrderRepository {
  OrderRepository(this._prefs);
  final PreferencesHelper _prefs;

  List<Order> all() => _prefs.readOrders().map(Order.fromJson).toList()
    ..sort((a, b) => b.placedAt.compareTo(a.placedAt));       // newest first

  Future<void> save(Order order) =>
      _prefs.saveOrders([order.toJson(), ..._prefs.readOrders()]);
}
```

Register it in `main.dart`: `Get.lazyPut(() => OrderRepository(Get.find<PreferencesHelper>()), fenix: true);`.

If you later move to a real backend, only this file changes.

---

## 8. Step 6 — Orders list (app-wide)

`lib/modules/screens/orders/orders_controller.dart` (NEW):

```dart
class OrdersController extends GetxController {
  OrdersController(this._repo);
  final OrderRepository _repo;

  final RxList<Order> orders = <Order>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void load() => orders.assignAll(_repo.all());

  Future<void> place(Order order) async {
    await _repo.save(order);
    orders.insert(0, order);          // Orders tab updates at once
  }
}
```

Register in `main.dart` (it is a tab, see 1.2):
`Get.lazyPut(() => OrdersController(Get.find<OrderRepository>()), fenix: true);`

**`orders_screen.dart`**, now `GetView<OrdersController>`:

- `Obx`: if `controller.orders.isEmpty`, show an empty state ("No orders yet"). Otherwise build `_buildOrderCard(order)` for each order.
- `_buildOrderCard` takes an `Order`:
  - Order number: `order.id`.
  - Date: `order.placedAt`, formatted, for example `9 Dec 2026` (`intl`'s `DateFormat('d MMM y')`, or a small helper in `formatters.dart`).
  - Item count: `order.itemCount`.
  - Total: `order.total`.
- Status chip: pick the colour pair from `order.status`, with a small `switch` returning `AppColors.success / successBg`, `processing / processingBg`, or `shipped / shippedBg`.
- Tap: `Get.toNamed(Routes.orderDetails, arguments: order)`.

---

## 9. Step 7 — Checkout (per screen)

### 9.1 Controller

`lib/modules/screens/checkout/checkout_controller.dart` (NEW):

```dart
enum PaymentMethod { card, bankTransfer, payOnDelivery }

class CheckoutController extends GetxController {
  CheckoutController(this.cart, this._orders, this._user);
  final CartController cart;
  final OrdersController _orders;
  final UserController _user;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final phoneController = TextEditingController();

  final payment = PaymentMethod.card.obs;
  final isPlacing = false.obs;

  @override
  void onInit() {
    super.onInit();
    final u = _user.currentUser.value;                // pre-fill from the profile
    nameController.text = [u?.firstName, u?.lastName].whereType<String>().join(' ');
    addressController.text = u?.address?.address ?? '';
    cityController.text = u?.address?.city ?? '';
    phoneController.text = u?.phone ?? '';
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  Future<void> placeOrder() async {
    if (formKey.currentState?.validate() != true) return;
    if (cart.items.isEmpty) return;
    isPlacing.value = true;
    try {
      final order = Order(
        id: 'SE-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
        placedAt: DateTime.now(),
        items: cart.items.map((i) => CartItem.fromJson(i.toJson())).toList(), // copy
        fullName: nameController.text.trim(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        phone: phoneController.text.trim(),
        paymentMethod: _label(payment.value),
        subtotal: cart.subtotal,
        discount: cart.discount,
        shipping: cart.shipping,
      );
      await _orders.place(order);
      cart.clear();
      Get.offNamed(Routes.orderSuccess, arguments: order);
    } finally {
      isPlacing.value = false;
    }
  }

  String _label(PaymentMethod m) => switch (m) {
        PaymentMethod.card => 'Card',
        PaymentMethod.bankTransfer => 'Bank transfer',
        PaymentMethod.payOnDelivery => 'Pay on delivery',
      };
}
```

**Why `TextEditingController`s now:** the static screen used `initialValue`. To **read** what the user typed, you need controllers. The controller creates them and disposes them in `onClose`, the same as `SigninController`.

**Why copy the items:** `CartItem.fromJson(i.toJson())` makes new objects. `cart.clear()` then cannot affect the order you just created.

### 9.2 Binding and route

```dart
class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CheckoutController>(() => CheckoutController(
          Get.find<CartController>(),
          Get.find<OrdersController>(),
          Get.find<UserController>(),
        ));
  }
}
```

Add `binding: CheckoutBinding()` to the `Routes.checkout` page.

### 9.3 Screen

- `GetView<CheckoutController>`. Wrap the address fields in `Form(key: controller.formKey, ...)`.
- `_buildField(label, value)` becomes `_buildField(label, textController, {validator})`. Use `TextFormField(controller: ...)` instead of `initialValue`, with validators such as "required" and, for phone, "at least 10 digits".
- **Payment options:** `Obx` around the three `_buildPaymentOption(...)` calls. Each one gets `selected: controller.payment.value == PaymentMethod.card` and `onTap: () => controller.payment.value = PaymentMethod.card`.
- **Order summary:** loop over `controller.cart.items`: `_buildOrderLine('${i.quantity}×', i.title, _money(i.lineTotal))`. Totals come from `controller.cart.subtotal`, `.discount`, `.shipping` and `.total`.
- **Place order button:**
  ```dart
  Obx(() => CustomButton(
    buttonText: 'Place order · ${_money(controller.cart.total)}',
    isLoading: controller.isPlacing.value,      // CustomButton already has isLoading
    onTap: controller.placeOrder,
  ));
  ```

---

## 10. Step 8 — Order placed and Order details (no controller needed)

Both screens only **show** one order that is handed to them, so they read `Get.arguments`, like product details does today. A controller would hold nothing.

**`order_success_screen.dart`**
- `final Order order = Get.arguments;` at the top of `build`.
- The details card shows `order.id`, `order.placedAt` (formatted), `order.paymentMethod` and `order.total`.
- "View order": `Get.offNamed(Routes.orderDetails, arguments: order)`.
- "Continue shopping": `Get.back()` returns to Home, because checkout was replaced with `offNamed`. To also land on the Shop tab, call `Get.find<HomeScreenController>().changeTab(0)` first.

**`order_details_screen.dart`**
- `final Order order = Get.arguments;`
- Items: loop over `order.items` → `_buildItem(item.title, item.quantity, item.price, ...)`. Use `Image.network(item.thumbnail!)` instead of the colour box when you can.
- Delivery: `order.fullName`, `order.address`, `order.city`, `order.phone`. Payment: `order.paymentMethod`.
- Summary rows from `order.subtotal`, `.discount`, `.shipping` and `.total`.
- Status chip from `order.status` (same helper as the orders list; put it in one shared file so both screens use it).

**Guard:** if someone opens the route without an argument, `Get.arguments` is `null` and the screen would crash. Use `final order = Get.arguments as Order?;` and, if it is `null`, show a short "Order not found" message.

---

## 11. Step 9 — Profile

No new controller. `UserController` already exists and is app-wide.

- Wrap the profile card in `Obx(() { final u = Get.find<UserController>().currentUser.value; ... })`.
- Name: `'${u?.firstName ?? ''} ${u?.lastName ?? ''}'`. Username: `'@${u?.username}'`. Email: `u?.email`. Avatar: `Image.network(u!.image!)`.
- This only works once ISS-46 / ISS-47 are fixed **and** `getUserProfile` assigns `currentUser.value = profile` (ISS-08).
- The "My Orders" row can show the count: `Obx(() => Text('${Get.find<OrdersController>().orders.length}'))`.

**Logout:** in `logout()` (helper_function.dart), also call `Get.find<CartController>().clear()`. Then the next person to sign in on the phone does not see the previous cart. Whether orders are cleared too is your choice. On a shared phone, clearing them is safer.

---

## 12. Final wiring — checklist

**`main.dart`** — order matters, because each line can only `find` what is above it:

1. `PreferencesHelper` (already there)
2. `LocalStorageHelper`, `ApiClient`, `UserRepository` (already there)
3. `UserController` (already there)
4. `OrderRepository` ← new
5. `CartController` ← replaces `CartScreenController`
6. `OrdersController` ← new

**`app_pages.dart`**

| Route | Screen | Binding |
|---|---|---|
| `/productDetails` | `ProductDetailsScreen` | `ProductDetailsBinding` ← new |
| `/checkout` | `CheckoutScreen` | `CheckoutBinding` ← new |
| `/orderSuccess` | `OrderSuccessScreen` | none |
| `/orderDetails` | `OrderDetailsScreen` | none |
| `/cart` | `CartScreen` | none needed (controller is app-wide); delete `CartScreenBinding` or leave it empty |

**`home_screen.dart`**
- Remove `Get.put(CartScreenController())`.
- Cart tab badge (step 3).
- Optional `+` on product cards (step 4.5).

---

## 13. Test checklist

Do a **full restart** (stop, then `flutter run`) after changing `main.dart`. Hot reload does not re-run `main()`.

1. Open a product, set quantity 2, tap "Add to cart". A toast appears and the Cart badge shows 2.
2. Add the same product again. It shows as **one** row with quantity 3, not two rows.
3. In the cart, `+` / `−` change **only that row**, and the totals update at once. `−` on quantity 1 removes the row. When the cart is empty, the empty state shows and checkout is blocked.
4. Close the app completely and reopen it. The cart is still there.
5. Checkout: the fields are pre-filled from the profile. Empty one, and "Place order" shows the error. Choose "Pay on delivery", place the order. The success screen shows the right total and payment method, and the cart is now empty.
6. "View order" shows the same order. The Orders tab shows it at the top.
7. Restart the app. The order is still in the list.
8. Log out and sign in again. The cart is empty.

---

## 14. Mistakes to avoid

| Mistake | What you will see | Avoid it by |
|---|---|---|
| `Get.put(...)` inside `build()` or as a field of a screen | Controller created or replaced at odd times; state lost | Register in `main.dart` or a binding only |
| A binding for a screen used as a **tab** | "XController not found" | Tabs' controllers go in `main.dart` (1.2) |
| Changing `item.quantity` without `items.refresh()` | Number does not change on screen, and the change is not saved | Always `refresh()` after editing inside an item |
| New prefs key not added to `_allKeys` | Error when reading or writing orders | Add every key to the set |
| Passing an argument by route but reading it as the wrong type | `type 'X' is not a subtype of type 'Y'` | Pass the model itself (`arguments: order`) and read it with the same type |
| One shared `count` for many rows | All rows change together | Quantity lives on each item |
| Accepting an IDE quick fix that creates a missing getter | Compiles, but returns `null` at run time (CL-029) | Update the calling code by hand |
