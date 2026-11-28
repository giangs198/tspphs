class OrderInfo {
  const OrderInfo({
    required this.trackingNumber,
    this.orderId = '',
    this.buyerMessage = '',
    this.sellerMemo = '',
    this.productInfo = '',
    this.hasRefund = false,
    this.isPrintedRefund = false,
    this.refundStatus = '',
    this.refundProductInfo = '',
    this.pushTime,
    this.isTest = false,
  });

  factory OrderInfo.fromMap(Map<Object?, Object?> value) => OrderInfo(
    trackingNumber: '${value['trackingNumber'] ?? ''}'.trim().toUpperCase(),
    orderId: '${value['orderId'] ?? ''}',
    buyerMessage: '${value['buyerMessage'] ?? ''}',
    sellerMemo: '${value['sellerMemo'] ?? ''}',
    productInfo: '${value['productInfo'] ?? ''}',
    hasRefund: value['hasRefund'] == true,
    isPrintedRefund: value['isPrintedRefund'] == true,
    refundStatus: '${value['refundStatus'] ?? ''}',
    refundProductInfo: '${value['refundProductInfo'] ?? ''}',
    pushTime: value['pushTimeMilliseconds'] is num
        ? DateTime.fromMillisecondsSinceEpoch(
            (value['pushTimeMilliseconds']! as num).toInt(),
          )
        : DateTime.tryParse('${value['pushTime'] ?? ''}'),
    isTest: value['isTest'] == true,
  );

  final String trackingNumber;
  final String orderId;
  final String buyerMessage;
  final String sellerMemo;
  final String productInfo;
  final bool hasRefund;
  final bool isPrintedRefund;
  final String refundStatus;
  final String refundProductInfo;
  final DateTime? pushTime;
  final bool isTest;

  bool get hasRefundWarning {
    if (hasRefund) return true;
    if (!isPrintedRefund) return false;
    final Set<String> statuses = refundStatus
        .split(RegExp(r'[,，;；|]'))
        .map((String value) => value.trim().toUpperCase())
        .where((String value) => value.isNotEmpty)
        .toSet();
    return statuses.isEmpty ||
        statuses.any((String value) => value != 'NO_REFUND');
  }

  String get announcementSignature => <String>[
    trackingNumber,
    orderId,
    buyerMessage,
    sellerMemo,
    '$hasRefund',
    refundStatus,
    '$isPrintedRefund',
    refundProductInfo,
  ].join('|');

  String get refundStatusDisplay {
    final List<String> statuses = refundStatus
        .split(RegExp(r'[,，;；|]'))
        .map((String value) => value.trim().toUpperCase())
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (statuses.isEmpty) return 'Có yêu cầu hoàn tiền sau khi in, hãy kiểm tra thủ công';
    final List<String> descriptions = statuses
        .where((String value) => value != 'NO_REFUND')
        .map(
          (String value) => switch (value) {
            'WAIT_SELLER_AGREE' => 'Chờ người bán đồng ý hoàn tiền',
            'WAIT_BUYER_RETURN_GOODS' => 'Chờ người mua trả hàng',
            'WAIT_SELLER_CONFIRM_GOODS' => 'Chờ người bán xác nhận nhận hàng',
            'SUCCESS' => 'Đã hoàn tiền',
            'CLOSED' => 'Đã đóng yêu cầu hoàn tiền',
            _ =>
              value.contains(RegExp(r'[\u4e00-\u9fff]'))
                  ? value
                  : 'Trạng thái hoàn tiền không rõ ($value), hãy kiểm tra thủ công',
          },
        )
        .toSet()
        .toList(growable: false);
    return descriptions.isEmpty ? 'Không hoàn tiền' : descriptions.join(', ');
  }

  String get summary {
    if (hasRefundWarning) {
      return 'Hoàn tiền: $refundStatusDisplay';
    }
    if (buyerMessage.trim().isNotEmpty) return 'Lời nhắn người mua: ${buyerMessage.trim()}';
    if (sellerMemo.trim().isNotEmpty) return 'Ghi chú người bán: ${sellerMemo.trim()}';
    if (productInfo.trim().isNotEmpty) return 'Sản phẩm: ${productInfo.trim()}';
    return orderId.trim().isEmpty ? 'Đã khớp thông tin đơn' : 'Đơn hàng: ${orderId.trim()}';
  }

  List<({String label, String value})> get details =>
      <({String label, String value})>[
        if (trackingNumber.isNotEmpty) (label: 'Mã vận đơn', value: trackingNumber),
        if (orderId.trim().isNotEmpty) (label: 'Mã đơn hàng', value: orderId.trim()),
        if (buyerMessage.trim().isNotEmpty)
          (label: 'Lời nhắn người mua', value: buyerMessage.trim()),
        if (sellerMemo.trim().isNotEmpty)
          (label: 'Ghi chú người bán', value: sellerMemo.trim()),
        if (productInfo.trim().isNotEmpty)
          (label: 'Thông tin sản phẩm', value: productInfo.trim()),
        if (hasRefundWarning) (label: 'Trạng thái hoàn tiền', value: refundStatusDisplay),
        if (refundProductInfo.trim().isNotEmpty)
          (label: 'Sản phẩm hoàn tiền', value: refundProductInfo.trim()),
      ];

  List<({String text, bool warning})> get speechMessages => [
    if (hasRefundWarning) (text: 'Cảnh báo hoàn tiền: $refundStatusDisplay', warning: true),
    if (buyerMessage.trim().isNotEmpty)
      (text: 'Lời nhắn người mua: ${buyerMessage.trim()}', warning: false),
    if (sellerMemo.trim().isNotEmpty)
      (text: 'Ghi chú người bán: ${sellerMemo.trim()}', warning: false),
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'trackingNumber': trackingNumber,
    'orderId': orderId,
    'buyerMessage': buyerMessage,
    'sellerMemo': sellerMemo,
    'productInfo': productInfo,
    'hasRefund': hasRefund,
    'isPrintedRefund': isPrintedRefund,
    'refundStatus': refundStatus,
    'refundProductInfo': refundProductInfo,
    if (pushTime != null) 'pushTime': pushTime!.toIso8601String(),
  };
}
