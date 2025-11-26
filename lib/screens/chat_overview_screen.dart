import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'ticket_message_screen.dart'; // Para navegar para a tela de chat individual

class ChatOverviewScreen extends StatelessWidget {
  const ChatOverviewScreen({super.key});

  // Filtra tickets que estão "abertos" ou "em progresso"
  bool _isTicketOpen(String status) {
    final lowerStatus = status.toLowerCase();
    return !lowerStatus.contains('concluído') && !lowerStatus.contains('fechado');
  }

  // Mapeia status para cor (reutilizando a lógica do App)
  Color _getStatusColor(String status) {
    if (status.contains('Pendente (Offline)')) return Colors.orange;
    if (status.contains('Concluído')) return Colors.green;
    if (status.contains('Em andamento')) return Colors.yellow[700] ?? Colors.yellow;
    if (status.contains('Novo') || status.contains('Pendente')) return Colors.red;
    return Colors.grey;
  }
  
  // Constrói um pequeno indicador de status
  Widget _buildStatusIndicator(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: _getStatusColor(status),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas Ativas', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Usa o fetchTickets para obter a lista de tickets abertos (online + offline)
        future: appState.fetchTickets(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar tickets: ${snapshot.error}'));
          }

          final allTickets = snapshot.data ?? [];
          // Filtra apenas os tickets abertos/em andamento para a lista de chats
          final openChats = allTickets.where((t) => _isTicketOpen(t['status'].toString())).toList();

          if (openChats.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Nenhuma conversa ativa no momento.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.black54),
                    ),
                    Text(
                      'Os chats só aparecem aqui para tickets não concluídos.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: openChats.length,
            itemBuilder: (context, index) {
              final ticket = openChats[index];
              final String ticketId = ticket['id']?.toString() ?? 'N/A';
              final String assunto = ticket['assunto']?.toString() ?? 'Chamado sem Assunto';
              final String status = ticket['status']?.toString() ?? 'Desconhecido';

              return Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.chat_bubble, color: greenAccent),
                  title: Text(assunto, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('ID: $ticketId - ${ticket['serviceName'] ?? ''}'),
                  trailing: _buildStatusIndicator(status),
                  onTap: () {
                    // Navega para a tela de chat individual, passando o ID do ticket
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TicketMessageScreen(ticketId: ticketId),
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