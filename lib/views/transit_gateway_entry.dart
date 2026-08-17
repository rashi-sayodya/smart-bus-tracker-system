import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';
import 'command_center_dashboard.dart';
import 'passenger_dock_scaffold.dart';

class TransitGatewayEntry extends StatefulWidget {
  const TransitGatewayEntry({super.key});

  @override
  State<TransitGatewayEntry> createState() => _TransitGatewayEntryState();
}

class _TransitGatewayEntryState extends State<TransitGatewayEntry> {
  bool _isRegistrationMode = false;
  bool _isProcessing = false;
  bool _hideSecret = true;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String _selectedRole = 'passenger';
  final TransitSessionManager _sessionManager = TransitSessionManager();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleAuthentication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      if (_isRegistrationMode) {
        await _sessionManager.registerAccount(
          fullName: _nameCtrl.text,
          emailAddress: _emailCtrl.text,
          passwordSecret: _passwordCtrl.text,
          accountRole: _selectedRole,
        );
      } else {
        await _sessionManager.authenticateUser(
          emailAddress: _emailCtrl.text,
          passwordSecret: _passwordCtrl.text,
        );
      }

      if (!mounted) return;

      final user = _sessionManager.activeUser;
      if (user != null) {
        final role = await _sessionManager.fetchRoleForUid(user.uid);
        if (!mounted) return;

        if (role == 'admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CommandCenterDashboard()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const PassengerDockScaffold()),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: TransitThemePalette.coralAlert,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: TransitThemePalette.appBgGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: TransitThemePalette.surfaceElevated.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                      border: Border.all(color: TransitThemePalette.cyanPulse.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(
                      Icons.directions_bus_filled_rounded,
                      size: 42,
                      color: TransitThemePalette.cyanPulse,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'TransitPulse Gateway',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: TransitThemePalette.textMain,
                    ),
                  ),
                  Text(
                    _isRegistrationMode ? 'Register passenger or operator account' : 'Sign in to access live transit system',
                    style: const TextStyle(color: TransitThemePalette.textDim, fontSize: 13),
                  ),

                  const SizedBox(height: 28),

                  // Mode Segment Bar
                  Container(
                    decoration: BoxDecoration(
                      color: TransitThemePalette.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF26354A)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isRegistrationMode = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !_isRegistrationMode ? TransitThemePalette.cyanPulse : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Sign In',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  color: !_isRegistrationMode ? const Color(0xFF050912) : TransitThemePalette.textSub,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isRegistrationMode = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _isRegistrationMode ? TransitThemePalette.cyanPulse : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Create Account',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  color: _isRegistrationMode ? const Color(0xFF050912) : TransitThemePalette.textSub,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Form Container
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: TransitThemePalette.surfaceCard,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_isRegistrationMode) ...[
                            Text(
                              'Full Name',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: TransitThemePalette.textSub,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _nameCtrl,
                              style: const TextStyle(color: TransitThemePalette.textMain),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline, color: TransitThemePalette.cyanPulse),
                                hintText: 'Enter full name',
                              ),
                              validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                            ),
                            const SizedBox(height: 16),

                            Text(
                              'Account Role',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: TransitThemePalette.textSub,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Passenger'),
                                    selected: _selectedRole == 'passenger',
                                    selectedColor: TransitThemePalette.cyanPulse.withValues(alpha: 0.2),
                                    side: BorderSide(
                                      color: _selectedRole == 'passenger' ? TransitThemePalette.cyanPulse : const Color(0xFF26354A),
                                    ),
                                    labelStyle: TextStyle(
                                      color: _selectedRole == 'passenger' ? TransitThemePalette.cyanPulse : TransitThemePalette.textDim,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    onSelected: (_) => setState(() => _selectedRole = 'passenger'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Admin'),
                                    selected: _selectedRole == 'admin',
                                    selectedColor: TransitThemePalette.amberSignal.withValues(alpha: 0.2),
                                    side: BorderSide(
                                      color: _selectedRole == 'admin' ? TransitThemePalette.amberSignal : const Color(0xFF26354A),
                                    ),
                                    labelStyle: TextStyle(
                                      color: _selectedRole == 'admin' ? TransitThemePalette.amberSignal : TransitThemePalette.textDim,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    onSelected: (_) => setState(() => _selectedRole = 'admin'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],

                          Text(
                            'Email Address',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: TransitThemePalette.textSub,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: TransitThemePalette.textMain),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.email_outlined, color: TransitThemePalette.cyanPulse),
                              hintText: 'name@example.com',
                            ),
                            validator: (v) => v == null || !v.contains('@') ? 'Valid email required' : null,
                          ),

                          const SizedBox(height: 16),

                          Text(
                            'Password',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: TransitThemePalette.textSub,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _hideSecret,
                            style: const TextStyle(color: TransitThemePalette.textMain),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.lock_outline, color: TransitThemePalette.cyanPulse),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _hideSecret ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: TransitThemePalette.textDim,
                                ),
                                onPressed: () => setState(() => _hideSecret = !_hideSecret),
                              ),
                              hintText: '••••••••',
                            ),
                            validator: (v) => v == null || v.length < 6 ? 'Minimum 6 characters required' : null,
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isProcessing ? null : _handleAuthentication,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isRegistrationMode ? TransitThemePalette.emeraldNeon : TransitThemePalette.cyanPulse,
                              ),
                              child: _isProcessing
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF050912)),
                                      ),
                                    )
                                  : Text(
                                      _isRegistrationMode ? 'Register Account' : 'Authenticate',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF050912),
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
