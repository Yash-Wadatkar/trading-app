import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';

class StockIdentity extends StatelessWidget {
  const StockIdentity({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final stock = MarketCatalog.bySymbol(symbol);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          symbol,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: StyleManager.title,
        ),
        if (stock != null) ...[
          const SizedBox(height: Space.xxs),
          Text(
            stock.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: StyleManager.caption.copyWith(color: ColorManager.textMuted),
          ),
        ],
      ],
    );
  }
}
