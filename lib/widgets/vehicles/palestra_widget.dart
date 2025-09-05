// vehicle_widget.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Classe base que você criou. A assinatura não muda.
abstract class PalestraWidget extends StatelessWidget {

  final String titulo;
 
  final DateTime data;
  final String horario;

  final String local;
  final String descricao;
  final String imagemUrl;
  final Int vagas;

  const PalestraWidget({
    super.key,
    required this.titulo,
    required this.data,
    required this.horario,
    required this.local,
    required this.descricao,
    required this.imagemUrl,
    required this.vagas,
  });

  /// Este método continua sendo a chave. As subclasses irão implementá-lo.
  Widget buildSpecificInfo(BuildContext context);

  @override
  Widget build(BuildContext context) {
    // A mágica acontece aqui: em vez de construir o card diretamente,
    // chamamos um widget interno que lida com toda a complexidade.
    return _PalestraCardView(
      titulo: titulo,
      data: data,
      horario: horario,
      local: local,
      descricao: descricao,
      imagemUrl: imagemUrl,
       vagas: vagas,
      onTap: onTap,
      // Passamos o widget das informações específicas já construído pela subclasse!
      specificInfo: buildSpecificInfo(context),
    );
  }
}

/// WIDGET INTERNO E PRIVADO QUE CONTÉM O NOVO DESIGN E ANIMAÇÕES
/// Ninguém fora deste arquivo precisa saber que ele existe.
class _PalestraCardView extends StatefulWidget {
  final String titulo;
  final DateTime data;
  final String horario;
  final String local;
  final String imagemUrl;
  final Int vagas;
  final VoidCallback onTap;
  final Widget specificInfo; // Recebe os "selos de informação"

  const __PalestraCardView({
    required this.titulo,
    required this.data,
    required this.horario,
    required this.local,
    required this.descricao,
    required this.imagemUrl,
     required this.vagas,
    required this.onTap,
    required this.specificInfo,
  });

  @override
  State<_PalestraCardView> createState() => _PalestraCardViewState();
}

class _PalestraCardViewState extends State<_PalestraCardView>
    with SingleTickerProviderStateMixin {
  // Paleta de cores
  static const Color rolexGreen = Color(0xFF0C3B2E);
  static const Color rolexGold = Color(0xFFC0A062);
  static const Color offWhite = Color(0xFFF8F5F2);

  // Controle de animação e hover
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    final curve = Curves.easeOutCirc;
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: curve);
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
            .animate(CurvedAnimation(parent: _controller, curve: curve));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: GestureDetector(
          onTap: widget.onTap,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovering = true),
            onExit: (_) => setState(() => _isHovering = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _isHovering
                        ? rolexGreen.withOpacity(0.3)
                        : Colors.black.withOpacity(0.15),
                    blurRadius: _isHovering ? 20 : 12,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 250),
                        scale: _isHovering ? 1.05 : 1.0,
                        child: Image.network(
                          widget.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFF222222),
                            child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.grey,
                                size: 50),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.9)
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.montserrat(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // AQUI é onde os selos, construídos pelas subclasses, são inseridos
                            widget.specificInfo,
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'R\$ ${widget.price.toStringAsFixed(0)}',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: rolexGold,
                                  ),
                                ),
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 200),
                                  opacity: _isHovering ? 1.0 : 0.0,
                                  child: const Icon(Icons.arrow_forward,
                                      color: rolexGold, size: 20),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
