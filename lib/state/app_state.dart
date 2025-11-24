import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/glpi_api_service.dart';
import '../models/glpi_ticket.dart';
import 'dart:convert'; // Necessário para serializar/desserializar a lista de tickets

class AppState extends ChangeNotifier {
  // --- Dependências ---
  final GlpiApiService _apiService ;
  
  // --- Estado de Autenticação ---
  bool _isAuthenticated = false;
  String? _sessionToken; // Token GLPI/AD real
  
  // --- Estado de Tickets Offline ---
  List<GlpiTicket> _pendingTickets = [];

  bool get isAuthenticated => _isAuthenticated;
  List<GlpiTicket> get pendingTickets => _pendingTickets;

  // Construtor: Carrega estado e tickets ao iniciar
  AppState(this._apiService) {
    _loadState();
    _loadPendingTickets(); // CARREGA TICKETS PENDENTES AO INICIAR
  }

  // NOVO: Método para salvar a fila de tickets pendentes no storage local
  Future<void> _savePendingTickets() async {
    final prefs = await SharedPreferences.getInstance();
    // Converte a lista de objetos GlpiTicket para uma lista de strings JSON
    final ticketsJson = _pendingTickets
        .map((ticket) => json.encode(ticket.toMap()))
        .toList();
    await prefs.setStringList('pendingTickets', ticketsJson);
  }

  // NOVO: Método para carregar a fila de tickets pendentes do storage local
  Future<void> _loadPendingTickets() async {
    final prefs = await SharedPreferences.getInstance();
    final ticketsJson = prefs.getStringList('pendingTickets') ?? [];
    // Converte a lista de strings JSON de volta para GlpiTicket
    _pendingTickets = ticketsJson
        .map((jsonString) => GlpiTicket.fromMap(json.decode(jsonString)))
        .toList();
    notifyListeners();
  }


  // Método para carregar o estado salvo localmente (Requisito Offline)
  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    // No projeto real, você buscaria o token salvo
    _sessionToken = prefs.getString('sessionToken'); 
    
    // CORREÇÃO: Verificamos explicitamente se o token NÃO é nulo
    _isAuthenticated = _sessionToken != null; 
    
    // Lógica futura real: carregar a fila de tickets pendentes do storage local
    
    notifyListeners();
  }

  // --- Lógica de Autenticação (Chamada pela LoginScreen) ---
  // Resolve o erro: The method 'authenticate' isn't defined
  Future<bool> authenticate(String user, String password) async {
    final token = await _apiService.authenticate(user, password);
    
    if (token != null) {
      _sessionToken = token;
      _isAuthenticated = true;
      // No projeto real: Salvar o token no SharedPreferences (ou Secure Storage)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sessionToken', token);
      
      notifyListeners();
      // Tenta sincronizar tickets pendentes após o login
      synchronizeTickets(); 
      return true;
    } else {
      _isAuthenticated = false;
      _sessionToken = null;
      notifyListeners();
      return false;
    }
  }

  void logout() async {
    _isAuthenticated = false;
    _sessionToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('sessionToken');
    notifyListeners();
  }

  // --- Lógica de Criação e Sincronização de Tickets (Requisito: Offline) ---
  
  // REMOÇÃO DO @override: Agora o método não gera mais o aviso de análise.
  Future<String> submitTicket(Map<String, dynamic> formData) async {
    // ----------------------------------------------------
    // LÓGICA DE TESTE: IGNORA A CHAMADA DE API E SALVA OFFLINE
    // ----------------------------------------------------
    
    final newTicket = GlpiTicket.fromMap(formData);
    _pendingTickets.add(newTicket);
    
    await _savePendingTickets(); // Salva a lista atualizada localmente
    
    notifyListeners();
    // Mensagem indicando que o formulário foi processado e salvo (offline)
    return "Chamado salvo com sucesso e pronto para sincronizar (TESTE)."; 
  }


  // NOVO: Método para buscar a lista de tickets (online mock + offline)
  Future<List<Map<String, dynamic>>> fetchTickets() async {
    List<Map<String, dynamic>> onlineTickets = [];
    
    // 1. Busca tickets online (MOCK) se autenticado.
    if (_isAuthenticated && _sessionToken != null) {
      onlineTickets = await _apiService.getTickets(_sessionToken!); 
    }
    
    // 2. Converte tickets pendentes (offline) para Map e adiciona status.
    final offlineTickets = _pendingTickets.map((t) {
      return t.toMap()
        ..['id'] = 'OFFLINE-${t.assunto.hashCode.abs()}' // ID Fictício
        ..['status'] = 'Pendente (Offline)' // Status claro
        ..['serviceName'] = t.serviceName; // Adiciona o nome do serviço para exibição
    }).toList();
    
    // 3. Combina e retorna: pendentes primeiro para destaque
    return [...offlineTickets, ...onlineTickets];
  }


  // Método para tentar sincronizar tickets pendentes
  Future<int> synchronizeTickets() async {
    if (_pendingTickets.isEmpty) return 0;

    int syncedCount = 0;
    List<GlpiTicket> failedTickets = [];

    for (var ticket in _pendingTickets) {
      // Tenta enviar o ticket pendente para a API
      // O ticket.toMap() garante que os dados estão prontos para o serviço
      // Nota: A API real simularia o sucesso ou falha aqui
      final result = await _apiService.createTicket(ticket.toMap(), _sessionToken ?? '');

      if (result['success'] == true) {
        syncedCount++;
      } else {
        // Mantém na lista se a sincronização falhar novamente
        failedTickets.add(ticket);
      }
    }

    _pendingTickets = failedTickets;
    
    await _savePendingTickets(); // Atualiza a lista salva no SharedPreferences
    
    notifyListeners();
    return syncedCount;
  }
}