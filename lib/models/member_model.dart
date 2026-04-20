class MemberModel {
  const MemberModel({
    required this.id,
    required this.name,
    required this.whatsappRaw,
    required this.whatsappNormalized,
    this.address,
    this.qrToken,
    this.nfcUid,
  });

  final String id;
  final String name;
  final String whatsappRaw;
  final String whatsappNormalized;
  final String? address;
  final String? qrToken;
  final String? nfcUid;

  factory MemberModel.fromMap(Map<String, dynamic> m) {
    return MemberModel(
      id: m['id'] as String,
      name: (m['name'] as String?) ?? '',
      whatsappRaw: (m['whatsapp_raw'] as String?) ?? '',
      whatsappNormalized: (m['whatsapp_normalized'] as String?) ?? '',
      address: m['address'] as String?,
      qrToken: m['qr_token'] as String?,
      nfcUid: m['nfc_uid'] as String?,
    );
  }
}
