class DemoOrder {
  DemoOrder({
    required this.id,
    required this.summaryLines,
    required this.total,
    required this.createdAtLabel,
    required this.qrCode,
    this.status = OrderStatus.placed,
  });

  final String id;
  final List<String> summaryLines;
  final int total;
  final String createdAtLabel;
  final String qrCode;
  OrderStatus status;
}

enum OrderStatus {
  placed,
  completed,
  cancelled,
}
