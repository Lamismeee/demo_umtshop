# A08 Navigation & Routing Demo

Demo Flutter nay minh hoa noi dung `A08 Navigating & Routing` bang bo UI UMT Shop:

- `Navigator 1.0`: mini lab trong man hinh `Tai khoan`
- `go_router`: route guard, shell bottom navigation, path parameter
- `Deep link`: mo phong `myapp://shop/product/p001` va `myapp://qr/order_shop_001`
- `QR flow`: Shop -> Detail -> Cart -> Checkout -> QR

## Cau truc chinh

- `lib/app/`: app root, router, scope, state
- `lib/features/`: tung man hinh theo nghiep vu
- `lib/shared/widgets/`: widget dung chung
- `lib/domain/models/`: model don gian cho demo

## De chay duoc app

Vi thu muc ban dau trong bai tap dang rong va moi truong terminal hien tai khong cho phep agent chay `flutter create`, ban can scaffold native folders mot lan:

```bash
flutter create .
flutter pub get
flutter run
```

Sau khi `flutter create .`, giu nguyen cac file trong `lib/` va `pubspec.yaml` ma agent da tao.
