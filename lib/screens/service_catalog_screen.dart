import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class ServiceCatalogScreen extends StatelessWidget {
  const ServiceCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Serviços', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
        actions: [
          // Exibe o número de tickets pendentes (sincronização offline)
          if (appState.pendingTickets.isNotEmpty)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.cloud_upload, color: Colors.yellow),
                  onPressed: () {
                    // Tenta sincronizar ao clicar
                    appState.synchronizeTickets(); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tentando sincronizar tickets pendentes...')),
                    );
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text(
                      '${appState.pendingTickets.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 8),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              ],
            ),
          // Botão de Sair/Logout
          IconButton(onPressed: appState.logout, icon: const Icon(Icons.logout, color: Colors.white)),
        ],
      ),
      // Drawer (Menu Lateral Verde)
      drawer: Drawer(
        child: Container(
          color: greenAccent,
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              const DrawerHeader(
                decoration: BoxDecoration(color: greenAccent),
                child: Text('DMCPP', style: TextStyle(color: Colors.white, fontSize: 24)),
              ),
              ListTile(
                leading: const Icon(Icons.home, color: Colors.white),
                title: const Text('Serviços', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context); 
                },
              ),
              ListTile(
                leading: const Icon(Icons.list_alt, color: Colors.white),
                title: const Text('Meus Chamados', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Futura navegação para Meus Chamados
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
      // CORPO SIMPLIFICADO (SEM OS CARDS)
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 80, color: greenAccent),
              SizedBox(height: 20),
              Text(
                'Bem-vindo!',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'Tela de Serviços \nO catálogo de cards será implementado na próxima etapa.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.0, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}