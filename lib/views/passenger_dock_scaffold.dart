import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../style/transit_theme_palette.dart';
import 'boarding_pass_vault.dart';
import 'explorer_discovery_tab.dart';
import 'member_account_tab.dart';

class PassengerDockScaffold extends StatefulWidget {
  const PassengerDockScaffold({super.key});

  @override
  State<PassengerDockScaffold> createState() => _PassengerDockScaffoldState();
}

class _PassengerDockScaffoldState extends State<PassengerDockScaffold> {
  int _activeNavIndex = 0;

  final List<Widget> _views = const [
    ExplorerDiscoveryTab(),
    BoardingPassVault(),
    MemberAccountTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      body: IndexedStack(
        index: _activeNavIndex,
        children: _views,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: TransitThemePalette.surfaceCard.withValues(alpha: 0.95),
          border: const Border(top: BorderSide(color: Color(0xFF1E293B))),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDockButton(0, Icons.explore_rounded, 'Discover'),
              _buildDockButton(1, Icons.confirmation_number_rounded, 'Pass Vault'),
              _buildDockButton(2, Icons.person_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDockButton(int index, IconData icon, String label) {
    final isSelected = _activeNavIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeNavIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? TransitThemePalette.cyanPulse.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? TransitThemePalette.cyanPulse.withValues(alpha: 0.4) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? TransitThemePalette.cyanPulse : TransitThemePalette.textDim,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: TransitThemePalette.cyanPulse,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
