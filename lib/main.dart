import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const ApplePayGatewayScreen(totalAmount: "",currency: ""),
    );
  }
}

class ApplePayGatewayScreen extends StatefulWidget {
  final String totalAmount;
  final String currency;

  const ApplePayGatewayScreen({
    super.key,
    required this.totalAmount,
    required this.currency,
  });

  @override
  State<ApplePayGatewayScreen> createState() => _ApplePayGatewayScreenState();
}

class _ApplePayGatewayScreenState extends State<ApplePayGatewayScreen> {
  bool isLoading = false;

  void _showApplePaySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ApplePayBottomSheet(
        totalAmount: widget.totalAmount,
        currency: widget.currency,
        onPay: () async {
          Navigator.pop(context);
          // await _handleApplePay();
        },
      ),
    );
  }

  // Future<void> _handleApplePay() async {
  //   setState(() => isLoading = true);
  //
  //   final result = await ApplePaySdkConfiguration()
  //       .getTapToken(widget.totalAmount, widget.currency);
  //
  //   setState(() => isLoading = false);
  //
  //   if (!mounted) return;
  //
  //   if (result['success'] == true) {
  //     // Process payment with token
  //     _processPayment(result['token']);
  //   } else {
  //     Navigator.pop(context); // Go back on cancel
  //   }
  // }

  Future<void> _processPayment(String token) async {
    // Your charge API call here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Payment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          // Order Summary Card
          _OrderSummaryCard(
            hotelCharge: 18.000,
            taxes: 2.500,
            currency: widget.currency,
          ),

          const SizedBox(height: 16),

          // Payment Method Card
          _PaymentMethodCard(onTap: _showApplePaySheet),

          const Spacer(),

          // Pay Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: _ApplePayButton(
              isLoading: isLoading,
              onPressed: _showApplePaySheet,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Order Summary ────────────────────────────────────────────────

class _OrderSummaryCard extends StatelessWidget {
  final double hotelCharge;
  final double taxes;
  final String currency;

  const _OrderSummaryCard({
    required this.hotelCharge,
    required this.taxes,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _row('Hotel stay (2 nights)', '$currency ${hotelCharge.toStringAsFixed(3)}'),
          _row('Taxes & fees', '$currency ${taxes.toStringAsFixed(3)}'),
          const Divider(height: 20),
          _row(
            'Total',
            '$currency ${(hotelCharge + taxes).toStringAsFixed(3)}',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              color: bold ? Colors.black : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Payment Method Card ──────────────────────────────────────────

class _PaymentMethodCard extends StatelessWidget {
  final VoidCallback onTap;

  const _PaymentMethodCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'apay',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Apple Pay', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text('Touch ID · Face ID', style: TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xFF34C759),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Apple Pay Bottom Sheet ───────────────────────────────────────

class ApplePayBottomSheet extends StatelessWidget {
  final String totalAmount;
  final String currency;
  final VoidCallback onPay;

  const ApplePayBottomSheet({
    super.key,
    required this.totalAmount,
    required this.currency,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 36, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Merchant info
          const Text(
            'Tathkarah',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const Text(
            'merchant.com.tathkarah.app',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),

          const Divider(height: 20),

          // Card row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  // Card visual
                  _CardChip(),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Visa Platinum', style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                        Text('•••• •••• •••• 4649', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                  Icon(Icons.face_retouching_natural, color: Colors.grey),
                ],
              ),
            ),
          ),

          // Amount
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total amount', style: TextStyle(fontSize: 14, color: Colors.grey)),
                Text(
                  '$currency $totalAmount',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          // Pay button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ApplePayButton(onPressed: onPay),
          ),

          // Cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF007AFF))),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─── Reusable Apple Pay Button ────────────────────────────────────

class _ApplePayButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const _ApplePayButton({required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Pay with ', style: TextStyle(color: Colors.white, fontSize: 15)),
            Text('', style: TextStyle(color: Colors.white, fontSize: 20)),
            Text(' Apple Pay', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ─── Card Chip Visual ─────────────────────────────────────────────

class _CardChip extends StatelessWidget {
  const _CardChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 26,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Center(
        child: Text('VISA', style: TextStyle(color: Color(0xFFe2c97e), fontSize: 8, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
