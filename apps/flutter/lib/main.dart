import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'screen.dart';
import 'store.dart';
import 'theme.dart';

/// The two things that need native code: the private files directory and the "ready" marker.
const platform = MethodChannel('pocket');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final store = Store(FileStorage(platform.invokeMethod<String>('filesDir').then((dir) => dir!)));
  store.load();
  runApp(PocketApp(store, onReady: () => platform.invokeMethod<void>('ready')));
}

class PocketApp extends StatelessWidget {
  const PocketApp(this.store, {super.key, this.onReady});

  final Store store;

  /// Called once, after the first frame that shows the list.
  final VoidCallback? onReady;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Pocket',
      color: Palette.light.accent,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, builder) =>
          PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
      home: PocketScreen(store, onReady: onReady),
    );
  }
}
