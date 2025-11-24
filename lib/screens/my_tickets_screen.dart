// lib/screens/my_tickets_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart'; 
import 'ticket_detail_screen.dart'; // Importar a tela de detalhes

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  Future<List<Map<String, dynamic>>>? _ticketsFuture;

  @override
  void initState() {
    super.initState();
    // Garante que a primeira carga aconteça após o widget ser totalmente construído
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTickets();
    });
  }
  
  // Função para carregar tickets
  void _loadTickets() {
    // Usamos listen: false aqui porque estamos apenas chamando um método assíncrono.
    final appState = Provider.of<AppState>(context, listen: false); 
    setState(() {
      // Inicia a busca combinada (online + offline)
      _ticketsFuture = appState.fetchTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    // Usamos Provider.of(listen: true) para reagir a alterações na lista de pendentes (ex: ao sincronizar)
    final appState = Provider.of<AppState>(context); 
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Chamados', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
        actions: [
          // Exibe o ícone de sincronização se houver tickets pendentes
          if (appState.pendingTickets.isNotEmpty)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.cloud_upload, color: Colors.yellow),
                  onPressed: () {
                    // Tenta sincronizar ao clicar e recarrega a lista
                    appState.synchronizeTickets().then((_) => _loadTickets());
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
          // Botão de recarregar a lista
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadTickets, // Recarrega a lista de tickets
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ticketsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final tickets = snapshot.data ?? [];
          
          if (tickets.isEmpty) {
            // Placeholder quando a lista está vazia
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(Icons.list_alt, size: 80, color: greenAccent),
                    const SizedBox(height: 20),
                    const Text(
                      'Lista de Chamados',
                      style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Nenhum chamado encontrado online ou pendente. Abra um novo chamado no catálogo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16.0, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }
          
          // Exibe a lista de tickets
          return ListView.builder(
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              
              // Lógica de cor para o status (ATUALIZADA)
              Color statusColor = Colors.grey;
              final status = ticket['status'].toString(); // Armazena o status para facilitar a comparação

              if (status.contains('Pendente (Offline)')) {
                statusColor = Colors.orange; // Laranja para Offline
              } else if (status.contains('Concluído')) {
                statusColor = Colors.green; // Verde para Concluído
              } else if (status.contains('Em andamento')) {
                // Usa um tom mais forte de amarelo para contraste
                statusColor = Colors.yellow[700] ?? Colors.yellow; 
              } else if (status.contains('Novo') || status.contains('Pendente')) { 
                statusColor = Colors.red; // Vermelho para Novo/Pendente (Online)
              } 

              // Usa o ID para o leading
              final String idString = ticket['id']?.toString() ?? '??';
              final String displayId = idString.contains('OFFLINE') 
                  ? 'OFF' 
                  : idString.replaceAll(RegExp(r'[^A-Z0-9]'), '').substring(0, idString.length > 2 ? 2 : idString.length);


              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor,
                    child: Text(
                      displayId,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                    ),
                  ),
                  title: Text(ticket['assunto'] ?? 'Sem Assunto'),
                  subtitle: Text('Status: ${ticket['status']} | Serviço: ${ticket['serviceName'] ?? 'N/A'}'),
                  onTap: () { 
                    // Navegação para a tela de detalhes, passando o mapa 'ticket'
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TicketDetailScreen(ticket: ticket),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}