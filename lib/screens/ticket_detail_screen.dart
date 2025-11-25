// ARQUIVO: lib/screens/ticket_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart'; 
import 'ticket_message_screen.dart'; 
import 'dart:io'; // NOVO: Para usar File()

// Converte para StatefulWidget para permitir que o status seja alterado localmente
class TicketDetailScreen extends StatefulWidget {
  final Map<String, dynamic> ticket;

  const TicketDetailScreen({super.key, required this.ticket});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  // Mantém uma cópia mutável dos dados do ticket para atualização de status local
  late Map<String, dynamic> _ticketData;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    // Inicializa a cópia com os dados passados para o widget
    _ticketData = Map<String, dynamic>.from(widget.ticket);
  }

  // Mapeia chaves de backend/modelo para rótulos de exibição amigáveis
  String _getDisplayLabel(String key) {
    switch (key) {
      case 'id':
        return 'ID do Chamado';
      case 'serviceName':
        return 'Serviço Solicitado';
      case 'assunto':
        return 'Assunto';
      case 'descricao':
        return 'Descrição Detalhada';
      case 'status':
        return 'Status Atual';
      case 'atendimentoPara':
        return 'Atendimento Para';
      case 'nomePessoa':
        return 'Nome da Pessoa';
      case 'localizacao':
        return 'Localização';
      case 'telefone':
        return 'Telefone de Contato';
      case 'urgencia':
        return 'Urgência';
      case 'tipo':
        return 'Tipo/Detalhamento';
      case 'anexoName':
        return 'Nome do Arquivo Anexado';
      case 'anexoPath':
        return 'Caminho Local do Anexo'; // Não será exibido na lista principal
      default:
        return key.substring(0, 1).toUpperCase() + key.substring(1); 
    }
  }
  
  // Mapeia status para cor (Baseado na lógica do MyTicketsScreen)
  Color _getStatusColor(String status) {
    if (status.contains('Pendente (Offline)')) return Colors.orange;
    if (status.contains('Concluído')) return Colors.green;
    if (status.contains('Em andamento')) return Colors.yellow[700] ?? Colors.yellow;
    if (status.contains('Novo') || status.contains('Pendente')) return Colors.red;
    return Colors.grey;
  }
  
  // Constrói um botão de status estilizado
  Widget _buildStatusButton(String statusLabel, Color color, String newStatusValue) {
    final currentStatus = _ticketData['status'].toString();
    final isCurrentStatus = currentStatus.contains(newStatusValue) || 
                            (newStatusValue == 'Pendente' && (currentStatus.contains('Novo') || currentStatus.contains('Pendente')));

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton(
          // Desabilita o botão se estiver atualizando ou se o status já for o atual
          onPressed: (_isUpdating || isCurrentStatus) ? null : () => _updateStatus(newStatusValue),
          style: ElevatedButton.styleFrom(
            backgroundColor: isCurrentStatus ? color.withOpacity(0.5) : color,
            foregroundColor: isCurrentStatus ? Colors.black54 : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: _isUpdating && !isCurrentStatus 
              ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(
                  statusLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
        ),
      ),
    );
  }

  // Método para SIMULAR a atualização de status (Local + Chamada Mock)
  void _updateStatus(String newStatus) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    final appState = Provider.of<AppState>(context, listen: false);
    final ticketId = _ticketData['id']?.toString() ?? 'N/A';
    
    // Apenas simula a chamada de API se o ticket for REAL (não offline)
    if (!ticketId.contains('OFFLINE')) {
      // Simulação da chamada de API
      final success = await appState.updateTicketStatus(ticketId, newStatus);

      String apiMessage = success 
          ? 'Status enviado para o GLPI!' 
          : 'Falha ao enviar status para o GLPI (MOCK de rede/API).';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$apiMessage Alterando status localmente.'),
          backgroundColor: success ? Colors.blue : Colors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status não enviado: Ticket OFFLINE. Sincronize antes.'),
          backgroundColor: Colors.orange,
        ),
      );
    }

    // Atualiza o estado localmente para refletir a mudança imediatamente
    setState(() {
      if (newStatus == 'Pendente' && _ticketData['status'].toString().contains('Offline')) {
        _ticketData['status'] = 'Pendente (Online)';
      } else {
        _ticketData['status'] = newStatus;
      }
      _isUpdating = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);
    final ticketId = _ticketData['id']?.toString() ?? 'N/A';
    final anexoPath = _ticketData['anexoPath'] as String?; // Obtém o caminho do anexo
    
    // Remove campos que não são informativos ou estão vazios/nulos
    final displayKeys = _ticketData.keys
        .where((key) => 
            _ticketData[key] != null && 
            _ticketData[key].toString().isNotEmpty && 
            key != 'campoExtra' &&
            key != 'CampoExtra' &&
            key != 'anexoPath' // O caminho não será exibido na lista principal de detalhes
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes: ${_ticketData['assunto'] ?? 'Chamado'}'),
        backgroundColor: greenAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BOTÃO INICIAR CONVERSA
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TicketMessageScreen(ticketId: ticketId),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('INICIAR CONVERSA SOBRE O TICKET'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
            
            // --- SEÇÃO DE AÇÕES DE STATUS ---
            const Text(
              'Ações de Status (Apenas Teste de UI)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildStatusButton('Concluído', Colors.green, 'Concluído'),
                _buildStatusButton('Em Andamento', Colors.yellow.shade800, 'Em andamento'),
                _buildStatusButton('Pendente', Colors.red, 'Pendente'), 
              ],
            ),
            const Divider(height: 32),

            // --- SEÇÃO DE STATUS ATUAL E DETALHES ---

            // Cabeçalho de Status
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: _getStatusColor(_ticketData['status']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _getStatusColor(_ticketData['status'])),
              ),
              child: Text(
                'Status: ${_ticketData['status'] ?? 'Desconhecido'}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(_ticketData['status']),
                ),
              ),
            ),
            
            const SizedBox(height: 16),

            // NOVO: Exibição da Imagem Anexada (se houver)
            if (anexoPath != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'IMAGEM ANEXADA',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Divider(),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(anexoPath), // Exibe a imagem a partir do caminho local
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => 
                        Container(
                          height: 150,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Text('Erro ao carregar imagem ou caminho inválido.', textAlign: TextAlign.center,),
                          ),
                        ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            
            // Lista de Detalhes
            ...displayKeys.map((key) {
              final value = _ticketData[key].toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getDisplayLabel(key),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const Divider(height: 8, thickness: 0.5),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}