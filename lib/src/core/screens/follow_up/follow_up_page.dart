import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';

@RoutePage()
class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SafeArea(child: Text('Follow Up')
      ),
    );
  }
}