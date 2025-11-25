// Este modelo de dados representa um Ticket do GLPI para a fila de sincronização (Operação Offline).
// Ele contém todos os campos essenciais do formulário de Ar-Condicionado, garantindo
// a compatibilidade com os métodos toMap e fromMap exigidos pelo 'shared_preferences'.

class GlpiTicket {
  final String serviceName;
  final String atendimentoPara;
  final String? nomePessoa; // Condicional, pode ser nulo
  final String localizacao;
  final String telefone;
  final String? urgencia; // Opcional
  final String tipo; // Detalhamento
  final String assunto;
  final String descricao;
  final String? anexoPath; // NOVO: Caminho local do arquivo/foto
  final String? anexoName; // NOVO: Nome do arquivo/foto

  GlpiTicket({
    required this.serviceName,
    required this.atendimentoPara,
    this.nomePessoa,
    required this.localizacao,
    required this.telefone,
    this.urgencia,
    required this.tipo,
    required this.assunto,
    required this.descricao,
    this.anexoPath, // NOVO
    this.anexoName, // NOVO
  });

  // Converte o objeto GlpiTicket para um Map (para salvar no SharedPreferences/JSON)
  Map<String, dynamic> toMap() {
    return {
      'serviceName': serviceName,
      'atendimentoPara': atendimentoPara,
      'nomePessoa': nomePessoa,
      'localizacao': localizacao,
      'telefone': telefone,
      'urgencia': urgencia,
      'tipo': tipo,
      'assunto': assunto,
      'descricao': descricao,
      'anexoPath': anexoPath, // NOVO
      'anexoName': anexoName, // NOVO
    };
  }

  // Cria um objeto GlpiTicket a partir de um Map (para carregar do SharedPreferences/JSON)
  factory GlpiTicket.fromMap(Map<String, dynamic> map) {
    return GlpiTicket(
      serviceName: map['serviceName'] ?? '',
      atendimentoPara: map['atendimentoPara'] ?? '',
      // Note: O operador 'as String?' é importante para campos opcionais (nullable)
      nomePessoa: map['nomePessoa'] as String?,
      localizacao: map['localizacao'] ?? '',
      telefone: map['telefone'] ?? '',
      urgencia: map['urgencia'] as String?,
      tipo: map['tipo'] ?? '',
      assunto: map['assunto'] ?? '',
      descricao: map['descricao'] ?? '',
      anexoPath: map['anexoPath'] as String?, // NOVO
      anexoName: map['anexoName'] as String?, // NOVO
    );
  }
}