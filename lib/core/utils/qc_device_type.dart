import 'package:rk_cell/models/service_order_model.dart';

/// Label untuk memilih set QC di [PostRepairChecklistScreen].
String qcDeviceTypeLabel(ServiceOrderModel o) {
  final s = '${o.deviceBrand} ${o.deviceModel} ${o.deviceType}'.toLowerCase();
  if (s.contains('iphone') || s.contains('ipad') || s.contains('ios')) {
    return 'iPhone';
  }
  if (s.contains('laptop') || s.contains('pc')) {
    return 'Laptop';
  }
  return 'Android';
}
