class PaymentDetails {
  final String bankCode;
  final String accountNumber;
  final String holderName;

  PaymentDetails({
    required this.bankCode,
    required this.accountNumber,
    required this.holderName,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) {
    return PaymentDetails(
      bankCode: json['bankCode'] ?? '',
      accountNumber: json['accountNumber'] ?? '',
      holderName: json['holderName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankCode': bankCode,
      'accountNumber': accountNumber,
      'holderName': holderName,
    };
  }
}
