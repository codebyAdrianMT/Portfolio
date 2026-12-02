import 'package:flutter/material.dart';

class AppController extends ChangeNotifier {
  Locale _locale = const Locale('es');
  ThemeMode _mode = ThemeMode.system;
  final ValueNotifier<bool> introDone = ValueNotifier<bool>(false);

  Locale get locale => _locale;
  ThemeMode get mode => _mode;
  bool get isEnglish => _locale.languageCode == 'en';

  void toggleLocale() {
    _locale = isEnglish ? const Locale('es') : const Locale('en');
    notifyListeners();
  }

  void toggleTheme(Brightness current) {
    _mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void finishIntro() {
    if (!introDone.value) introDone.value = true;
  }

  @override
  void dispose() {
    introDone.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child})
    : super(notifier: controller);

  static AppController of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  }

  static AppController read(BuildContext context) {
    return context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
  }
}
