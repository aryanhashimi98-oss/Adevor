import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/navigation_bar.dart';

/// Landing page matching Upwork's homepage design
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Hero Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
                    color: const Color(0xFFF5F5F5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          Text(
                            'How work should work',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF222222),
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Forget the old rules. You can have the best people.\nRight now. Right here.',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: const Color(0xFF666666),
                                  fontWeight: FontWeight.normal,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 48),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: () => context.go('/login'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                ),
                                child: const Text('Get Started'),
                              ),
                              const SizedBox(width: 16),
                              OutlinedButton(
                                onPressed: () => context.go('/professionals'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                ),
                                child: const Text('Find Talent'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Features Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
                    color: Colors.white,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          Text(
                            'Browse talent by category',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 48),
                          Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: [
                              _CategoryCard(
                                title: 'Electrical',
                                description: 'Wiring, panels, safety',
                                icon: Icons.electrical_services,
                                onTap: () => context.go('/professionals?category=Electrical'),
                              ),
                              _CategoryCard(
                                title: 'Plumbing',
                                description: 'Bathrooms, kitchens, water systems',
                                icon: Icons.plumbing,
                                onTap: () => context.go('/professionals?category=Plumbing'),
                              ),
                              _CategoryCard(
                                title: 'HVAC',
                                description: 'Heating, cooling, ventilation',
                                icon: Icons.ac_unit,
                                onTap: () => context.go('/professionals?category=HVAC'),
                              ),
                              _CategoryCard(
                                title: 'Architecture',
                                description: 'Design, planning, permits',
                                icon: Icons.architecture,
                                onTap: () => context.go('/professionals?category=Architecture'),
                              ),
                              _CategoryCard(
                                title: 'Interior Design',
                                description: 'Color, space, materials',
                                icon: Icons.palette,
                                onTap: () => context.go('/professionals?category=Interior Design'),
                              ),
                              _CategoryCard(
                                title: 'General Contracting',
                                description: 'Full renovation services',
                                icon: Icons.build,
                                onTap: () => context.go('/professionals?category=General Contracting'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // How it works section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
                    color: const Color(0xFFF5F5F5),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        children: [
                          Text(
                            'How it works',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 48),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StepCard(
                                number: '1',
                                title: 'Post a job',
                                description: 'Describe your renovation needs',
                              ),
                              _StepCard(
                                number: '2',
                                title: 'Get proposals',
                                description: 'Receive quotes from professionals',
                              ),
                              _StepCard(
                                number: '3',
                                title: 'Hire & collaborate',
                                description: 'Work together to complete your project',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF666666),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _StepCard({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF666666),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
