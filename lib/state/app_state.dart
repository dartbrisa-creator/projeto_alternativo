import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/glpi_api_service.dart';
import '../models/glpi_ticket.dart';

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
  
  Future<String> submitTicket(Map<String, dynamic> formData) async {
    // 1. Tenta criar o ticket online
    final success = await _apiService.createTicket(formData, _sessionToken ?? '');
    
    if (success == true) {
      // 2. Se for sucesso, retorna uma mensagem positiva
      return "Chamado registrado no GLPI com sucesso!";
    } else {
      // 3. Se falhar (modo offline ou erro de rede), salva localmente
      final newTicket = GlpiTicket.fromMap(formData);
      _pendingTickets.add(newTicket);
      
      // Lógica futura real: Salvar a lista _pendingTickets no SharedPreferences
      
      notifyListeners();
      return "Falha ao conectar. Chamado salvo localmente e será sincronizado em breve.";
    }
  }

  // Método para tentar sincronizar tickets pendentes
  Future<int> synchronizeTickets() async {
    if (_pendingTickets.isEmpty) return 0;

    int syncedCount = 0;
    List<GlpiTicket> failedTickets = [];

    for (var ticket in _pendingTickets) {
      // Tenta enviar o ticket pendente para a API
      // O ticket.toMap() garante que os dados estão prontos para o serviço
      final success = await _apiService.createTicket(ticket.toMap(), _sessionToken ?? '');

      if (success == true) {
        syncedCount++;
      } else {
        // Mantém na lista se a sincronização falhar novamente
        failedTickets.add(ticket);
      }
    }

    _pendingTickets = failedTickets;
    
    // Lógica futura real: Atualizar a lista salva no SharedPreferences
    
    notifyListeners();
    return syncedCount;
  }
}