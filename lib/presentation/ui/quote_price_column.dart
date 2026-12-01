import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/ui/change_label.dart';
import 'package:trading_app/presentation/ui/price_flash.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class QuotePriceColumn extends StatelessWidget {
  const QuotePriceColumn({super.key, required this.quote});

  final QuoteEntity quote;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        PriceFlash(
          quote: quote,
          text: Formatters.money(quote.ltp),
          style: StyleManager.price,
        ),
        const SizedBox(height: Space.xxs),
        Padding(
          padding: const EdgeInsets.only(right: Space.xs + Space.xxs),
          child: ChangeLabel(quote: quote),
        ),
      ],
    );
  }
}
