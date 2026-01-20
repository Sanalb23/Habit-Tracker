import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

class PageTransitions {
  static PageTransition sizePageTransition(Widget child) => PageTransition(
    type: PageTransitionType.size,
    alignment: Alignment.bottomCenter,
    child: child,
  );
}
