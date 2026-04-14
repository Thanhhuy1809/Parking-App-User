import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/backend/parking_session_dto.dart';
import '../models/backend/reservation_payment_dto.dart';
import 'main_navigation.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final ParkingSessionDto session;
  final ReservationPaymentDto? payment;

  const PaymentSuccessScreen({super.key, required this.session, this.payment});

  String _formatTime(DateTime? value) {
    if (value == null) return '--:--';
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '--/--/----';
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  String _formatDuration(DateTime? from, DateTime? to) {
    if (from == null) return '--';
    final end = (to ?? DateTime.now()).toLocal();
    final start = from.toLocal();
    var diff = end.difference(start);
    if (diff.isNegative) diff = Duration.zero;
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (h > 0) return '$h giờ ${m.toString().padLeft(2, '0')} phút';
    return '$m phút';
  }

  String _formatCurrency(num value) {
    final digits = value.round().toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return '$formattedđ';
  }

  void _goHome(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => _goHome(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Green checkmark
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 52),
            ),
            const SizedBox(height: 24),
            const Text(
              'Thanh toán thành công!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text('🎉', style: TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            const Text(
              'Cảm ơn bạn đã sử dụng ParkSmart',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),

            // Invoice card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 22,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Hóa đơn điện tử',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildInvoiceRow('Biển số', session.licensePlate),
                  const SizedBox(height: 14),
                  _buildInvoiceRow(
                    'Thời gian',
                    '${_formatTime(session.timeIn)} → ${_formatTime(session.timeOut ?? DateTime.now())}',
                    subtitle: '(${_formatDate(session.timeIn)})',
                  ),
                  const SizedBox(height: 14),
                  _buildInvoiceRow(
                    'Thời gian gửi',
                    _formatDuration(session.timeIn, session.timeOut),
                  ),
                  const SizedBox(height: 14),
                  _buildInvoiceRow(
                    'Mã GD',
                    payment?.transactionId ?? payment?.paymentCode ?? '--',
                  ),
                  const SizedBox(height: 14),
                  _buildInvoiceRow(
                    'Thanh toán qua',
                    (payment?.bankCode ?? '').isNotEmpty
                        ? '${payment!.bankCode} QR'
                        : 'SePay QR',
                  ),
                  const SizedBox(height: 14),
                  _buildInvoiceRow(
                    'Số tiền',
                    _formatCurrency(payment?.amount ?? session.amount),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Download invoice button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download, size: 20),
                label: const Text(
                  'Tải hóa đơn',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Go home button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => _goHome(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'VỀ TRANG CHỦ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceRow(String label, String value, {String? subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
