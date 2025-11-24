import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/service_catalog_screen.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'services/glpi_api_service.dart';

void main() {
  // O aplicativo é envolvido pelo MultiProvider para gerenciar o estado global.
  runApp(
    MultiProvider(
      providers: [
        // O AppState depende do GlpiApiService
        ChangeNotifierProvider(
          create: (context) => AppState(GlpiApiService()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Cor principal do projeto (verde do menu)
  static const MaterialColor primaryAppColor = MaterialColor(
    0xFF00A36D,
    <int, Color>{
      50: Color(0xFFE0F2F1),
      100: Color(0xFFB3E0D6),
      200: Color(0xFF80CDBC),
      300: Color(0xFF4DB9A2),
      400: Color(0xFF26A98F),
      500: Color(0xFF00A36D),
      600: Color(0xFF009161),
      700: Color(0xFF007E53),
      800: Color(0xFF006B45),
      900: Color(0xFF004F2F),
    },
  );

  @override
  Widget build(BuildContext context) {
    // Escuta o estado de autenticação para decidir qual tela mostrar.
    final appState = Provider.of<AppState>(context);

    return MaterialApp(
      title: 'GLPI Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: primaryAppColor,
        primaryColor: const Color(0xFF00A36D),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryAppColor,
          foregroundColor: Colors.white,
        ),
      ),
      // Navegação Condicional: Se autenticado -> Catálogo, senão -> Login
      home: appState.isAuthenticated
          ? const ServiceCatalogScreen()
          : const LoginScreen(),
    );
  }
}
