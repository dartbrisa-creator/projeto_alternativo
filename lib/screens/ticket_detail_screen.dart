// ARQUIVO: lib/screens/ticket_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart'; 
import 'ticket_message_screen.dart'; 
import 'dart:io'; 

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

  // MÉTODOS ESTÁTICOS (para evitar warnings)
  
  static String _getDisplayLabel(String key) {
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
        return 'Caminho Local do Anexo'; 
      case 'glpi_id': 
        return 'ID GLPI (Real)';
      case 'prioridade': 
        return 'Prioridade';
      case 'criado_em': 
        return 'Criado em';
      case 'atualizado_em': 
        return 'Última Atualização';
      case 'categoria_completa': 
        return 'Categoria Completa';
      default:
        return key.substring(0, 1).toUpperCase() + key.substring(1); 
    }
  }
  
  static Color _getStatusColor(String status) {
    if (status.contains('Pendente (Offline)')) return Colors.orange;
    if (status.contains('Concluído') || status.contains('Solucionado')) return Colors.green;
    if (status.contains('Em andamento') || status.contains('Em atendimento')) return Colors.yellow[700] ?? Colors.yellow;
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
          onPressed: (_isUpdating || isCurrentStatus) ? null : () => _updateStatus(newStatusValue),
          style: ElevatedButton.styleFrom(
            backgroundColor: isCurrentStatus ? color.withOpacity(0.5) : color,
            foregroundColor: isCurrentStatus ? Colors.black54 : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: _isUpdating && !isCurrentStatus 
              ? const SizedBox(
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
    final assunto = _ticketData['assunto'] ?? 'Chamado'; 
    final descricao = _ticketData['descricao'] ?? ''; 
    final anexoPath = _ticketData['anexoPath'] as String?; 
    
    // Remove campos que não são informativos ou estão vazios/nulos
    final displayKeys = _ticketData.keys
        .where((key) => 
            _ticketData[key] != null && 
            _ticketData[key].toString().isNotEmpty && 
            key != 'campoExtra' &&
            key != 'CampoExtra' &&
            key != 'anexoPath' && 
            key != 'descricao' 
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        // Incluir ID na barra de título para visibilidade imediata
        title: Text('Detalhes: $assunto (ID: $ticketId)'), 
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
              label: const Text('INICIAR CONVERSA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
            
            // --- SEÇÃO DE AÇÕES DE STATUS ---
            SizedBox(
              width: double.infinity, // Garante a largura total
              child: const Text(
                'Ações de Status',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                textAlign: TextAlign.center, // CENTRALIZAÇÃO DO TÍTULO
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildStatusButton('Concluído', greenAccent, 'Concluído'), 
                _buildStatusButton('Em Andamento', Colors.yellow.shade800, 'Em andamento'),
                _buildStatusButton('Pendente', Colors.red, 'Pendente'), 
              ],
            ),
            const Divider(height: 32),

            // --- SEÇÃO DE STATUS ATUAL E DETALHES ---

            // Cabeçalho de Status (JÁ CENTRALIZADO)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              alignment: Alignment.center, 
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
                textAlign: TextAlign.center, 
              ),
            ),
            
            const SizedBox(height: 16),

            // --- NOVO: SEÇÃO DE DESCRIÇÃO DETALHADA ---
            if (descricao.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: const Text(
                      'DESCRIÇÃO DETALHADA',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center, // CENTRALIZAÇÃO DO TÍTULO
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    descricao, // O texto longo deve permanecer alinhado à esquerda para leitura
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      height: 1.4, 
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            
            // --- NOVO: SEÇÃO DE IMAGEM ANEXADA ---
            if (anexoPath != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.center, // CENTRALIZAÇÃO DE CONTEÚDO (Imagem)
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: const Text(
                      'IMAGEM ANEXADA',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center, // CENTRALIZAÇÃO DO TÍTULO
                    ),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  // O restante do conteúdo (ClipRRect/Image) já será centralizado pelo Column.crossAxisAlignment: center
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: SizedBox(
                      height: 180.0, 
                      width: double.infinity,
                      child: Image.file(
                        File(anexoPath), 
                        fit: BoxFit.cover, 
                        errorBuilder: (context, error, stackTrace) => 
                          Container(
                            height: 180.0,
                            color: Colors.grey[200],
                            child: const Center(
                              child: Text('Erro ao carregar imagem ou caminho inválido.', textAlign: TextAlign.center,),
                            ),
                          ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),


            // --- SEÇÃO DE OUTROS DETALHES (LISTA GENÉRICA) ---
            SizedBox(
              width: double.infinity,
              child: const Text(
                'OUTROS DETALHES',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center, // CENTRALIZAÇÃO DO TÍTULO
              ),
            ),
            const Divider(),

            // Lista de Detalhes (mantida left-aligned para legibilidade)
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