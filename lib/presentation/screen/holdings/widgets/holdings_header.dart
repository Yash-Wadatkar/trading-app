import 'package:material_ui/material_ui.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/string_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/screen/order_history/order_history_screen.dart';

class HoldingsHeader extends StatelessWidget {
  const HoldingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.xl,
        Space.sm,
        Space.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringManager.holdingsOverline,
                  style: StyleManager.overline.copyWith(
                    color: ColorManager.accent,
                  ),
                ),
                const SizedBox(height: Space.xs + Space.xxs),
                Text(StringManager.holdingsTitle, style: StyleManager.display),
              ],
            ),
          ),
          IconButton(
            tooltip: StringManager.orderHistory,
            onPressed: () => OrderHistoryScreen.open(context),
            icon: const Icon(
              Icons.receipt_long_outlined,
              color: ColorManager.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
