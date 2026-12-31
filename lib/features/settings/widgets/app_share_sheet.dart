import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/utils/constants/app_constants.dart';
import 'package:thekr_app/core/utils/constants/app_assets.dart';
import 'package:thekr_app/core/widgets/widgets.dart';
import 'package:thekr_app/core/services/share_service.dart';
import 'package:thekr_app/core/utils/constants/app_icons.dart';
import 'package:thekr_app/features/settings/widgets/app_qr_code.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

class AppShareSheet extends StatelessWidget {
  const AppShareSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.corners.xl),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -50,
            left: -50,
            child: Opacity(
              opacity: 0.05,
              child: Image.asset(AppAssets.bg, width: 250.w),
            ),
          ),

          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(context.insets.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: context.insets.lg),
                    decoration: BoxDecoration(
                      color: context.colors.textSecondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(context.corners.sm),
                    ),
                  ),

                  Text(
                    context.l10n.shareTheApp,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: context.insets.lg),

                  // QR Code Container
                  Container(
                    padding: EdgeInsets.all(context.insets.md),
                    decoration: BoxDecoration(
                      color: context.colors.background,
                      borderRadius: BorderRadius.circular(context.corners.xl),
                      boxShadow: context.shadows.medium,
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(context.corners.md),
                          child: AppQrCode(size: 160.w),
                        ),
                        SizedBox(height: context.insets.sm),
                        Text(
                          context.l10n.shareScanQr,
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.insets.lg),

                  Text(
                    context.l10n.shareAppHint,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: context.insets.lg),

                  AppButton(
                    text: context.l10n.shareAppNow,
                    icon: AppIcons.share,
                    onTap: () {
                      Navigator.pop(context);
                      ShareService.shareAsText(
                        context,
                        '',
                        AppConstants.shareMessage,
                        includeSignature: false,
                      );
                    },
                  ),

                  SizedBox(height: context.insets.sm),

                  AppButton(
                    text: context.l10n.copyLink,
                    icon: HugeIcons.strokeRoundedCopy01,
                    variant: AppButtonVariant.outline,
                    onTap: () {
                      Clipboard.setData(
                        const ClipboardData(text: AppConstants.playStoreUrl),
                      );
                      Navigator.pop(context);
                      showToast(text: context.l10n.shareLinkCopied);
                    },
                  ),

                  SizedBox(height: MediaQuery.of(context).padding.bottom + 8.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
