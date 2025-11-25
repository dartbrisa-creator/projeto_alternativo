import 'dart:convert'; // Necessário para JSON de API real e mock de serialização
import 'package:flutter/material.dart';
// Para a API REAL: Descomente para usar o pacote http
// import 'package:http/http.dart' as http; 

// --- CONFIGURAÇÕES DA API REAL (APENAS PARA REFERÊNCIA FUTURA) ---
const bool _useRealApi = false; // Mude para TRUE para ativar a API HTTP real

class GlpiApiService {
  
  // ====================================================================
  // 1. AUTENTICAÇÃO (MOCKADO / FUTURO HTTP)
  // ====================================================================
  Future<String?> authenticate(String username, String password) async {
    // ---------------------- CÓDIGO DE SIMULAÇÃO (MOCK) ----------------------
    if (!_useRealApi) {
      debugPrint('MOCK: Tentativa de login simulado com: $username');
      // Simula tempo de requisição (Requisito: Desempenho < 2s)
      await Future.delayed(const Duration(milliseconds: 500)); 

      if (username == 'user' && password == 'password') {
        return 'user_session_token_MOCK'; 
      } else {
        return null; // Falha na autenticação simulada
      }
    }
    // ------------------------ CÓDIGO DE API REAL (COMENTADO) ------------------------
    /*
    const String _glpiBaseUrl = "http://seu-servidor-glpi.com/apirest.php/";
    const String _glpiAppToken = "SEU_APP_TOKEN_GLPI";

    final url = Uri.parse(_glpiBaseUrl + 'InitSession');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json', 'App-Token': _glpiAppToken},
      body: json.encode({'login': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['session_token']; // Retorna o token de sessão real
    } else {
      debugPrint('HTTP: Falha na autenticação. Status: ${response.statusCode}');
      return null;
    }
    */
    return null; 
  }

  // ====================================================================
  // 2. CRIAÇÃO DE TICKET (MOCKADO / FUTURO HTTP)
  // ====================================================================
  Future<Map<String, dynamic>> createTicket(Map<String, dynamic> formData, String sessionToken) async {
    debugPrint('Preparando envio do chamado ${formData['assunto']}...');

    // ---------------------- CÓDIGO DE SIMULAÇÃO (MOCK) ----------------------
    if (!_useRealApi) {
      // O payload é criado AQUI para ser usado localmente no MOCK, removendo o aviso.
      final payload = {
        "input": {
          "name": formData['assunto'],
          "content": "Detalhes:\n${formData['descricao']}\nLocalização: ${formData['localizacao']}",
          "session_token": sessionToken,
          // ... mais campos mapeados do GLPI (itilcategories_id, urgency, etc.)
        }
      };

      // Usando o payload para que o analisador do Dart não gere o aviso.
      debugPrint('MOCK Payload (Não enviado via HTTP): ${json.encode(payload)}');
      
      try {
        // Simula falha de rede intermitente (para testar offline/sincronização)
        if (DateTime.now().second % 10 < 3) {
          throw Exception('Simulação: Falha na conexão de rede.');
        }

        // Simula tempo de resposta do servidor (REQUISITO: Desempenho < 2s)
        await Future.delayed(const Duration(milliseconds: 1500)); 
        
        // Sucesso simulado
        return {
          'success': true,
          'ticket_id': DateTime.now().millisecondsSinceEpoch.toString().substring(5),
        };

      } catch (e) {
        return {
          'success': false,
          'error_message': 'Falha na conexão ou servidor indisponível (MOCK): $e',
        };
      }
    }
    // ------------------------ CÓDIGO DE API REAL (COMENTADO) ------------------------
    /*
    const String _glpiBaseUrl = "http://seu-servidor-glpi.com/apirest.php/";
    const String _glpiAppToken = "SEU_APP_TOKEN_GLPI";

    final payload = {
      "input": {
        "name": formData['assunto'],
        "content": "Detalhes:\n${formData['descricao']}\nLocalização: ${formData['localizacao']}",
        "session_token": sessionToken,
      }
    };

    try {
      final url = Uri.parse(_glpiBaseUrl + 'Ticket');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json', 
          'App-Token': _glpiAppToken,
          'Session-Token': sessionToken,
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {'success': true, 'ticket_id': data['id'].toString()};
      } else {
        return {'success': false, 'error_message': 'Erro HTTP: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'error_message': 'Erro de rede real: $e'};
    }
    */
    return {'success': false, 'error_message': 'A API real não foi implementada ou ativada.'};
  }
  
  // ====================================================================
  // NOVO: 3. ATUALIZAÇÃO DE STATUS DE TICKET (MOCKADO)
  // ====================================================================
  Future<Map<String, dynamic>> updateTicketStatus(String ticketId, String newStatus, String sessionToken) async {
    debugPrint('Preparando atualização do ticket $ticketId para status: $newStatus');

    if (!_useRealApi) {
      try {
        // Simula falha de rede intermitente (para testar offline/sincronização)
        if (DateTime.now().second % 10 < 2) {
          throw Exception('Simulação: Falha na conexão de rede durante a atualização.');
        }

        // Simula tempo de resposta do servidor
        await Future.delayed(const Duration(milliseconds: 800)); 
        
        // Sucesso simulado
        return {
          'success': true,
          'message': 'Status do ticket $ticketId atualizado para $newStatus com sucesso!',
        };

      } catch (e) {
        return {
          'success': false,
          'error_message': 'Falha na conexão ou servidor indisponível (MOCK): $e',
        };
      }
    }
    // ------------------------ CÓDIGO DE API REAL (COMENTADO) ------------------------
    /*
    const String _glpiBaseUrl = "http://seu-servidor-glpi.com/apirest.php/";
    const String _glpiAppToken = "SEU_APP_TOKEN_GLPI";

    // Mapeamento de status para IDs GLPI (Exemplo)
    final Map<String, int> statusMap = {
      'Novo': 1,
      'Pendente': 2,
      'Em andamento': 3,
      'Concluído': 6,
    };
    
    final statusId = statusMap[newStatus] ?? 1;

    final payload = {
      "input": {
        "id": ticketId,
        "status": statusId,
      }
    };

    try {
      final url = Uri.parse(_glpiBaseUrl + 'Ticket/$ticketId');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json', 
          'App-Token': _glpiAppToken,
          'Session-Token': sessionToken,
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Status atualizado com sucesso.'};
      } else {
        return {'success': false, 'error_message': 'Erro HTTP: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'error_message': 'Erro de rede real: $e'};
    }
    */
    return {'success': false, 'error_message': 'A API real não foi implementada ou ativada.'};
  }

  // ====================================================================
  // 4. CONSULTA DE TICKETS (MOCKADO / FUTURO HTTP)
  // ====================================================================
  Future<List<Map<String, dynamic>>> getTickets(String sessionToken) async {
    // ---------------------- CÓDIGO DE SIMULAÇÃO (MOCK) ----------------------
    if (!_useRealApi) {
      await Future.delayed(const Duration(seconds: 1));
      return [
        {"id": "TKT100", "assunto": "Ar-Condicionado: Sala B", "status": "Novo", "serviceName": "Ar-Condicionado"},
        {"id": "TKT101", "assunto": "Elétrica: Troca de Lâmpada", "status": "Em andamento", "serviceName": "Elétrica"},
        {"id": "TKT102", "assunto": "Jardinagem: Podar árvore", "status": "Concluído", "serviceName": "Jardinagem"},
      ];
    }
    // ------------------------ CÓDIGO DE API REAL (COMENTADO) ------------------------
    /*
    const String _glpiBaseUrl = "http://seu-servidor-glpi.com/apirest.php/";
    const String _glpiAppToken = "SEU_APP_TOKEN_GLPI";

    final url = Uri.parse(_glpiBaseUrl + 'Ticket?expand_dropdowns=true&sort=date');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json', 
        'App-Token': _glpiAppToken,
        'Session-Token': sessionToken,
      },
    );
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((e) => e as Map<String, dynamic>).toList(); // Retorna dados reais
    } else {
      return []; // Retorna lista vazia em caso de falha
    }
    */
    return [];
  }
}