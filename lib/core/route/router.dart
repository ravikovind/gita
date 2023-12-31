import 'package:flutter/material.dart';
import 'package:gita/pages/home.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter() {
    _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          name: '/',
          builder: (context, state) => const HomePage(),
        ),
      ],
    );
  }

  late final GoRouter _router;
  GoRouter get router => _router;
}

extension OfGoRouterState on GoRouterState {
  Widget get noMatch => const Scaffold(
        body: Center(
          child: Text('I think you are lost!'),
        ),
      );
}
