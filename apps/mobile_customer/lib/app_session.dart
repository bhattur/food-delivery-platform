import 'package:flutter/widgets.dart';

class SessionUser {
  const SessionUser({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
  });

  final String id;
  final String role;
  final String fullName;
  final String email;
}

class AppSession extends ChangeNotifier {
  String? accessToken;
  SessionUser? user;

  bool get isAuthenticated => accessToken != null && user != null;

  void signIn({
    required String token,
    required SessionUser sessionUser,
  }) {
    accessToken = token;
    user = sessionUser;
    notifyListeners();
  }

  void signOut() {
    accessToken = null;
    user = null;
    notifyListeners();
  }
}

class SessionScope extends InheritedNotifier<AppSession> {
  const SessionScope({
    super.key,
    required AppSession session,
    required super.child,
  }) : super(notifier: session);

  static AppSession of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SessionScope>();
    assert(scope != null, 'SessionScope not found in widget tree');
    return scope!.notifier!;
  }
}
