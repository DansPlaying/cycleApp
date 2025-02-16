import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class AuthenticatedRouterPage extends StatelessWidget {
  const AuthenticatedRouterPage({super.key});

  @override
  Widget build(BuildContext context) {  
    return Scaffold(
      body: SafeArea(child: Text('Authentication')),
    );
  }
}
