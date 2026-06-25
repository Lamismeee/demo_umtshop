import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/demo_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class QrTicketScreen extends StatelessWidget {
  const QrTicketScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;
    final order = store.orderById(orderId);
    final qrCode = order?.qrCode ?? 'SHOP-$orderId';

    return Scaffold(
      appBar: AppBar(title: const AppTitle('Mã QR nhận hàng', size: 20)),
      body: AppBackground(
        child: Column(
          children: [
            const Spacer(),
            AppCard(
              margin: const EdgeInsets.symmetric(horizontal: 34),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: Column(
                children: [
                  const AppTitle('Quét mã để nhận hàng', size: 18, color: AppTheme.primary),
                  const SizedBox(height: 18),
                  QrImageView(
                    data: qrCode,
                    size: 210,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppTheme.primary,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FD),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      qrCode,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Đưa mã này cho nhân viên khi nhận hàng.\nMỗi mã chỉ sử dụng được một lần.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              color: AppTheme.success,
              padding: const EdgeInsets.all(12),
              child: const Text(
                'Đặt hàng thành công!',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
