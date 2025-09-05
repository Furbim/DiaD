// car_widget.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'vehicle_widget.dart';

/// CarWidget é uma implementação concreta de PalestraWidget
/// para representar automóveis, agora com o novo design.
class CarWidget extends PalestraWidget {
  final int doors;
  final String transmission;

  const CarWidget({
    super.key,
    required super.name,
    required super.price,
    required super.description,
    required super.imageUrl,
    required super.onTap,
    required this.doors,
    required this.transmission,
  });

  /// Constrói os widgets que exibem as informações específicas do carro:
  /// número de portas e tipo de transmissão, com o novo design de "selo de vidro".
  @override
  Widget buildSpecificInfo(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildInfoPill(
            icon: Icons.door_front_door_outlined, text: '$doors portas'),
        _buildInfoPill(
            icon: Icons.settings_suggest_outlined, text: transmission),
      ],
    );
  }

  // Helper privado para criar o design do selo, mantendo a consistência.
  Widget _buildInfoPill({required IconData icon, required String text}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text(
                text,
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
