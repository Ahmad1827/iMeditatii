import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'classes_models.dart';

import 'theme_manager.dart';
import 'app_colors.dart';
import 'home_kit.dart';
import 'home_ambient.dart' show HomeSky, HomeScene;
import 'ui_components.dart' show StyleBuilder, Pb, PbButton, PbSize, PbAlert, PbAlertType;

class RetroBlock extends StatelessWidget {
  final Widget child;
  final Color? bgColor;
  final double padding;
  final double shadowOffset;
  final Color? borderColor;

  const RetroBlock({
    super.key,
    required this.child,
    this.bgColor,
    this.padding = 24.0,
    this.shadowOffset = 6.0,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = bgColor ?? AppColors.cardBg;
    final effectiveBorder = borderColor ?? AppColors.border;

    return Container(
      decoration: BoxDecoration(
        color: effectiveBg,
        border: Border.all(color: effectiveBorder, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(shadowOffset, shadowOffset),
            blurRadius: 0,
          ),
        ],
      ),
      padding: EdgeInsets.all(padding),
      child: child,
    );
  }
}

class RetroButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? bgColor;
  final Color? textColor;
  final bool isFullWidth;

  const RetroButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.bgColor,
    this.textColor,
    this.isFullWidth = false,
  });

  @override
  State<RetroButton> createState() => _RetroButtonState();
}

class _RetroButtonState extends State<RetroButton> {
  bool isPressed = false;
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final effectiveBg = widget.bgColor ?? AppColors.sunset;
    final effectiveTextColor = widget.textColor ?? Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => isPressed = true),
        onTapUp: (_) {
          setState(() => isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: widget.isFullWidth ? double.infinity : null,
          transform: Matrix4.translationValues(
            isPressed ? 4.0 : (isHovered ? -2.0 : 0.0),
            isPressed ? 4.0 : (isHovered ? -2.0 : 0.0),
            0,
          ),
          decoration: BoxDecoration(
            color: effectiveBg,
            border: Border.all(color: AppColors.border, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                offset: isPressed ? const Offset(0, 0) : const Offset(6, 6),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Text(
            widget.text.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: effectiveTextColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class ChooseRoleScreen extends StatefulWidget {
  final String uid;
  final String email;

  const ChooseRoleScreen({required this.uid, required this.email, super.key});

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  String _picked = 'student';
  String? _saving;
  String? _error;
  final GlobalKey _cardKey = GlobalKey();

  Future<void> _setRole(BuildContext context, String role) async {
    if (_saving != null) return;
    setState(() {
      _saving = role;
      _error = null;
    });
    try {
      // merge: never wipe the name / photo that may already be on the profile
      await FirebaseFirestore.instance.collection('users').doc(widget.uid).set({
        'email': widget.email,
        'role': role,
      }, SetOptions(merge: true));

      final landing = role == 'teacher' ? '/panou-profesor' : await Classes.studentLanding();
      if (!context.mounted) return;
      context.go(landing);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = null;
        _error = 'Nu am putut salva alegerea. Verifică internetul și încearcă din nou.';
      });
    }
  }

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StyleBuilder(builder: (context, s) => s.isClean ? _buildClean(context) : _buildRetro(context));
  }

  // ===========================================================================
  // CLEAN: the question on the sky, a card for each role with what it gets, and
  // where it leads beside the button.
  // ===========================================================================
  Widget _buildClean(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 720;

    Widget role(String value, IconData icon, String title, String text, List<String> gets) => _RoleCard(
          selected: _picked == value,
          icon: icon,
          title: title,
          text: text,
          gets: gets,
          onTap: () => setState(() => _picked = value),
        );
    final student = role('student', Icons.backpack_outlined, 'Sunt elev', 'Vreau să învăț și să exersez.',
        const ['Probleme cu verificare automată', 'Lecții pentru clasele IX–XII', 'Meditații 1 la 1 cu profesori verificați']);
    final teacher = role('teacher', Icons.school_outlined, 'Sunt profesor', 'Vreau să predau și să găsesc elevi.',
        const ['Profil public cu recenzii', 'Chat și lecții video cu tablă', 'Plăți direct în cont prin Stripe']);

    final next = Text(
      _picked == 'teacher'
          ? 'Mergi direct în panoul profesorului, unde îți vezi elevii și mesajele.'
          : 'Mergi la lista de materii, ca să-ți alegi primul profesor.',
      style: TextStyle(fontSize: 14.5, color: Pb.muted, height: 1.45),
    );
    final go = PbButton(
      text: _picked == 'teacher' ? 'Continuă ca profesor' : 'Continuă ca elev',
      size: PbSize.lg,
      fullWidth: isMobile,
      loading: _saving != null,
      onPressed: _saving != null ? null : () => _setRole(context, _picked),
    );

    final page = Column(
      key: _cardKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeTitle(
          narrow: isMobile,
          above: HomeBack(text: 'Înapoi', onTap: () => _back(context)),
          title: 'Cum vrei să folosești iMeditații?',
          text: '${widget.email.isEmpty ? '' : 'Contul tău: ${widget.email}. '}Poți schimba asta mai târziu din profil.',
        ),
        SizedBox(height: isMobile ? 20 : 28),
        if (isMobile) ...[student, const SizedBox(height: 12), teacher] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Expanded(child: student), const SizedBox(width: 16), Expanded(child: teacher)],
            ),
          ),
        const SizedBox(height: 16),
        HomeCard(
          padding: EdgeInsets.all(isMobile ? 16 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                PbAlert(type: PbAlertType.danger, icon: Icons.error_outline, child: Text(_error!, style: const TextStyle(fontSize: 14))),
                const SizedBox(height: 14),
              ],
              if (isMobile) ...[next, const SizedBox(height: 14), go] else
                Row(children: [Expanded(child: next), const SizedBox(width: 20), go]),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Pb.page,
      body: HomeSky(
        scene: HomeScene.fantasy,
        blockers: [_cardKey],
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 28, vertical: isMobile ? 24 : 40),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: HomeReveal(child: page)),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // RETRO — original layout
  // ===========================================================================
  Widget _buildRetro(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeNotifier,
      builder: (context, _, __) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            title: Text('INITIALIZE PROFILE', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
            backgroundColor: AppColors.bg,
            iconTheme: IconThemeData(color: AppColors.ink),
            elevation: 0,
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: Container(color: AppColors.border, height: 3),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.ink, size: 32),
              onPressed: () => _back(context),
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: RetroBlock(
                  bgColor: AppColors.cloud,
                  padding: 40,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sports_esports, size: 80, color: AppColors.ink),
                      const SizedBox(height: 24),
                      Text(
                        'SELECT YOUR CLASS',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.ink, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Are you here to master the system or to guide other players?',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMuted, height: 1.4),
                      ),
                      const SizedBox(height: 48),
                      RetroButton(
                        text: 'I AM A GUILD MASTER (TEACHER)',
                        bgColor: AppColors.sunset,
                        textColor: Colors.white,
                        isFullWidth: true,
                        onPressed: () => _setRole(context, 'teacher'),
                      ),
                      const SizedBox(height: 24),
                      RetroButton(
                        text: 'I AM A PLAYER (STUDENT)',
                        bgColor: AppColors.sky,
                        textColor: Colors.white,
                        isFullWidth: true,
                        onPressed: () => _setRole(context, 'student'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String text;
  final List<String> gets;
  final VoidCallback onTap;

  const _RoleCard({required this.selected, required this.icon, required this.title, required this.text, required this.gets, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final green = HomeInk.green;
    return Semantics(
      selected: selected,
      child: HomeTap(
        onTap: onTap,
        press: 0.98,
        builder: (h) => Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
          decoration: HomeDeco(
            color: selected ? Color.alphaBlend(HomeInk.solid.withOpacity(0.09), HomeInk.card) : (h ? Color.alphaBlend(HomeInk.hover, HomeInk.card) : null),
            edge: selected ? green : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 24, color: selected ? green : Pb.muted),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Pb.text, letterSpacing: -0.3))),
                  Icon(selected ? Icons.check_circle : Icons.circle_outlined, size: 22, color: selected ? green : Pb.inputBorder),
                ],
              ),
              const SizedBox(height: 6),
              Text(text, style: TextStyle(fontSize: 14.5, color: Pb.muted, height: 1.45)),
              const SizedBox(height: 14),
              for (final g in gets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(top: 3), child: Icon(Icons.check, size: 15, color: green)),
                      const SizedBox(width: 9),
                      Expanded(child: Text(g, style: TextStyle(fontSize: 14, color: Pb.text, height: 1.4))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
