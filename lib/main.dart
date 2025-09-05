import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

// A função main é o ponto de entrada de qualquer aplicativo Flutter.
// A função runApp executa o widget principal e o anexa à tela do dispositivo.
void main() {
  runApp(const AppFinance());
}

/// AppFinance é o widget raiz (root) da aplicação.
/// É um StatelessWidget porque seu estado não muda ao longo do tempo.
class AppFinance extends StatelessWidget {
  const AppFinance({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp é o widget que fornece a estrutura básica para o app:
    // temas, rotas, título, entre outros.
    return MaterialApp(
      title: 'Financiamento de Veículos',

      // Remove o banner de "Debug" que aparece no canto superior direito.
      debugShowCheckedModeBanner: false,

      // ThemeData define o tema visual de toda a aplicação:
      // cores, estilos de texto, aparência de botões, etc.
      theme: ThemeData(
        // Define o esquema de cores com base em uma "seedColor" (cor base).
        // Aqui utilizamos um azul escuro elegante como base.
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A3D62), // Cor base azul escuro.
          brightness: Brightness.light, // Tema claro.
          primary: const Color(0xFF0A3D62), // Cor primária dos elementos.
          secondary: const Color(0xFF3C6382), // Cor secundária usada em contraste.
          background: const Color(0xFFF1F2F6), // Cor do fundo padrão.
          surface: Colors.white, // Cor de cartões, caixas de diálogo, etc.
          onPrimary: Colors.white, // Cor do texto sobre o primário.
          onSecondary: Colors.white, // Cor do texto sobre o secundário.
          onBackground: Colors.black87, // Cor do texto sobre o fundo.
          onSurface: Colors.black87, // Cor do texto sobre superfícies claras.
        ),

        // Ativa o uso do Material 3 (versão mais recente do Material Design).
        useMaterial3: true,

        // Define a cor de fundo padrão das telas (Scaffold).
        scaffoldBackgroundColor: const Color(0xFFF1F2F6),

        // Define o estilo visual padrão para todas as AppBars do aplicativo.
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A3D62), // Fundo azul escuro.
          foregroundColor: Colors.white, // Texto e ícones brancos.
          elevation: 3, // Sombra da AppBar.
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),

        // Define o estilo padrão para todos os ElevatedButtons.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0A3D62), // Fundo do botão.
            foregroundColor: Colors.white, // Cor do texto do botão.
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Cantos arredondados.
            ),
          ),
        ),
      ),

      // Define a tela inicial (home) do aplicativo.
      home: const HomeScreen(),
    );
  }
}
