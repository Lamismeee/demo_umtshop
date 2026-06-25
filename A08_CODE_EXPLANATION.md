# Giải thích code demo A08 - Navigating & Routing trong Flutter

Tài liệu này giải thích toàn bộ phần code liên quan đến nội dung slide A08: `Navigator`, `Route`, `Stack`, `Navigator 1.0`, `Router/Navigator 2.0`, `go_router`, `ShellRoute`, `redirect`, `path parameter`, `query/deep link` và ứng dụng vào UI UMT Shop.

Demo được đặt tại thư mục:

```text
C:\Users\OS\OneDrive\Documents\HK9\Mobile\Demo_project
```

## 1. Mục tiêu của demo

Ứng dụng được xây dựng để trực quan hóa nội dung A08 bằng một app UMT Shop gồm các màn hình:

- `LoginScreen`: minh họa auth flow và redirect.
- `ShopHomeScreen`: danh sách sản phẩm, tìm kiếm, lọc, mở chi tiết sản phẩm.
- `ProductDetailScreen`: nhận `productId` từ route parameter, thêm sản phẩm vào giỏ và trả result.
- `CartScreen`: giỏ hàng, bottom sheet thanh toán, tạo đơn hàng.
- `OrdersScreen`: danh sách đơn hàng, mở QR nhận hàng.
- `QrTicketScreen`: nhận `orderId` từ path parameter và hiển thị QR.
- `ProfileScreen`: mini lab Navigator 1.0 và nút giả lập deep link.
- `MainShell`: bottom navigation dùng chung qua `ShellRoute`.

Luồng chính:

```text
/login
  -> /shop
  -> /shop/product/p001
  -> add to cart, pop result
  -> /cart
  -> checkout
  -> /qr/order_shop_001
```

## 2. Cấu trúc thư mục

```text
lib/
  main.dart
  app/
    app.dart
    demo_scope.dart
    router/
      app_routes.dart
      app_router.dart
      deep_link_controller.dart
    state/
      demo_store.dart
  core/
    theme/app_theme.dart
    utils/money.dart
  data/
    demo_data.dart
  domain/models/
    product.dart
    cart_item.dart
    demo_order.dart
  features/
    auth/login_screen.dart
    shop/shop_home_screen.dart
    shop/product_detail_screen.dart
    cart/cart_screen.dart
    orders/orders_screen.dart
    orders/qr_ticket_screen.dart
    canteen/canteen_screen.dart
    profile/profile_screen.dart
  shared/widgets/
    main_shell.dart
    ui_widgets.dart
    product_artwork.dart
```

Ý nghĩa cách tách file:

- `app/`: cấu hình ứng dụng, router, state dùng chung.
- `features/`: mỗi nghiệp vụ/màn hình nằm riêng để dễ bảo trì.
- `domain/models/`: định nghĩa dữ liệu dùng trong app.
- `data/`: dữ liệu mẫu thay cho API/backend.
- `shared/widgets/`: widget dùng lại nhiều nơi.
- `core/`: theme và helper chung.

## 3. Slide 1-2: Tổng quan nội dung A08

Slide giới thiệu 5 phần:

1. Tổng quan Navigation.
2. Navigator 1.0.
3. Router / Navigator 2.0.
4. go_router.
5. Deep Linking và demo.

Trong code, các phần này được thể hiện như sau:

| Nội dung slide | File code minh họa |
| --- | --- |
| Navigation stack, push/pop | `features/profile/profile_screen.dart` |
| Route map | `app/router/app_router.dart`, `app/router/app_routes.dart` |
| go_router | `app/router/app_router.dart` |
| ShellRoute bottom navigation | `shared/widgets/main_shell.dart` |
| Redirect login | `app/router/app_router.dart`, `app/state/demo_store.dart` |
| Path parameter | `ProductDetailScreen`, `QrTicketScreen` |
| Deep link | `app/router/deep_link_controller.dart` |
| UI UMT Shop | `features/shop`, `features/cart`, `features/orders` |

## 4. Slide 3-5: Navigation, Route, Stack, Push và Pop

Trong Flutter, mỗi màn hình có thể được xem như một `Route`. Khi mở màn hình mới, route được đưa lên stack. Khi quay lại, route trên cùng bị pop khỏi stack.

Trong demo có hai cách điều hướng:

- `Navigator.push` / `Navigator.pop`: minh họa Navigator 1.0.
- `context.push`, `context.go`, `context.pop`: minh họa `go_router`.

### 4.1. Navigator.push và Navigator.pop

File: `lib/features/profile/profile_screen.dart`

Hàm `_openNavigatorLab()` mở một màn hình bằng `Navigator.push`:

```dart
final result = await Navigator.push<String>(
  context,
  MaterialPageRoute(builder: (_) => const _NavigatorLabDetailScreen()),
);
```

Ý nghĩa:

- `Navigator.push`: mở màn hình mới.
- `MaterialPageRoute`: tạo route theo phong cách Material Design.
- `await`: màn hình hiện tại chờ màn hình mới trả dữ liệu.
- `<String>`: kiểu dữ liệu result trả về là `String`.

Trong màn hình `_NavigatorLabDetailScreen`, nút `Pop với result` gọi:

```dart
Navigator.pop(context, 'Hi HomePage! I came back.');
```

Ý nghĩa:

- `Navigator.pop`: đóng màn hình hiện tại.
- Tham số thứ hai là dữ liệu trả về cho màn hình trước.
- Sau khi pop, `_openNavigatorLab()` nhận được `result` và cập nhật UI bằng `setState`.

Đây là ví dụ trực tiếp cho slide nói về:

```text
HomeScreen --push--> DetailsScreen
HomeScreen <--pop(result)-- DetailsScreen
```

## 5. Slide 6: Vì sao cần quản lý route rõ ràng?

Nếu app chỉ có vài màn hình, ta có thể gọi `Navigator.push` trực tiếp ở từng nút. Nhưng app UMT có nhiều màn hình: login, shop, cart, canteen, orders, profile, product detail, QR ticket. Vì vậy demo tách route ra file riêng.

File: `lib/app/router/app_routes.dart`

```dart
class AppRoutes {
  static const login = '/login';
  static const shop = '/shop';
  static const cart = '/cart';
  static const canteen = '/canteen';
  static const orders = '/orders';
  static const profile = '/profile';

  static String productDetail(String id) => '/shop/product/$id';
  static String qrTicket(String orderId) => '/qr/$orderId';
}
```

Ý nghĩa:

- Các route tĩnh như `/shop`, `/cart`, `/orders` được khai báo bằng `static const`.
- Các route cần tham số như `/shop/product/:id` được tạo bằng hàm `productDetail(id)`.
- Cách này tránh gõ sai route string ở nhiều nơi.

Ví dụ:

```dart
context.push(AppRoutes.productDetail(product.id));
```

thay vì viết cứng:

```dart
context.push('/shop/product/${product.id}');
```

## 6. Slide 7: Page, Route và MaterialPage

Demo chủ yếu dùng `go_router`, nên ta không tự viết `MaterialPage`. Tuy nhiên `go_router` bên trong vẫn dựa trên Router / Navigator 2.0. Khi khai báo `GoRoute`, thư viện sẽ tạo Page/Route tương ứng cho Flutter.

File: `lib/app/router/app_router.dart`

```dart
GoRoute(
  path: AppRoutes.shop,
  builder: (context, state) => const ShopHomeScreen(),
),
```

Ý nghĩa:

- `path`: đường dẫn của màn hình.
- `builder`: hàm tạo widget màn hình khi route được mở.
- `state`: chứa thông tin route hiện tại, path parameter, query parameter, lỗi route.

So với Navigator 1.0:

```dart
Navigator.push(context, MaterialPageRoute(builder: (_) => Screen()));
```

go_router tổ chức route tập trung hơn:

```dart
GoRoute(path: '/screen', builder: (_, __) => const Screen());
```

## 7. Slide 8: Truyền và nhận dữ liệu giữa màn hình

Demo có hai kiểu truyền dữ liệu:

1. Truyền qua path parameter: `/shop/product/:id`, `/qr/:orderId`.
2. Trả result khi pop: `ProductDetailScreen` trả `'added_to_cart'`.

### 7.1. Truyền product id sang màn hình chi tiết

File: `lib/features/shop/shop_home_screen.dart`

```dart
final result = await context.push<String>(AppRoutes.productDetail(product.id));
```

Ví dụ nếu `product.id = 'p001'`, route được tạo là:

```text
/shop/product/p001
```

Trong router:

```dart
GoRoute(
  path: '/shop/product/:id',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    return ProductDetailScreen(productId: id);
  },
),
```

Ý nghĩa:

- `:id` là path parameter.
- `state.pathParameters['id']` lấy giá trị thật từ URL.
- `ProductDetailScreen(productId: id)` nhận id và hiển thị đúng sản phẩm.

### 7.2. Trả dữ liệu về sau khi thêm vào giỏ

File: `lib/features/shop/product_detail_screen.dart`

```dart
void _addToCart(DemoStore store, Product product) {
  store.addToCart(product, _quantity);
  context.pop('added_to_cart');
}
```

Ý nghĩa:

- Thêm sản phẩm vào state giỏ hàng.
- `context.pop('added_to_cart')` đóng màn hình chi tiết.
- Màn hình Shop nhận result và hiện SnackBar:

```dart
if (!mounted || result != 'added_to_cart') return;
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Đã thêm sản phẩm vào giỏ hàng')),
);
```

Nội dung này tương ứng slide:

```text
HomeScreen --productId--> DetailScreen
HomeScreen <--added_to_cart-- DetailScreen
```

## 8. Slide 9-12: Navigator 1.0 và ứng dụng vào Product Detail

Slide 9-12 nói về `MaterialApp routes`, `pushNamed`, `arguments`, `ModalRoute`, `pop result`.

Trong demo, phần chính dùng `go_router` thay vì `pushNamed`, nhưng vẫn có một mini lab Navigator 1.0 trong `ProfileScreen` để minh họa đúng cơ chế nền tảng.

File: `lib/features/profile/profile_screen.dart`

```dart
Future<void> _openNavigatorLab() async {
  final result = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const _NavigatorLabDetailScreen()),
  );
  if (!mounted) return;
  setState(() => _navigatorResult = result);
}
```

Màn hình được push:

```dart
class _NavigatorLabDetailScreen extends StatelessWidget {
  const _NavigatorLabDetailScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('Navigator Lab', size: 18)),
      body: ...
    );
  }
}
```

Nút trả result:

```dart
PrimaryPillButton(
  text: 'Pop với result',
  onPressed: () => Navigator.pop(context, 'Hi HomePage! I came back.'),
)
```

Điểm cần nhớ:

- `Navigator.push` mở route mới.
- `MaterialPageRoute` là route cụ thể.
- `Navigator.pop(context, result)` đóng màn hình và trả result.
- `await` giúp màn hình trước nhận dữ liệu sau khi màn hình sau đóng.

## 9. Slide 13-16: Router / Navigator 2.0

Router 2.0 đưa navigation về dạng khai báo dựa trên app state và URL. Trong demo, ta không tự viết `RouterDelegate` và `RouteInformationParser`, mà dùng `go_router` để giảm boilerplate.

File: `lib/app/app.dart`

```dart
MaterialApp.router(
  title: 'A08 Navigation Demo',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  routerConfig: _router,
)
```

Ý nghĩa:

- `MaterialApp.router`: dùng API Router/Navigator 2.0.
- `routerConfig`: truyền cấu hình `GoRouter`.
- Khi URL hoặc app state thay đổi, router quyết định màn hình nào cần hiển thị.

Trong `initState()`:

```dart
_store = DemoStore();
_router = createRouter(_store);
_deepLinkController = DeepLinkController(_router);
_deepLinkController.init();
```

Ý nghĩa:

- `DemoStore`: state dùng chung cho login, cart, order.
- `createRouter(_store)`: router đọc state để redirect.
- `DeepLinkController`: lắng nghe link ngoài app và gọi `router.go`.

## 10. Slide 17-18: go_router

File chính: `lib/app/router/app_router.dart`

```dart
GoRouter createRouter(DemoStore store) {
  return GoRouter(
    initialLocation: AppRoutes.shop,
    refreshListenable: store,
    redirect: ...,
    routes: [...],
    errorBuilder: ...,
  );
}
```

Giải thích:

- `initialLocation: AppRoutes.shop`: app mặc định muốn vào `/shop`.
- `refreshListenable: store`: khi `DemoStore.notifyListeners()` chạy, router kiểm tra lại redirect.
- `redirect`: chặn route nếu chưa login.
- `routes`: danh sách route của app.
- `errorBuilder`: màn hình fallback nếu route sai.

### 10.1. GoRoute

Ví dụ:

```dart
GoRoute(
  path: AppRoutes.cart,
  builder: (context, state) => const CartScreen(),
),
```

Khi app vào `/cart`, Flutter build `CartScreen`.

### 10.2. context.go

File: `lib/shared/widgets/main_shell.dart`

```dart
context.go(AppRoutes.cart);
```

`context.go` thay đổi vị trí hiện tại. Nó phù hợp cho bottom tab vì tab chính không nên chồng nhiều màn hình lên stack.

### 10.3. context.push

File: `lib/features/shop/shop_home_screen.dart`

```dart
final result = await context.push<String>(AppRoutes.productDetail(product.id));
```

`context.push` đẩy route mới lên stack. Nó phù hợp với màn hình chi tiết vì người dùng có thể back về danh sách.

### 10.4. context.pop

File: `lib/features/shop/product_detail_screen.dart`

```dart
context.pop('added_to_cart');
```

`context.pop` đóng route hiện tại và có thể trả dữ liệu về Future của `context.push`.

## 11. Slide 19: Parameter, Redirect, ShellRoute và route map UMT

### 11.1. Path parameter

Route chi tiết sản phẩm:

```dart
GoRoute(
  path: '/shop/product/:id',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    return ProductDetailScreen(productId: id);
  },
),
```

Route QR:

```dart
GoRoute(
  path: '/qr/:orderId',
  builder: (context, state) {
    final orderId = state.pathParameters['orderId']!;
    return QrTicketScreen(orderId: orderId);
  },
),
```

Ý nghĩa:

- `/shop/product/p001` -> `id = p001`.
- `/qr/order_shop_001` -> `orderId = order_shop_001`.

### 11.2. Redirect đăng nhập

File: `lib/app/router/app_router.dart`

```dart
redirect: (context, state) {
  final loggedIn = store.isLoggedIn;
  final goingToLogin = state.matchedLocation == AppRoutes.login;

  if (!loggedIn && !goingToLogin) {
    store.rememberPendingLocation(state.uri.toString());
    return AppRoutes.login;
  }

  if (loggedIn && goingToLogin) {
    return store.consumePendingLocation();
  }

  return null;
},
```

Ý nghĩa:

- Nếu chưa đăng nhập và muốn vào route khác `/login`, app chuyển về `/login`.
- Trước khi chuyển, app lưu route người dùng muốn vào bằng `rememberPendingLocation`.
- Sau khi login, nếu đang ở `/login`, app lấy lại route cũ bằng `consumePendingLocation`.
- `return null` nghĩa là không redirect, cho phép route hiện tại mở bình thường.

Phần state liên quan nằm trong `DemoStore`:

```dart
void rememberPendingLocation(String location) {
  _pendingLocation = location;
}

String consumePendingLocation() {
  final target = _pendingLocation;
  _pendingLocation = null;
  return target ?? '/shop';
}
```

Ví dụ:

```text
User mở /qr/order_shop_001 khi chưa login
-> redirect về /login
-> lưu pendingLocation = /qr/order_shop_001
-> login thành công
-> quay lại /qr/order_shop_001
```

### 11.3. ShellRoute cho bottom navigation

File: `lib/app/router/app_router.dart`

```dart
ShellRoute(
  builder: (context, state, child) => MainShell(child: child),
  routes: [
    GoRoute(path: AppRoutes.shop, builder: ...),
    GoRoute(path: AppRoutes.cart, builder: ...),
    GoRoute(path: AppRoutes.canteen, builder: ...),
    GoRoute(path: AppRoutes.orders, builder: ...),
    GoRoute(path: AppRoutes.profile, builder: ...),
  ],
),
```

Ý nghĩa:

- `ShellRoute` tạo layout cha dùng chung.
- `MainShell` chứa `BottomNavigationBar`.
- `child` là màn hình con đang được route chọn.
- Nhờ vậy không cần lặp bottom navigation trong từng màn hình.

File: `lib/shared/widgets/main_shell.dart`

```dart
final location = GoRouterState.of(context).uri.toString();
```

Lấy route hiện tại để biết tab nào đang active.

```dart
int _indexFor(String location) {
  if (location.startsWith(AppRoutes.cart)) return 1;
  if (location.startsWith(AppRoutes.canteen)) return 2;
  if (location.startsWith(AppRoutes.orders)) return 3;
  if (location.startsWith(AppRoutes.profile)) return 4;
  return 0;
}
```

Ý nghĩa:

- `/shop` -> tab 0.
- `/cart` -> tab 1.
- `/canteen` -> tab 2.
- `/orders` -> tab 3.
- `/profile` -> tab 4.
- Nếu đang ở `/shop/product/p001`, vẫn thuộc tab Shop vì không khớp các tab khác.

Khi bấm tab:

```dart
void _onTap(BuildContext context, int index) {
  switch (index) {
    case 1:
      context.go(AppRoutes.cart);
      return;
    case 2:
      context.go(AppRoutes.canteen);
      return;
    case 3:
      context.go(AppRoutes.orders);
      return;
    case 4:
      context.go(AppRoutes.profile);
      return;
    default:
      context.go(AppRoutes.shop);
  }
}
```

Sử dụng `context.go` cho tab chính để không làm stack dài.

## 12. Slide 20: Deep Linking

File: `lib/app/router/deep_link_controller.dart`

```dart
final AppLinks _appLinks = AppLinks();
StreamSubscription<Uri>? _subscription;
```

Ý nghĩa:

- `AppLinks` là package dùng để nhận deep link.
- `_subscription` lưu stream để hủy trong `dispose`, tránh rò rỉ bộ nhớ.

### 12.1. Nhận initial link

```dart
final initialUri = await _appLinks.getInitialLink();
if (initialUri != null) {
  openUri(initialUri);
}
```

Ý nghĩa:

- Nếu app đang tắt và người dùng mở link, đây là link đầu tiên app nhận.
- Ví dụ: người dùng bấm `myapp://qr/order_shop_001` từ thông báo.

### 12.2. Nhận link khi app đang chạy

```dart
_subscription = _appLinks.uriLinkStream.listen(
  openUri,
  onError: (Object error) {
    debugPrint('Deep link error: $error');
  },
);
```

Ý nghĩa:

- Khi app đang mở hoặc chạy nền, link mới được gửi vào stream.
- Mỗi link được chuyển cho `openUri`.

### 12.3. Chuyển URI thành route nội bộ

```dart
void openUri(Uri uri) {
  final segments = <String>[];
  if (uri.host.isNotEmpty) {
    segments.add(uri.host);
  }
  segments.addAll(uri.pathSegments.where((segment) => segment.isNotEmpty));
  final path = segments.isEmpty ? '/' : '/${segments.join('/')}';
  final fullPath = uri.hasQuery ? '$path?${uri.query}' : path;
  router.go(fullPath);
}
```

Ví dụ:

```text
myapp://qr/order_shop_001
```

Trong URI:

- `host = qr`
- `pathSegments = [order_shop_001]`

Controller ghép thành:

```text
/qr/order_shop_001
```

Sau đó gọi:

```dart
router.go('/qr/order_shop_001');
```

Route này khớp với:

```dart
GoRoute(path: '/qr/:orderId', ...)
```

và mở `QrTicketScreen`.

### 12.4. Giả lập deep link trong app

File: `lib/features/profile/profile_screen.dart`

```dart
PrimaryPillButton(
  text: 'Mở myapp://qr/order_shop_001',
  onPressed: () => scope.deepLinkController.simulate('myapp://qr/order_shop_001'),
)
```

Hàm simulate:

```dart
void simulate(String rawUri) {
  openUri(Uri.parse(rawUri));
}
```

Mục đích:

- Giúp demo deep link ngay trong app mà không cần cấu hình Android/iOS thật.
- Phù hợp khi thuyết trình trên lớp.

## 13. Demo Store: App state dùng cho routing và UI

File: `lib/app/state/demo_store.dart`

`DemoStore` kế thừa `ChangeNotifier`:

```dart
class DemoStore extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _pendingLocation;
  String _search = '';
  String _sortBy = 'newest';
  String _selectedCategory = 'Tất cả';
}
```

Ý nghĩa:

- `_isLoggedIn`: phục vụ redirect login.
- `_pendingLocation`: lưu route user muốn vào trước khi bị redirect.
- `_search`, `_sortBy`, `_selectedCategory`: phục vụ tìm kiếm/lọc sản phẩm.
- `_cartItems`: dữ liệu giỏ hàng.
- `_orders`: dữ liệu đơn hàng.

### 13.1. Vì sao dùng ChangeNotifier?

`GoRouter` được cấu hình:

```dart
refreshListenable: store,
```

Khi `DemoStore.notifyListeners()` chạy:

- UI được rebuild ở những nơi dùng `ListenableBuilder`.
- Router kiểm tra lại `redirect`.

Ví dụ login:

```dart
void login() {
  _isLoggedIn = true;
  notifyListeners();
}
```

Sau khi gọi `login`, router biết user đã đăng nhập và chuyển từ `/login` về route cần mở.

### 13.2. Tìm kiếm và lọc sản phẩm

```dart
List<Product> get filteredProducts {
  Iterable<Product> products = demoProducts;

  if (_selectedCategory != 'Tất cả') {
    products = products.where((product) => product.category == _selectedCategory);
  }

  if (_search.trim().isNotEmpty) {
    final query = _search.toLowerCase();
    products = products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    });
  }

  final result = products.toList();
  ...
  return result;
}
```

Ý nghĩa:

- Lọc theo danh mục.
- Lọc theo từ khóa tìm kiếm.
- Sắp xếp theo giá tăng, giá giảm hoặc tên A-Z.

File UI dùng state này: `lib/features/shop/shop_home_screen.dart`

```dart
final products = store.filteredProducts;
final featured = store.featuredProducts;
```

## 14. Luồng Shop -> Product Detail -> Add to Cart

### Bước 1: Shop hiển thị sản phẩm

File: `lib/features/shop/shop_home_screen.dart`

```dart
final products = store.filteredProducts;
```

Danh sách sản phẩm được render bằng `SliverGrid`.

### Bước 2: Bấm sản phẩm để mở detail

```dart
onTap: () => _openProduct(context, products[index]),
```

Hàm `_openProduct`:

```dart
Future<void> _openProduct(BuildContext context, Product product) async {
  final result = await context.push<String>(AppRoutes.productDetail(product.id));
  if (!mounted || result != 'added_to_cart') return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Đã thêm sản phẩm vào giỏ hàng')),
  );
}
```

Ý nghĩa:

- Mở màn hình chi tiết bằng `context.push`.
- Chờ result trả về.
- Nếu result là `added_to_cart`, hiện thông báo.

### Bước 3: ProductDetail nhận productId

File: `lib/features/shop/product_detail_screen.dart`

```dart
final store = DemoScope.of(context).store;
final product = store.productById(widget.productId);
```

`productId` được truyền từ route:

```dart
ProductDetailScreen(productId: id);
```

### Bước 4: Thêm vào giỏ và pop result

```dart
store.addToCart(product, _quantity);
context.pop('added_to_cart');
```

Đây là phần minh họa rõ nhất cho `push` có `result`.

## 15. Luồng Cart -> Checkout -> QR

File: `lib/features/cart/cart_screen.dart`

### 15.1. Hiển thị giỏ hàng

Giỏ hàng lấy dữ liệu từ store:

```dart
final store = DemoScope.of(context).store;
```

Mỗi item có:

- ảnh minh họa sản phẩm,
- tên,
- giá,
- nút tăng/giảm số lượng,
- nút xóa.

### 15.2. Mở bottom sheet thanh toán

```dart
PrimaryPillButton(
  text: 'Thanh toán',
  onPressed: () => _showCheckoutSheet(context, store),
)
```

Trong `_showCheckoutSheet`, app dùng:

```dart
showModalBottomSheet<void>(
  context: context,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (sheetContext) { ... },
);
```

Phần này bám theo ảnh UI thanh toán: chọn COD, banking/e-wallet bảo trì, nút xác nhận.

### 15.3. Checkout tạo đơn hàng

```dart
final order = store.checkout();
```

Trong `DemoStore.checkout()`:

```dart
final order = DemoOrder(
  id: orderId,
  summaryLines: _cartItems.map(...).toList(growable: false),
  total: cartTotal,
  createdAtLabel: 'Hôm nay',
  qrCode: 'SHOP-$orderId',
);
_orders.insert(0, order);
_cartItems.clear();
notifyListeners();
return order;
```

Ý nghĩa:

- Tạo đơn hàng mới từ giỏ hàng.
- Thêm đơn hàng vào danh sách đơn.
- Xóa giỏ hàng.
- Thông báo UI cập nhật.
- Trả về order vừa tạo.

### 15.4. Điều hướng sang QR

```dart
context.push(AppRoutes.qrTicket(order.id));
```

Nếu `order.id = order_shop_001`, route là:

```text
/qr/order_shop_001
```

## 16. QrTicketScreen và QR parameter

File: `lib/features/orders/qr_ticket_screen.dart`

Route:

```dart
GoRoute(
  path: '/qr/:orderId',
  builder: (context, state) {
    final orderId = state.pathParameters['orderId']!;
    return QrTicketScreen(orderId: orderId);
  },
),
```

Màn hình QR:

```dart
final order = store.orderById(orderId);
final qrCode = order?.qrCode ?? 'SHOP-$orderId';
```

Ý nghĩa:

- Tìm đơn hàng theo `orderId`.
- Nếu không tìm thấy, vẫn tạo QR fallback để demo không crash.

Widget QR:

```dart
QrImageView(
  data: qrCode,
  size: 210,
)
```

`qr_flutter` tạo mã QR từ chuỗi `qrCode`.

## 17. OrdersScreen và luồng xem QR từ đơn hàng

File: `lib/features/orders/orders_screen.dart`

Màn hình dùng `TabBar`:

- `Đang xử lý`: đơn có trạng thái `placed`.
- `Lịch sử`: đơn đã hủy hoặc hoàn thành.

Dữ liệu lấy từ store:

```dart
_OrdersList(orders: store.activeOrders)
_OrdersList(orders: store.historyOrders, showCancel: false)
```

Nút xem QR:

```dart
PrimaryPillButton(
  text: 'Xem QR nhận hàng',
  onPressed: () => context.push(AppRoutes.qrTicket(order.id)),
)
```

Nút hủy đơn:

```dart
PrimaryPillButton(
  text: 'Huỷ đơn',
  backgroundColor: AppTheme.accent,
  onPressed: () => store.cancelOrder(order.id),
)
```

Khi hủy đơn:

```dart
order.status = OrderStatus.cancelled;
notifyListeners();
```

UI tự cập nhật vì màn hình đang lắng nghe `DemoStore` qua `ListenableBuilder`.

## 18. DemoScope: chia sẻ state không cần truyền qua constructor

File: `lib/app/demo_scope.dart`

```dart
class DemoScope extends InheritedWidget {
  const DemoScope({
    super.key,
    required super.child,
    required this.store,
    required this.deepLinkController,
  });

  final DemoStore store;
  final DeepLinkController deepLinkController;
}
```

Ý nghĩa:

- `DemoScope` đưa `DemoStore` và `DeepLinkController` xuống toàn bộ widget tree.
- Các màn hình lấy state bằng:

```dart
final store = DemoScope.of(context).store;
```

Ưu điểm trong demo:

- Không phải truyền `store` qua constructor của từng màn hình.
- Code đủ đơn giản cho bài học A08.

Trong dự án thực tế, có thể thay bằng Provider, Riverpod hoặc Bloc.

## 19. Theme và widget dùng chung

### 19.1. AppTheme

File: `lib/core/theme/app_theme.dart`

Chứa màu chính:

- `primary`: xanh navy giống UI UMT.
- `secondary`: xanh filter/chip.
- `accent`: đỏ nút thêm vào giỏ/hủy đơn.
- `success`: xanh trạng thái thành công.

`ThemeData` được dùng trong `MaterialApp.router`:

```dart
theme: AppTheme.light,
```

### 19.2. Widget dùng chung

File: `lib/shared/widgets/ui_widgets.dart`

Các widget chính:

- `AppBackground`: nền sáng có watermark icon trường học.
- `AppTitle`: text in nghiêng, đậm, dùng cho tiêu đề.
- `AppCard`: card viền xanh giống UI mẫu.
- `PrimaryPillButton`: nút bo tròn.
- `StatusChip`: nhãn trạng thái đơn hàng.

Lợi ích:

- UI đồng nhất giữa các màn hình.
- Không lặp code style quá nhiều.
- Dễ chỉnh giao diện toàn app.

### 19.3. ProductArtwork

File: `lib/shared/widgets/product_artwork.dart`

Vì ảnh người dùng gửi là ảnh tham khảo UI, demo dùng `ProductArtwork` để tạo hình minh họa sản phẩm bằng icon/gradient.

Ví dụ:

- `duck` -> icon đồ chơi.
- `tote` -> icon túi.
- `backpack` -> icon balo.
- `shirt` -> icon áo.

## 20. A08 Routing Lab mới

File chính: `lib/features/canteen/canteen_screen.dart`

Tab thứ 3 trong bottom navigation được đổi thành `A08 Lab`. Mục tiêu là biến nội dung trong slide thành các khối tương tác thay vì chỉ đọc lý thuyết.

Các module trong lab:

- `Bản đồ 20 slide`: gom slide thành 5 nhóm kiến thức.
- `Navigator Stack`: bấm `push Detail`, `push Cart`, `push QR`, `pop`, `reset` để nhìn stack thay đổi.
- `go_router commands`: chọn `context.go`, `context.push`, `context.pop`, `context.replace` để xem khi nào dùng.
- `Route map UMT`: hiển thị route và màn hình tương ứng.
- `Path & query parameters`: bấm URL mẫu để xem `productId`, `orderId`, `date` được parse như thế nào.
- `Redirect & auth guard`: mô phỏng từng bước user mở route riêng tư khi chưa đăng nhập.
- `Deep link simulator`: bấm deep link mẫu để mở thẳng sản phẩm hoặc QR.
- `Code map nhanh`: nối từng nhóm slide với file code.

### 20.1. Stack visualizer

Phần stack dùng list `_stack`:

```dart
final List<_RouteCardData> _stack = [
  _RouteCardData(name: 'ShopHomeScreen', path: '/shop', ...),
];
```

Khi bấm push:

```dart
void _pushRoute(_RouteCardData route) {
  setState(() {
    _stack.add(route);
  });
}
```

Khi bấm pop:

```dart
void _popRoute() {
  if (_stack.length == 1) return;
  setState(() {
    _stack.removeLast();
  });
}
```

Ý nghĩa:

- `_stack.add(route)` tương ứng `Navigator.push`.
- `_stack.removeLast()` tương ứng `Navigator.pop`.
- Route cuối danh sách là màn hình đang nằm trên cùng.

### 20.2. go_router command lab

Module này giải thích sự khác nhau giữa:

```text
context.go('/cart')
context.push('/shop/product/p001')
context.pop('added_to_cart')
context.replace('/qr/order_shop_001')
```

Trong UI, mỗi command có màu riêng, mô tả ngắn, tình huống sử dụng và code mẫu. Đây là phần trực quan cho slide 18.

### 20.3. Parameter lab

Lab phân tích các URL mẫu:

```text
/shop/product/p001
/qr/order_shop_001
/canteen?date=2026-06-25
```

Code trong lab dùng `Uri.tryParse(path)?.pathSegments` và `queryParameters` để mô phỏng cách router đọc path/query:

```dart
final segments = Uri.tryParse(path)?.pathSegments ?? [];
final queryDate = Uri.tryParse(path)?.queryParameters['date'];
```

Ý nghĩa:

- `p001` là path parameter cho sản phẩm.
- `order_shop_001` là path parameter cho QR.
- `date=2026-06-25` là query parameter, phù hợp làm bộ lọc.

### 20.4. Redirect và deep link simulator

Redirect lab đọc trực tiếp state:

```dart
store.isLoggedIn
```

và hiển thị flow:

```text
User mở route riêng tư
-> Router kiểm tra auth
-> Nếu chưa login thì return /login
-> Sau login quay lại pendingLocation
```

Deep link lab gọi:

```dart
controller.simulate('myapp://qr/order_shop_001')
```

Sau đó `DeepLinkController` chuyển URI thành route nội bộ và gọi `router.go(fullPath)`.

## 21. Mapping code với 20 slide

| Slide | Nội dung | Code liên quan |
| --- | --- | --- |
| 1 | Giới thiệu A08 | Toàn project |
| 2 | Mục lục 5 phần | `README.md`, tài liệu này |
| 3 | Navigation là gì | `CanteenScreen`, `ProfileScreen`, `ShopHomeScreen` |
| 4 | Screen, Widget, Route, Stack | `CanteenScreen`, `features/*`, `app_router.dart` |
| 5 | Push và Pop | `CanteenScreen`, `Navigator.push`, `Navigator.pop`, `context.push`, `context.pop` |
| 6 | Quản lý route rõ ràng | `app_routes.dart` |
| 7 | Page, Route, MaterialPage | `MaterialPageRoute`, `GoRoute` |
| 8 | Truyền/nhận dữ liệu | `productId`, `orderId`, `added_to_cart` |
| 9 | MaterialApp routes | Demo dùng `MaterialApp.router` thay cho `MaterialApp routes` |
| 10 | HomePage await result | `_openProduct`, `_openNavigatorLab` |
| 11 | DetailsPage pop result | `_addToCart`, `_NavigatorLabDetailScreen` |
| 12 | UMT Product Detail | `ShopHomeScreen`, `ProductDetailScreen` |
| 13 | Vì sao cần Router 2.0 | `MaterialApp.router`, `GoRouter` |
| 14 | Thành phần Router 2.0 | `GoRouter`, `state`, `redirect`, `router.go` |
| 15 | MaterialApp.router | `app.dart` |
| 16 | Pages list, Parser, Observer | `go_router` thay thế boilerplate trực tiếp |
| 17 | go_router | `app_router.dart`, `pubspec.yaml` |
| 18 | context.go/push/pop | `CanteenScreen`, `MainShell`, `ShopHomeScreen`, `ProductDetailScreen` |
| 19 | Parameter, redirect, ShellRoute | `CanteenScreen`, `app_router.dart`, `main_shell.dart` |
| 20 | Deep linking | `CanteenScreen`, `deep_link_controller.dart`, `ProfileScreen` |

## 22. Luồng demo khi thuyết trình

Có thể demo theo thứ tự:

1. Mở app, chưa login nên bị redirect về `/login`.
2. Bấm `Đăng nhập`, app chuyển sang `/shop`.
3. Vào tab `A08 Lab`, bấm `push Detail`, `push Cart`, `push QR`, `pop` để giải thích stack.
4. Trong `A08 Lab`, chọn từng chip `context.go`, `context.push`, `context.pop`, `context.replace`.
5. Trong `A08 Lab`, bấm các URL mẫu để giải thích path/query parameter.
6. Trong `A08 Lab`, bấm deep link mẫu `myapp://shop/product/p001`.
7. Quay lại `/shop`, bấm sản phẩm `Gấu bông mascot UMT`, app mở `/shop/product/p001`.
8. Ở màn hình detail, chỉ khối `Route đang mở` để giải thích `state.pathParameters['id']`.
9. Bấm `Thêm vào giỏ`, màn hình detail `pop` result `added_to_cart`.
10. Shop nhận result và hiện SnackBar.
11. Chuyển tab `Giỏ hàng`, bấm `Thanh toán`, mở bottom sheet.
12. Bấm `Xác nhận thanh toán`, tạo order và mở `/qr/:orderId`.
13. Vào tab `Đơn hàng`, bấm `Xem QR nhận hàng`.
14. Vào tab `Tài khoản`, thử mini lab Navigator 1.0.

## 23. Các package trong pubspec

File: `pubspec.yaml`

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  go_router: ^14.2.0
  provider: ^6.1.1
  intl: ^0.19.0
  qr_flutter: ^4.1.0
  app_links: ^6.4.0
```

Ý nghĩa:

- `go_router`: route map, ShellRoute, redirect, path parameter.
- `qr_flutter`: hiển thị mã QR.
- `app_links`: nhận deep link từ Android/iOS.
- `intl`: có thể dùng cho format ngày/tiền trong mở rộng.
- `provider`: package state management phổ biến; demo hiện dùng `InheritedWidget` và `ChangeNotifier` trực tiếp để giữ code dễ đọc.

## 24. Kết luận

Demo này triển khai các ý chính của A08 bằng một luồng UMT Shop hoàn chỉnh:

- `Navigator 1.0`: hiểu nền tảng push/pop/result.
- `MaterialApp.router` + `go_router`: tổ chức route hiện đại theo Router 2.0.
- `context.go`: chuyển tab chính.
- `context.push`: mở màn hình chi tiết và QR.
- `context.pop(result)`: trả kết quả về màn hình trước.
- `redirect`: bảo vệ route cần đăng nhập.
- `ShellRoute`: bottom navigation dùng chung.
- `path parameter`: truyền `productId`, `orderId` qua URL.
- `deep link`: mở trực tiếp sản phẩm hoặc QR ticket từ URI.

Đây là cấu trúc phù hợp để dùng trong báo cáo/thuyết trình vì mỗi nội dung slide đều có một đoạn code minh họa cụ thể và một luồng UI trực quan.
