// home_screen.dart

import 'package:financiamento_de_veiculos/models/palestra.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Seus imports existentes
import 'vehicle_details_screen.dart';

// Os widgets de veículo que já redesenhamos
import '../widgets/palestras/palestra_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Paleta de Cores "Rolex"
  static const Color rolexGreen = Color(0xFF0C3B2E);
  static const Color rolexGold = Color(0xFFC0A062);
  static const Color offWhite = Color(0xFFF8F5F2);
  static const Color charcoal = Color(0xFF1A1A1A);

  // --- LÓGICA E ESTADO (NÃO FORAM ALTERADOS) ---
  final List<Palestra> _allPalestras = [
    Palestra(
      titulo: 'Hyundai Creta N Line',
      data: DateTime.parse('2022-06-01 10:00:00'),
      horario: '10:00 às 12:00',
      local: 'Lab 4',
      descricao: 'Night Edition 2.0 AT',
      vagas: 30,
      imagemUrl:
          'https://production.autoforce.com/uploads/version/profile_image/9175/model_main_webp_comprar-n-line-1-0-tgdi-automatico_b87b738bb1.png.webp',

    ),
  ];
  late List<Palestra> _filteredVehicles;
  final Set<String> _selectedTypes = {};
  RangeValues _priceRange = const RangeValues(0, 1300000);
  final double _sidebarWidth = 280;

  @override
  void initState() {
    super.initState();
    // Preenche a lista com dados mocados se estiver vazia (para testar)
    if (_allPalestras.isEmpty) {
      _allPalestras.addAll(_getMockVehicles());
    }
    _filteredVehicles = List.from(_allPalestras);
    // Encontra o preço máximo real para o slider
    if (_allPalestras.isNotEmpty) {
      final maxPrice =
          _allPalestras.map((v) => v.price).reduce((a, b) => a > b ? a : b);
      _priceRange = RangeValues(0, maxPrice);
    }
  }

  void _navigateToDetails(BuildContext context, Vehicle vehicle) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => VehicleDetailsScreen(vehicle: vehicle)));
  }

  void _applyFilters() {
    setState(() {
      _filteredVehicles = _allPalestras.where((v) {
        final type = _getVehicleType(v);
        final matchType =
            _selectedTypes.isEmpty || _selectedTypes.contains(type);
        final matchPrice =
            v.price >= _priceRange.start && v.price <= _priceRange.end;
        return matchType && matchPrice;
      }).toList();
    });
    // Fecha o Drawer após aplicar o filtro em telas pequenas
    if (MediaQuery.of(context).size.width < 900) {
      Navigator.of(context).pop();
    }
  }

  void _clearFilters() {
    setState(() {
      final maxPrice = _allPalestras.isNotEmpty
          ? _allPalestras.map((v) => v.price).reduce((a, b) => a > b ? a : b)
          : 1300000.0;
      _selectedTypes.clear();
      _priceRange = RangeValues(0, maxPrice);
      _filteredVehicles = List.from(_allPalestras);
    });
  }

  String _getVehicleType(Vehicle v) {
    if (v is Car) return 'Carro';
    if (v is Motorcycle) return 'Moto';
    if (v is Truck) return 'Caminhão';
    return 'Desconhecido';
  }

  int _getColumns(double w) {
    if (w < 650) return 1;
    if (w < 1200) return 2;
    if (w < 1600) return 3;
    return 4;
  }

  // --- UI REDESENHADA ---
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final showDrawer = width < 900; // Ponto de quebra para a barra lateral

    return Scaffold(
      backgroundColor: offWhite,
      // AppBar agora é usado principalmente para o ícone do Drawer
      appBar: showDrawer
          ? AppBar(
              iconTheme: const IconThemeData(color: charcoal),
              backgroundColor: offWhite,
              elevation: 0,
            )
          : null,
      // O Drawer continua sendo usado para os filtros em telas pequenas
      drawer: showDrawer
          ? Drawer(child: _buildSidebar(), backgroundColor: Colors.white)
          : null,
      body: Row(
        children: [
          // Barra lateral fixa para telas largas
          if (!showDrawer) _buildSidebar(),

          // Conteúdo principal com o novo layout de Slivers
          Expanded(child: _buildMainContent()),
        ],
      ),
    );
  }

  /// Constrói a área de conteúdo principal com um layout dinâmico.
  Widget _buildMainContent() {
    return CustomScrollView(
      slivers: [
        // --- SLIVER 1: CABEÇALHO DE BOAS-VINDAS (HERO) ---
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catálogo Exclusivo',
                  style: GoogleFonts.montserrat(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: charcoal,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Explore uma seleção curada de veículos de prestígio. Use os filtros para encontrar exatamente o que você procura.',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),

        // --- SLIVER 2: BARRA DE AÇÕES E FILTROS (STICKY) ---
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverFilterHeaderDelegate(
            minHeight: 60,
            maxHeight: 60,
            child: Container(
              color: offWhite.withOpacity(0.95),
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _buildFilterSummary(),
                      style: GoogleFonts.montserrat(color: Colors.grey[800]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: _clearFilters,
                    child: Text('Limpar',
                        style: GoogleFonts.montserrat(color: rolexGold)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rolexGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _applyFilters,
                    child: Text('Aplicar', style: GoogleFonts.montserrat()),
                  ),
                ],
              ),
            ),
          ),
        ),

        // --- SLIVER 3: GRADE DE VEÍCULOS ---
        _filteredVehicles.isEmpty
            ? SliverToBoxAdapter(
                child: Center(
                  heightFactor: 5,
                  child: Text(
                    'Nenhum veículo corresponde à sua busca.',
                    style: GoogleFonts.montserrat(
                        fontSize: 18, color: Colors.grey[600]),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.all(40),
                // AQUI ESTÁ A CORREÇÃO:
                // Trocamos o LayoutBuilder por SliverLayoutBuilder.
                sliver: SliverLayoutBuilder(builder: (context, constraints) {
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _getColumns(constraints.crossAxisExtent),
                      crossAxisSpacing: 32,
                      mainAxisSpacing: 32,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final v = _filteredVehicles[index];
                        if (v is Car) {
                          return CarWidget(
                            name: v.name,
                            price: v.price,
                            description: v.description,
                            imageUrl: v.imageUrl,
                            onTap: () => _navigateToDetails(context, v),
                            doors: v.doors,
                            transmission: v.transmission,
                          );
                        }
                        if (v is Motorcycle) {
                          return MotorcycleWidget(
                            name: v.name,
                            price: v.price,
                            description: v.description,
                            imageUrl: v.imageUrl,
                            onTap: () => _navigateToDetails(context, v),
                            displacement: v.displacement,
                            style: v.style,
                          );
                        }
                        if (v is Truck) {
                          return TruckWidget(
                            name: v.name,
                            price: v.price,
                            description: v.description,
                            imageUrl: v.imageUrl,
                            onTap: () => _navigateToDetails(context, v),
                            axles: v.axles,
                            loadCapacity: v.loadCapacity,
                          );
                        }
                        return const SizedBox.shrink();
                      },
                      childCount: _filteredVehicles.length,
                    ),
                  );
                }),
              ),
      ],
    );
  }

  /// Constrói a barra lateral de filtros (design já aprimorado anteriormente).
  Widget _buildSidebar() {
    final maxPrice = _allPalestras.isNotEmpty
        ? _allPalestras.map((v) => v.price).reduce((a, b) => a > b ? a : b)
        : 1300000.0;

    return Container(
      width: _sidebarWidth,
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Auto Click',
              style: GoogleFonts.montserrat(
                  fontSize: 32, fontWeight: FontWeight.bold, color: rolexGold)),
          const SizedBox(height: 12),
          const Divider(color: rolexGold, thickness: 1),
          const SizedBox(height: 12),
          Text('Tipo de Veículo',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600, fontSize: 16, color: charcoal)),
          ...['Carro', 'Moto', 'Caminhão'].map((t) {
            final isSelected = _selectedTypes.contains(t);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(
                isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                color: isSelected ? rolexGold : Colors.grey,
              ),
              title: Text(t, style: GoogleFonts.montserrat(color: charcoal)),
              onTap: () => setState(() {
                if (isSelected)
                  _selectedTypes.remove(t);
                else
                  _selectedTypes.add(t);
              }),
            );
          }),
          const Divider(color: rolexGold, thickness: 1),
          const SizedBox(height: 16),
          Text('Faixa de Preço',
              style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w600, fontSize: 16, color: charcoal)),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: rolexGreen,
              inactiveTrackColor: rolexGreen.withOpacity(0.2),
              thumbColor: rolexGold,
              overlayColor: rolexGold.withOpacity(0.2),
            ),
            child: RangeSlider(
              values: _priceRange,
              min: 0,
              max: maxPrice,
              labels: RangeLabels(
                'R\$ ${_priceRange.start.toInt()}',
                'R\$ ${_priceRange.end.toInt()}',
              ),
              onChanged: (r) => setState(() => _priceRange = r),
            ),
          ),
          Center(
              child: Text('Até R\$ ${_priceRange.end.toInt()}',
                  style: GoogleFonts.montserrat(color: Colors.grey[700]))),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: rolexGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _applyFilters,
              child: Text('Aplicar Filtros',
                  style: GoogleFonts.montserrat(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  /// NOVO: Cria uma string de resumo dos filtros para a barra de ações.
  String _buildFilterSummary() {
    if (_selectedTypes.isEmpty) return 'Exibindo todos os veículos';
    return 'Filtros ativos: ${_selectedTypes.join(', ')}';
  }

  /// Apenas para fins de teste, caso a lista principal esteja vazia.
  List<Vehicle> _getMockVehicles() {
    return [
      Car(
          name: 'Carro Mock 1',
          price: 150000,
          description: 'Descrição do carro',
          imageUrl: 'https://i.ytimg.com/vi/e0p5r2s1t3Y/maxresdefault.jpg',
          doors: 4,
          transmission: 'Auto'),
      Motorcycle(
          name: 'Moto Mock 1',
          price: 50000,
          description: 'Descrição da moto',
          imageUrl:
              'https://www.revistafullpower.com.br/wp-content/uploads/2020/09/xt-660-preparada-1.jpg',
          displacement: 500,
          style: 'Naked'),
    ];
  }
}

/// CLASSE DELEGATE para a barra de filtros "sticky" (grudenta).
class _SliverFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _SliverFilterHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverFilterHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
