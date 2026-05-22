import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Stub Home shell modeled on /screens_download/mobile_home/Today's Farm Work.png.
/// The real "Today's Farm Work" implementation lands alongside the activity
/// logging feature.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gitako',
          style: TextStyle(
            color: GitakoColors.brand,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(GitakoSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good morning',
              style: TextStyle(color: GitakoColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: GitakoSpacing.xs),
            const Text(
              "Today's Farm Work",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: GitakoSpacing.lg),
            Container(
              padding: const EdgeInsets.all(GitakoSpacing.lg),
              decoration: BoxDecoration(
                color: GitakoColors.brandDeep,
                borderRadius: BorderRadius.circular(GitakoRadius.lg),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "TODAY'S FARM WORK",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: GitakoSpacing.sm),
                  Text(
                    '0/0 done · ready to start',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Center(
              child: Text(
                'Real home implementation comes with the Activity feature.\nThis is the Weeks 1–2 scaffold.',
                textAlign: TextAlign.center,
                style: TextStyle(color: GitakoColors.textSecondary),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: GitakoColors.brandDeep,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Records'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Money'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}
