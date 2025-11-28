import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'ticket_message_screen.dart'; 
import '../data/service_data.dart'; // NOVO: Para obter a lista de categorias

class ChatOverviewScreen extends StatefulWidget {
  const ChatOverviewScreen({super.key});

  @override
  State<ChatOverviewScreen> createState() => _ChatOverviewScreenState();
}

class _ChatOverviewScreenState extends State<ChatOverviewScreen> {
  // --- Estado de Filtro ---
  String? _filterTicketId; // Filtro por ID
  String? _filterCategory; // Filtro por Categoria (serviceName)
  
  // Lista de Categorias para o Dropdown (Derivada de service_data)
  late final List<String> _categoryOptions;

  @override
  void initState() {
    super.initState();
    // Inicializa as opções de categoria a partir do service_data.dart
    _categoryOptions = ['Todos'] + serviceCategories.map((s) => s.name).toList();
  }


  // Filtra tickets que estão "abertos" ou "em progresso"
  bool _isTicketOpen(String status) {
    final lowerStatus = status.toLowerCase();
    return !lowerStatus.contains('concluído') && !lowerStatus.contains('fechado') && !lowerStatus.contains('solucionado');
  }

  // Mapeia status para cor (reutilizando a lógica do App)
  Color _getStatusColor(String status) {
    if (status.contains('Pendente (Offline)')) return Colors.orange;
    if (status.contains('Concluído') || status.contains('Solucionado')) return Colors.green;
    if (status.contains('Em andamento') || status.contains('Em atendimento')) return Colors.yellow[700] ?? Colors.yellow;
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
  
  // NOVO: Exibe o diálogo de filtro
  void _showFilterDialog() {
    // Variáveis temporárias para gerenciar o estado dentro do diálogo
    String? tempTicketId = _filterTicketId;
    String? tempCategory = _filterCategory;
    
    final TextEditingController idController = TextEditingController(text: tempTicketId);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        const Color greenAccent = Color(0xFF00A36D); 

        return AlertDialog(
          title: const Text('Filtrar Conversas'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. FILTRO POR NÚMERO DO CHAMADO
                    const Text('Número do Chamado:', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: idController,
                      decoration: const InputDecoration(
                        hintText: 'ID, OFFLINE-1...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      onChanged: (value) { tempTicketId = value.isEmpty ? null : value; },
                    ),
                    const SizedBox(height: 16),

                    // 2. FILTRO POR CATEGORIA
                    const Text('Categoria:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: tempCategory ?? 'Todos',
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                      ),
                      items: _categoryOptions.map((String category) => DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      )).toList(),
                      onChanged: (String? newValue) {
                        setState(() { tempCategory = newValue == 'Todos' ? null : newValue; });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween, 
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: greenAccent.withOpacity(0.7),
              ),
              child: const Text('Limpar Tudo'),
              onPressed: () {
                idController.clear();
                setState(() {
                  _filterTicketId = null;
                  _filterCategory = null;
                });
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: greenAccent, 
                foregroundColor: Colors.white,
              ),
              child: const Text('Pesquisar'),
              onPressed: () {
                // Aplica os filtros definitivos no estado da tela principal
                setState(() {
                  _filterTicketId = tempTicketId;
                  _filterCategory = tempCategory;
                }); 
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    final appState = Provider.of<AppState>(context);
    
    // Verifica se algum filtro está ativo
    final bool isFilterActive = _filterTicketId != null || _filterCategory != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversas Ativas', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
        actions: [
          // Botão de Filtro (NOVO)
          IconButton(
            icon: Icon(
              isFilterActive ? Icons.filter_alt : Icons.filter_alt_outlined,
              color: isFilterActive ? Colors.yellow : Colors.white,
            ),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: appState.fetchTickets(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar tickets: ${snapshot.error}'));
          }

          final allTickets = snapshot.data ?? [];
          
          // --- Lógica de Filtro ---
          Iterable<Map<String, dynamic>> filtered = allTickets.where((t) => _isTicketOpen(t['status'].toString()));
          
          // 1. Filtro por ID/Número do Chamado
          if (_filterTicketId != null && _filterTicketId!.isNotEmpty) {
            final filterId = _filterTicketId!.toLowerCase();
            filtered = filtered.where((t) => t['id'].toString().toLowerCase().contains(filterId));
          }

          // 2. Filtro por Categoria (ServiceName)
          if (_filterCategory != null) {
            final filterCategory = _filterCategory!;
            filtered = filtered.where((t) => t['serviceName'].toString() == filterCategory);
          }
          
          final openChats = filtered.toList();
          // FIM DA LÓGICA DE FILTRO

          if (openChats.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      isFilterActive ? 'Nenhuma conversa encontrada com os filtros aplicados.' : 'Nenhuma conversa ativa no momento.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, color: Colors.black54),
                    ),
                    if (isFilterActive)
                      TextButton(
                        onPressed: () {
                          // Limpa todos os filtros
                          setState(() {
                            _filterTicketId = null;
                            _filterCategory = null;
                          });
                        }, 
                        child: const Text('Limpar Filtros'),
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