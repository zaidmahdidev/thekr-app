import 'package:thekr_app/core/widgets/arabic_only_notice.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_scaffold.dart';
import 'package:thekr_app/features/asma_allah/data/asma_allah_data.dart';
import 'package:thekr_app/features/asma_allah/widgets/asma_allah_grid_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/widgets/base_app_bar.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';

@RoutePage()
class AsmaAllahScreen extends ConsumerWidget {
  const AsmaAllahScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: BaseAppBar(
        title: context.l10n.qTheBeautifulNamesOfAllah,
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // Quranic Verse Header
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                top: context.insets.xl,
                bottom: context.insets.lg,
                left: context.insets.lg,
                right: context.insets.lg,
              ),
              child: Column(
                children: [
                  const ArabicOnlyNotice(),
                  Text(
                    'وَلِلَّهِ الْأَسْمَاءُ الْحُسْنَىٰ فَادْعُوهُ بِهَا',
                    textAlign: TextAlign.center,
                    style: context.textStyles.titleLarge?.copyWith(
                      color: context.colors.primary,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: context.insets.sm),
                  Container(
                    width: 40.w,
                    height: 2.h,
                    decoration: BoxDecoration(
                      color: context.colors.secondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(context.corners.sm),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Grid of Names
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.insets.md),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 1,
                crossAxisSpacing: context.insets.sm,
                mainAxisSpacing: context.insets.sm,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                return AsmaAllahGridItem(item: asmaAllahList[index]);
              }, childCount: asmaAllahList.length),
            ),
          ),

          // Bottom spacing to respect design system
          SliverToBoxAdapter(child: SizedBox(height: context.insets.xl)),
        ],
      ),
    );
  }
}
