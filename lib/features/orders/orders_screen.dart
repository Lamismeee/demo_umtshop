import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/demo_scope.dart';
import '../../app/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../domain/models/demo_order.dart';
import '../../shared/widgets/ui_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const AppTitle('Đơn hàng', size: 20),
            bottom: TabBar(
              controller: _controller,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
              tabs: const [
                Tab(text: 'Đang xử lý'),
                Tab(text: 'Lịch sử'),
              ],
            ),
          ),
          body: AppBackground(
            child: TabBarView(
              controller: _controller,
              children: [
                _OrdersList(orders: store.activeOrders),
                _OrdersList(orders: store.historyOrders, showCancel: false),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({
    required this.orders,
    this.showCancel = true,
  });

  final List<DemoOrder> orders;
  final bool showCancel;

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;
    if (orders.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu đơn hàng'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shopping_bag, size: 18, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Shop',
                    style: TextStyle(
                      color: AppTheme.secondary,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const Spacer(),
                  StatusChip(
                    text: _statusText(order.status),
                    color: _statusColor(order.status),
                  ),
                ],
              ),
              const Divider(height: 18),
              for (final line in order.summaryLines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(line, style: const TextStyle(color: Colors.black87)),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    formatVnd(order.total),
                    style: const TextStyle(
                      color: AppTheme.accent,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Text(order.createdAtLabel, style: const TextStyle(color: AppTheme.muted)),
                ],
              ),
              const SizedBox(height: 12),
              PrimaryPillButton(
                text: 'Xem QR nhận hàng',
                onPressed: () => context.push(AppRoutes.qrTicket(order.id)),
              ),
              if (showCancel && order.status == OrderStatus.placed) ...[
                const SizedBox(height: 10),
                PrimaryPillButton(
                  text: 'Huỷ đơn',
                  backgroundColor: AppTheme.accent,
                  onPressed: () => store.cancelOrder(order.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.completed:
        return 'Hoàn thành';
      case OrderStatus.cancelled:
        return 'Đã huỷ';
      case OrderStatus.placed:
        return 'Đã đặt';
    }
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.completed:
        return AppTheme.success;
      case OrderStatus.cancelled:
        return AppTheme.accent;
      case OrderStatus.placed:
        return const Color(0xFF44B7DF);
    }
  }
}
