import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:ir_explorer/features/about/presentation/widgets/about_background.dart';
import 'package:ir_explorer/features/about/presentation/widgets/about_hero.dart';
import 'package:ir_explorer/features/about/presentation/widgets/about_vision_section.dart';
import 'package:ir_explorer/features/about/presentation/widgets/tech_pillars_section.dart';
import 'package:ir_explorer/features/about/presentation/widgets/signature_section.dart';

class AboutView extends StatefulWidget {
  const AboutView({super.key});

  @override
  State<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends State<AboutView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const AboutBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const AboutHero(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const AboutVisionSection()
                          .animate()
                          .fadeIn(delay: 400.ms, duration: 800.ms)
                          .slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 50),
                      const TechPillarsSection(),
                      const SizedBox(height: 50),
                      const SignatureSection().animate().fadeIn(delay: 1200.ms),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
