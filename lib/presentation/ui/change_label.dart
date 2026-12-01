import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/entity/quote_entity.dart';
import 'package:trading_app/presentation/manager/color_manager.dart';
import 'package:trading_app/presentation/manager/style_manager.dart';
import 'package:trading_app/presentation/utils/formatters.dart';

class ChangeLabel extends StatelessWidget {
  const ChangeLabel({super.key, required this.quote, this.style});

  final QuoteEntity quote;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = ColorManager.forChange(quote.change);
    final change = Formatters.money(
      quote.change,
      withSymbol: false,
      withPlus: true,
    );
    final percent = Formatters.percent(quote.changeBasisPoints);
    return Text(
      '$change  $percent',
      maxLines: 1,
      style: (style ?? StyleManager.priceSmall).copyWith(color: color),
    );
  }
}
