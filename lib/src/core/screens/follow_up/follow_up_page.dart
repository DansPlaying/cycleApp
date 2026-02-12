import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:cycleapp/src/core/widgets/follow_up/follow_up.dart';

@RoutePage()
class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FollowUp(date: DateTime.now()),
      ),
    );
  }
}