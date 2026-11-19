import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import '../../core/constants/dimensions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/transaction.dart';
import '../../l10n/app_translations.dart';

class DeleteConfirmModal extends StatelessWidget {
  final Transaction transaction;
  final String language;
  final VoidCallback onConfirm;

  const DeleteConfirmModal({
    super.key,
    required this.transaction,
    required this.language,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppPalette.destructive.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(FeatherIcons.trash2, size: 16, color: AppPalette.destructive),
              ),
              const SizedBox(width: 10),
              Text(
                AppTranslations.get('delete_confirm_title', language),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          RichText(
            text: TextSpan(
              style: TextStyle(fontSize: 13, height: 1.5, color: colors.textMuted),
              children: [
                TextSpan(text: '${AppTranslations.get('delete_confirm_msg', language)} '),
                TextSpan(
                  text: '“${transaction.title}” ',
                  style: TextStyle(fontWeight: FontWeight.w700, color: colors.textPrimary),
                ),
                TextSpan(
                  text: '(₹${CurrencyFormatter.formatNumber(transaction.amount.round())})',
                  style: TextStyle(fontWeight: FontWeight.w700, color: colors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  AppTranslations.get('cancel_btn', language),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textMuted),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppPalette.destructive,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(FeatherIcons.trash2, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      AppTranslations.get('delete_btn', language),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
