import 'package:flutter/material.dart';

class TicketDetailScreen extends StatelessWidget {
  final Map<String, dynamic> ticket;

  const TicketDetailScreen({super.key, required this.ticket});

  // Mapeia chaves de backend/modelo (serviceName, descricao) para rótulos amigáveis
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
      default:
        // Caso a chave seja 'urgenciaOptions' ou algo não mapeado, capitaliza
        return key.substring(0, 1).toUpperCase() + key.substring(1); 
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);

    // Remove campos que não são informativos ou estão vazios/nulos (como campoExtra)
    final displayKeys = ticket.keys
        .where((key) => 
            ticket[key] != null && 
            ticket[key].toString().isNotEmpty && 
            key != 'campoExtra' &&
            key != 'CampoExtra' // Garante que a chave do campo extra seja ignorada
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalhes: ${ticket['assunto'] ?? 'Chamado'}'),
        backgroundColor: greenAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho de Status
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: greenAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: greenAccent),
              ),
              child: Text(
                'Status: ${ticket['status'] ?? 'Desconhecido'}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ticket['status'].toString().contains('Pendente (Offline)') ? Colors.red : greenAccent,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Lista de Detalhes (Itera sobre o mapa do ticket)
            ...displayKeys.map((key) {
              final value = ticket[key].toString();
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