# A08 Navigation & Routing Demo

Demo Flutter nay minh hoa noi dung `A08 Navigating & Routing` bang bo UI UMT Shop:

- `Navigator 1.0`: mini lab trong man hinh `Tai khoan`
- `Navigator 2.0`: demo rieng bang `RouterDelegate`, `RouteInformationParser`, `MaterialPage`
- `go_router`: route guard, shell bottom navigation, path parameter
- `Deep link`: mo phong `myapp://shop/product/p001` va `myapp://qr/order_shop_001`
- `QR flow`: Shop -> Detail -> Cart -> Checkout -> QR
- `A08 Lab`: tab truc quan hoa stack push/pop, route map, go/push/pop, parameter, redirect va deep link

## Cau truc chinh

- `lib/app/`: app root, router, scope, state
- `lib/features/`: tung man hinh theo nghiep vu
- `lib/shared/widgets/`: widget dung chung
- `lib/domain/models/`: model don gian cho demo

## Tab A08 Lab

Tab thu 3 tren bottom navigation la noi demo noi dung slide:

- Khung bat buoc: Navigator 1.0, Navigator 2.0, go_router, Deep link
- Nut chay that: `Run Navigator 1.0`, `Run Navigator 2.0`, `Run go_router pop`, `Run deep link QR`
- Navigator stack: push/pop cac route dang the
- Navigator 2.0 lab: mo route `/navigator2-lab` de xem RouterDelegate dieu khien Page stack
- go_router commands: so sanh `context.go`, `context.push`, `context.pop`, `context.replace`
- go_router pop lab: mo route `/go-router-pop-lab` bang `context.push`, dong bang `context.pop(result)`
- Route map UMT: `/login`, `/shop`, `/cart`, `/orders`, `/qr/:orderId`
- Parameter lab: tach `productId`, `orderId`, `date`
- Redirect lab: chua login thi ve `/login`, sau login quay lai route cu
- Deep link simulator: bam nut mo `myapp://shop/product/p001` hoac `myapp://qr/order_shop_001`

## De chay duoc app

Vi thu muc ban dau trong bai tap dang rong va moi truong terminal hien tai khong cho phep agent chay `flutter create`, ban can scaffold native folders mot lan:

```bash
flutter create .
flutter pub get
flutter run
```

Sau khi `flutter create .`, giu nguyen cac file trong `lib/` va `pubspec.yaml` ma agent da tao.
