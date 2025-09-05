// vehicle_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/vehicle.dart';
import 'dart:math';

class VehicleDetailsScreen extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  // Paleta de Cores "Rolex"
  static const Color rolexGreen = Color(0xFF0C3B2E);
  static const Color rolexGold = Color(0xFFC0A062);
  static const Color offWhite = Color(0xFFF8F5F2);
  static const Color charcoal = Color(0xFF1A1A1A);
  
  // --- ESTADO E LÓGICA (Funcionalidade Inalterada) ---
  final _downPaymentController = TextEditingController();
  final _termMonthsController = TextEditingController();
  double? _financedAmount;
  double? _monthlyPayment;
  bool _calculationPerformed = false;

  @override
  void dispose() {
    _downPaymentController.dispose();
    _termMonthsController.dispose();
    super.dispose();
  }

  void _calculateFinancing() {
    // Esconde o teclado para melhor visualização do resultado
    FocusScope.of(context).unfocus();

    final downPayment = double.tryParse(_downPaymentController.text.replaceAll(',', '.')) ?? 0;
    final termMonths = int.tryParse(_termMonthsController.text) ?? 0;
    final vehiclePrice = widget.vehicle.price;

    if (termMonths <= 0) {
      _showErrorSnackBar('O prazo deve ser maior que zero.');
      return;
    }
    if (downPayment >= vehiclePrice) {
      _showErrorSnackBar('A entrada deve ser menor que o valor do veículo.');
      return;
    }

    setState(() {
      _financedAmount = vehiclePrice - downPayment;
      // Fórmula de juros compostos (Tabela Price) - mais realista
      // Taxa de juros de 2% a.m. (0.02)
      const monthlyInterestRate = 0.02;
      
      if (monthlyInterestRate > 0) {
         _monthlyPayment = _financedAmount! * (monthlyInterestRate * (pow(1 + monthlyInterestRate, termMonths))) / ((pow(1 + monthlyInterestRate, termMonths)) - 1);
      } else {
        // Caso sem juros
         _monthlyPayment = _financedAmount! / termMonths;
      }
     
      _calculationPerformed = true;
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.montserrat()),
        backgroundColor: Colors.red[700],
      ),
    );
  }

  // --- MÉTODOS DE CONSTRUÇÃO DA NOVA UI ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: offWhite,
      // O novo layout usa CustomScrollView para efeitos avançados de rolagem
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          _buildContentBody(),
        ],
      ),
    );
  }
  
  /// Constrói a AppBar que colapsa com a imagem do veículo.
  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 350.0,
      pinned: true,
      stretch: true,
      backgroundColor: rolexGreen,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: const EdgeInsets.only(left: 48, bottom: 16),
        title: Text(
          widget.vehicle.name,
          style: GoogleFonts.montserrat(
              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
        ),
        background: Hero(
          tag: 'vehicle_image_${widget.vehicle.name}',
          child: Image.network(
            widget.vehicle.imageUrl,
            fit: BoxFit.cover,
            color: Colors.black.withOpacity(0.4),
            colorBlendMode: BlendMode.darken,
          ),
        ),
      ),
    );
  }

  /// Constrói o corpo principal da página, que pode ser rolado.
  Widget _buildContentBody() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Seção de Nome, Descrição e Preço
            Text(
              widget.vehicle.name,
              style: GoogleFonts.montserrat(
                  fontSize: 32, fontWeight: FontWeight.bold, color: charcoal),
            ),
            const SizedBox(height: 8),
            Text(
              widget.vehicle.description,
              style: GoogleFonts.montserrat(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            Text(
              'R\$ ${widget.vehicle.price.toStringAsFixed(2).replaceAll('.', ',')}',
              style: GoogleFonts.montserrat(
                  fontSize: 36, fontWeight: FontWeight.w300, color: rolexGreen),
            ),
            const SizedBox(height: 32),

            // Card de Especificações
            _buildInfoCard(
              title: 'Especificações',
              icon: Icons.list_alt_rounded,
              content: _buildSpecificInfoRows(),
            ),
            const SizedBox(height: 32),

            // Card da Calculadora
            _buildInfoCard(
              title: 'Simular Financiamento',
              icon: Icons.calculate_outlined,
              content: _buildCalculatorForm(),
            ),
            const SizedBox(height: 24),

            // Seção de Resultados com animação
            _buildResultsSection(),
          ],
        ),
      ),
    );
  }

  /// Constrói um "card" genérico para agrupar informações.
  Widget _buildInfoCard({required String title, required IconData icon, required Widget content}) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: rolexGold, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold, fontSize: 20, color: charcoal),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 0.5, color: Colors.grey),
          content,
        ],
      ),
    );
  }

  /// Constrói as linhas de detalhes (ex: Portas: 4).
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: rolexGreen.withOpacity(0.8)),
          const SizedBox(width: 16),
          Text('$label:',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600, color: charcoal)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: GoogleFonts.montserrat(color: charcoal)),
          ),
        ],
      ),
    );
  }

  /// Constrói a lista de especificações com o novo design de linhas.
  Widget _buildSpecificInfoRows() {
    final v = widget.vehicle;
    if (v is Car) {
      return Column(children: [
        _buildDetailRow(Icons.door_front_door_outlined, 'Portas', '${v.doors}'),
        _buildDetailRow(Icons.settings_suggest_outlined, 'Transmissão', v.transmission),
      ]);
    } else if (v is Motorcycle) {
      return Column(children: [
        _buildDetailRow(Icons.speed_outlined, 'Cilindrada', '${v.displacement} cc'),
        _buildDetailRow(Icons.style_outlined, 'Estilo', v.style),
      ]);
    } else if (v is Truck) {
      return Column(children: [
        _buildDetailRow(Icons.line_weight, 'Eixos', '${v.axles}'),
        _buildDetailRow(Icons.scale_outlined, 'Capacidade', '${v.loadCapacity} ton'),
      ]);
    }
    return const SizedBox.shrink();
  }

  /// Constrói o formulário da calculadora com o novo design.
  Widget _buildCalculatorForm() {
    return Column(
      children: [
        TextField(
          controller: _downPaymentController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
          decoration: _buildInputDecoration(
              labelText: 'Valor de entrada', prefixText: 'R\$ '),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _termMonthsController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _buildInputDecoration(
              labelText: 'Prazo em meses', suffixText: 'meses'),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: rolexGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _calculateFinancing,
            child: Text('Simular Financiamento',
                style: GoogleFonts.montserrat(
                    fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  /// Constrói a decoração customizada para os TextFields.
  InputDecoration _buildInputDecoration({required String labelText, String? prefixText, String? suffixText}) {
    return InputDecoration(
      labelText: labelText,
      prefixText: prefixText,
      suffixText: suffixText,
      labelStyle: GoogleFonts.montserrat(color: Colors.grey[600]),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: rolexGold, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }

  /// Constrói a seção de resultados com animação.
  Widget _buildResultsSection() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        );
      },
      child: _calculationPerformed
          ? Container(
              key: const ValueKey('results'), // Chave para a animação funcionar
              child: _buildInfoCard(
                title: 'Resultado da Simulação',
                icon: Icons.bar_chart_rounded,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(Icons.payments_outlined, 'Valor a Financiar',
                        'R\$ ${_financedAmount!.toStringAsFixed(2).replaceAll('.', ',')}'),
                    const Divider(height: 20, color: Colors.grey),
                    Row(
                      children: [
                        const Icon(Icons.price_check_outlined, size: 20, color: rolexGreen),
                        const SizedBox(width: 16),
                        Text('Parcela Mensal:',
                            style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold, fontSize: 16, color: charcoal)),
                        const SizedBox(width: 8),
                        Text(
                          'R\$ ${_monthlyPayment!.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: rolexGreen,
                          ),
                        ),
                      ],
                    ),
                     const SizedBox(height: 12),
                    Text(
                      '* Simulação com taxa de juros de 2% a.m. (Tabela Price). Valor aproximado.',
                      style: GoogleFonts.montserrat(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(key: ValueKey('empty')), // Widget vazio quando não há resultado
    );
  }
}
