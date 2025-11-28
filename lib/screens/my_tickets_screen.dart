// lib/screens/my_tickets_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart'; 
import 'ticket_detail_screen.dart'; 
import '../data/service_data.dart'; 

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  Future<List<Map<String, dynamic>>>? _ticketsFuture;
  
  // --- Estado de Filtro ---
  String? _selectedStatusFilter; 
  String? _filterTicketId; 
  String? _filterCategory; 
  
  final List<String> _statusOptions = [
    'Todos', 
    'Pendente (Offline)', 
    'Novo', 
    'Em andamento', 
    'Solucionado', 
    'Concluído', 
    'Em atendimento (atribuído)', 
  ];
  
  late final List<String> _categoryOptions;


  @override
  void initState() {
    super.initState();
    _categoryOptions = ['Todos'] + serviceCategories.map((s) => s.name).toList();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTickets();
    });
  }
  
  void _loadTickets() {
    final appState = Provider.of<AppState>(context, listen: false); 
    setState(() {
      _ticketsFuture = appState.fetchTickets();
    });
  }
  
  void _showFilterDialog() {
    String? tempStatus = _selectedStatusFilter;
    String? tempTicketId = _filterTicketId;
    String? tempCategory = _filterCategory;
    
    final TextEditingController idController = TextEditingController(text: tempTicketId);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // Define a cor principal do aplicativo para usar nos botões
        const Color greenAccent = Color(0xFF00A36D); 

        return AlertDialog(
          title: const Text('Filtrar Chamados'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. FILTRO POR STATUS
                    const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: tempStatus ?? 'Todos',
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                      ),
                      items: _statusOptions.map((String status) => DropdownMenuItem<String>(
                        value: status,
                        child: Text(status),
                      )).toList(),
                      onChanged: (String? newValue) {
                        setState(() { tempStatus = newValue == 'Todos' ? null : newValue; });
                      },
                    ),
                    const SizedBox(height: 16),

                    // 2. FILTRO POR NÚMERO DO CHAMADO
                    const Text('Número do Chamado:', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: idController,
                      decoration: const InputDecoration(
                        hintText: 'ID, TKT123...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      onChanged: (value) { tempTicketId = value.isEmpty ? null : value; },
                    ),
                    const SizedBox(height: 16),

                    // 3. FILTRO POR CATEGORIA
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
                    const SizedBox(height: 16), 
                  ],
                ),
              );
            },
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween, 
          actions: <Widget>[
            // Botão "Limpar Tudo" (agora verde mais claro)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: greenAccent.withOpacity(0.7), // Verde mais claro
              ),
              child: const Text('Limpar Tudo'),
              onPressed: () {
                idController.clear();
                setState(() {
                  _filterTicketId = null;
                  _filterCategory = null;
                  _selectedStatusFilter = null;
                });
                Navigator.of(context).pop();
              },
            ),
            // Botão "Pesquisar" (agora greenAccent - verde principal)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: greenAccent, // Verde principal
                foregroundColor: Colors.white,
              ),
              child: const Text('Pesquisar'),
              onPressed: () {
                setState(() {
                  _selectedStatusFilter = tempStatus;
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
    
    final bool isFilterActive = _selectedStatusFilter != null || _filterTicketId != null || _filterCategory != null;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Chamados', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
        actions: [
          // Botão de Filtro
          IconButton(
            icon: Icon(
              isFilterActive ? Icons.filter_alt : Icons.filter_alt_outlined,
              color: isFilterActive ? Colors.yellow : Colors.white,
            ),
            onPressed: _showFilterDialog,
          ),
          // Exibe o ícone de sincronização se houver tickets pendentes
          if (appState.pendingTickets.isNotEmpty)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.cloud_upload, color: Colors.yellow),
                  onPressed: () {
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
            onPressed: _loadTickets, 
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
          
          Iterable<Map<String, dynamic>> filtered = tickets;

          if (_selectedStatusFilter != null) {
            filtered = filtered.where((t) => t['status'].toString().toLowerCase().contains(_selectedStatusFilter!.toLowerCase()));
          }

          if (_filterTicketId != null && _filterTicketId!.isNotEmpty) {
            final filterId = _filterTicketId!.toLowerCase();
            filtered = filtered.where((t) => t['id'].toString().toLowerCase().contains(filterId));
          }

          if (_filterCategory != null) {
            final filterCategory = _filterCategory!;
            filtered = filtered.where((t) => t['serviceName'].toString() == filterCategory);
          }
          
          final filteredTickets = filtered.toList();

          if (filteredTickets.isEmpty) {
            if (isFilterActive) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.search_off, size: 80, color: Colors.grey),
                      const SizedBox(height: 20),
                      const Text(
                        'Nenhum chamado encontrado com os filtros aplicados.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedStatusFilter = null;
                            _filterTicketId = null;
                            _filterCategory = null;
                          });
                        }, 
                        child: const Text('Limpar Filtros'),
                      )
                    ],
                  ),
                ),
              );
            }
            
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
                    Text(
                      'Nenhum chamado encontrado online ou pendente. Abra um novo chamado no catálogo.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16.0, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            );
          }
          
          return ListView.builder(
            itemCount: filteredTickets.length,
            itemBuilder: (context, index) {
              final ticket = filteredTickets[index];
              
              Color statusColor = Colors.grey;
              final status = ticket['status'].toString();

              if (status.contains('Pendente (Offline)')) {
                statusColor = Colors.orange; 
              } else if (status.contains('Concluído') || status.contains('Solucionado')) { 
                statusColor = Colors.green; 
              } else if (status.contains('Em andamento') || status.contains('Em atendimento')) { 
                statusColor = Colors.yellow[700] ?? Colors.yellow; 
              } else if (status.contains('Novo') || status.contains('Pendente')) { 
                statusColor = Colors.red; 
              } 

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