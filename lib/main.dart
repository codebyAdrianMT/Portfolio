import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'app.dart';

void main() {
  VisibilityDetectorController.instance.updateInterval = const Duration(milliseconds: 60);
  runApp(const PortfolioApp());
}
