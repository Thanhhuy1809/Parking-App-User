import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'constants/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ParkSmartApp());
}

class ParkSmartApp extends StatefulWidget {
  const ParkSmartApp({super.key});

  @override
  State<ParkSmartApp> createState() => _ParkSmartAppState();
}

class _ParkSmartAppState extends State<ParkSmartApp>
    with WidgetsBindingObserver {
  final FocusNode _rootFocusNode = FocusNode(debugLabel: 'root_app_focus');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rootFocusNode.dispose();
    super.dispose();
  }

  void _clearKeyboardState() {
    // Workaround for cases where the platform misses KeyUp events (common on desktop)
    // causing Flutter debug assertion: !_pressedKeys.containsKey(...)
    assert(() {
      // ignore: invalid_use_of_visible_for_testing_member
      HardwareKeyboard.instance.clearState();
      return true;
    }());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Clear on transitions that can lose/restore focus.
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.resumed:
        _clearKeyboardState();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      focusNode: _rootFocusNode,
      onFocusChange: (hasFocus) {
        if (!hasFocus) _clearKeyboardState();
      },
      child: MaterialApp(
        title: 'ParkSmart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
