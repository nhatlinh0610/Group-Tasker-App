import '../../index.dart';

class AppLifecycleManager extends StatefulWidget {
  final Widget child;

  const AppLifecycleManager({super.key, required this.child});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        print('📱 App resumed - streams sẽ tự động reconnect');
        break;
      case AppLifecycleState.paused:
        print('📱 App paused - giữ nguyên streams quan trọng');
        break;
      case AppLifecycleState.detached:
        print('📱 App detached - dispose tất cả streams');
        StreamManager().disposeAll();
        break;
      case AppLifecycleState.inactive:
        print('📱 App inactive');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
