import 'package:bttvstickers/constants.dart';
import 'package:bttvstickers/routes.dart' as routes;
import 'package:material_ui/material_ui.dart';

Route createRoute(routes.Route route) {
  if (route.overlay) {
    return PageRouteBuilder(
      opaque: false,
      transitionDuration: kOverlayRouteTime,
      reverseTransitionDuration: kOverlayRouteTime,
      pageBuilder: (context, animation, secondaryAnimation) =>
          route.builder(context),
    );
  }
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) =>
        route.builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      var begin = route.transitionSettings?.startPosition ?? Offset.zero;
      var end = Offset.zero;
      var curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}
