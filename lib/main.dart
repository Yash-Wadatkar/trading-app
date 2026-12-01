import 'package:material_ui/material_ui.dart';
import 'package:trading_app/common/di/injection.dart';
import 'package:trading_app/trading_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const TradingApp());
}
