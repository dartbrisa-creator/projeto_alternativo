import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/service_data.dart';
import '../widgets/service_card.dart';
import '../state/app_state.dart';
import 'my_tickets_screen.dart'; 
import 'ticket_message_screen.dart'; 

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
                  // O item 'Serviços' apenas fecha o drawer, pois já está nesta tela.
                  Navigator.pop(context); 
                },
              ),
              ListTile(
                leading: const Icon(Icons.list_alt, color: Colors.white),
                title: const Text('Meus Chamados', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Fecha o drawer e navega para a nova tela MyTicketsScreen.
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const MyTicketsScreen(),
                    ),
                  );
                },
              ),
              // ALA DE MENSAGENS DE TICKETS
              ListTile(
                leading: const Icon(Icons.message, color: Colors.white),
                title: const Text('Mensagens de Tickets', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Fecha o drawer e navega para a nova tela TicketMessageScreen.
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      // CORRIGIDO: Agora pode ser chamado sem o ticketId
                      builder: (context) => const TicketMessageScreen(), 
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Categorias',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 16.0),
              // GridView para o Catálogo de Serviços (3 colunas)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, 
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 0.85, 
                ),
                itemCount: serviceCategories.length,
                itemBuilder: (context, index) {
                  return ServiceCard(service: serviceCategories[index]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}