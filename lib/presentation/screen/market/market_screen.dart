import 'package:material_ui/material_ui.dart';
import 'package:trading_app/domain/resource/constant/market_catalog.dart';
import 'package:trading_app/presentation/manager/dimens.dart';
import 'package:trading_app/presentation/screen/market/widgets/market_header.dart';
import 'package:trading_app/presentation/screen/market/widgets/market_row.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const stocks = MarketCatalog.stocks;
    return CustomScrollView(
      key: const PageStorageKey('market'),
      slivers: [
        const SliverToBoxAdapter(child: MarketHeader()),
        const SliverToBoxAdapter(child: Divider()),
        SliverList.separated(
          itemCount: stocks.length,
          itemBuilder: (_, index) => MarketRow(stock: stocks[index]),
          separatorBuilder: (_, _) =>
              const Divider(indent: Space.lg, endIndent: Space.lg),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Space.xl)),
      ],
    );
  }
}
