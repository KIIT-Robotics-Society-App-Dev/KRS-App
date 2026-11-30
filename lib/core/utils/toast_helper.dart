import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized toast utility so presentation layers keep consistent styling.
abstract final class ToastHelper {
  static Future<void> show(
    String message, {
    Color backgroundColor = const Color(0xff194DA6),
    Color textColor = Colors.white,
    Toast toastLength = Toast.LENGTH_SHORT,
  }) async {
    try {
      await Fluttertoast.showToast(
        msg: message,
        toastLength: toastLength,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: backgroundColor,
        textColor: textColor,
        fontSize: 16.0,
      );
    } catch (_) {
      // Ignore platform channel failures in headless test environments.
    }
  }

  static Future<void> success(String message, {bool long = false}) {
    return show(
      message,
      backgroundColor: Colors.green,
      toastLength: long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
    );
  }

  static Future<void> error(String message, {bool long = true}) {
    return show(
      message,
      backgroundColor: Colors.red,
      toastLength: long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
    );
  }

  static Future<void> info(String message, {bool long = false}) {
    return show(
      message,
      backgroundColor: const Color(0xff194DA6),
      toastLength: long ? Toast.LENGTH_LONG : Toast.LENGTH_SHORT,
    );
  }
}
