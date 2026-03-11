// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;

Future<bool> ensureGoogleMapsLoaded(String apiKey) async {
  if (apiKey.isEmpty) {
    return false;
  }

  final existing = html.document.getElementById('google-maps-script');
  if (existing != null) {
    return true;
  }

  final completer = Completer<bool>();
  final script = html.ScriptElement()
    ..id = 'google-maps-script'
    ..async = true
    ..defer = true
    ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey';

  script.onLoad.first.then((_) {
    if (!completer.isCompleted) {
      completer.complete(true);
    }
  });
  script.onError.first.then((_) {
    if (!completer.isCompleted) {
      completer.complete(false);
    }
  });

  html.document.head?.append(script);
  return completer.future;
}
