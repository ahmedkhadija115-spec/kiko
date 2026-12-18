import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/kiko_logo.dart';
import '../widgets/responsive.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF9FCFF), Color(0xFFEAF7F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _Header(wide: wide),
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsivePadding(
                    child: Column(
                      children: [
                        _Hero(wide: wide),
                        const SizedBox(height: 48),
                        const _TrustStrip(),
                        const SizedBox(height: 52),
                        const _ServiceSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: wide ? 64 : 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          KikoLogo(onTap: () => Navigator.pushNamed(context, '/welcome')),
          const Spacer(),
          if (wide) ...[
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              child: const Text('Explore care'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Log in'),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Create account'),
            ),
          ] else
            IconButton(
              tooltip: 'Open login',
              onPressed: () => Navigator.pushNamed(context, '/login'),
              icon: const Icon(Icons.login_rounded),
            ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_rounded, color: AppColors.forest, size: 18),
              SizedBox(width: 7),
              Text(
                'Trusted healthcare, thoughtfully connected',
                style: TextStyle(
                  color: AppColors.forest,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Better care starts\nwith better clarity.',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 56 : 38,
            height: 1.06,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'KIKO CARE brings patients, clinicians, appointments, and '
          'hospital operations together in one calm, intelligent workspace.',
          style: TextStyle(color: AppColors.muted, fontSize: 17, height: 1.65),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Start your journey'),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: const Text('Explore dashboard'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.forest, size: 18),
            SizedBox(width: 8),
            Text('Secure by design'),
            SizedBox(width: 18),
            Icon(Icons.check_circle_rounded, color: AppColors.forest, size: 18),
            SizedBox(width: 8),
            Text('Care-focused'),
          ],
        ),
      ],
    );

    final visual = const _HeroVisual();
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: copy),
              const SizedBox(width: 64),
              Expanded(child: visual),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [copy, const SizedBox(height: 40), visual],
          );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.15,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD6E7FF), Color(0xFFCFF4EE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(36),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              'https://images.unsplash.com/photo-1538108149393-fbbd81895907'
              '?auto=format&fit=crop&w=1200&q=85',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.local_hospital_rounded,
                  size: 96,
                  color: AppColors.royal,
                ),
              ),
            ),
          ),
          Positioned(
            left: -14,
            bottom: 26,
            child: _FloatingCard(
              icon: Icons.favorite_rounded,
              title: 'Care quality',
              value: '98%',
              color: AppColors.royal,
            ),
          ),
          Positioned(
            right: -12,
            top: 30,
            child: _FloatingCard(
              icon: Icons.auto_awesome_rounded,
              title: 'AI insights',
              value: 'Live',
              color: AppColors.teal,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: .12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: const Wrap(
        alignment: WrapAlignment.spaceAround,
        runSpacing: 18,
        spacing: 34,
        children: [
          _Stat(value: '24/7', label: 'Care support'),
          _Stat(value: '50+', label: 'Specialists'),
          _Stat(value: '12k+', label: 'Happy patients'),
          _Stat(value: '99%', label: 'Secure records'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w900,
              fontSize: 24,
            ),
          ),
          Text(label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _ServiceSection extends StatelessWidget {
  const _ServiceSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Care, beautifully coordinated',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Everything your team needs, with the patient always at the center.',
          style: TextStyle(color: AppColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (_, constraints) {
            final count = constraints.maxWidth >= 850 ? 3 : 1;
            final itemWidth = (constraints.maxWidth - (count - 1) * 16) / count;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: const [
                _ServiceCard(
                  icon: Icons.person_search_rounded,
                  title: 'Patient journeys',
                  copy: 'See each patient story clearly from arrival to recovery.',
                  color: AppColors.royal,
                ),
                _ServiceCard(
                  icon: Icons.calendar_month_rounded,
                  title: 'Smart scheduling',
                  copy: 'Plan appointments and resources with confidence.',
                  color: AppColors.teal,
                ),
                _ServiceCard(
                  icon: Icons.insights_rounded,
                  title: 'Actionable insights',
                  copy: 'Turn operational data into better care decisions.',
                  color: AppColors.forest,
                ),
              ].map((card) => SizedBox(width: itemWidth, child: card)).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.copy,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String copy;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              copy,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
