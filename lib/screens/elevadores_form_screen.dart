import 'package:flutter/material.dart';
import 'form_template.dart'; 

class ElevadoresFormScreen extends StatelessWidget {
  final String serviceName;
  
  // Opções de Tipo (Extraídas do JSON de Elevadores - Detalhamento)
  static const List<String> _tipoOptions = [
    "Iluminação", 
    "Parado", 
    "Velocidade subida/descida", 
    "Ventilação", 
    "Outras Atividades"
  ];

  // O JSON de Elevadores não tem campo de Localização na seção Dados Gerais.
  static const List<String> _localizacaoOptions = [];

  // Urgência (padrão 3) é incluída no FormTemplate, mas aqui garantimos as opções.
  static const List<String> _urgenciaOptions = [
    '3 - Média (Padrão)', 
    '1 - Baixa', 
    '5 - Alta', 
  ];


  const ElevadoresFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    // Retorna o FormTemplate, injetando as opções e a lógica específica.
    return FormTemplate( 
      serviceName: serviceName,
      
      // CONFIGURAÇÃO DOS CAMPOS DE DADOS GERAIS
      // Localização é desativada, pois não está presente na seção Dados Gerais do JSON de Elevadores.
      localizacaoOptions: _localizacaoOptions,
      includeLocalizacao: false, 
      
      // Nome da Pessoa é condicional no Template (Se for 'Para outra Pessoa')
      includeNomePessoa: true, 
      
      // Urgência é opcional (required: 0) e utiliza as opções.
      urgenciaOptions: _urgenciaOptions,
      includeUrgencia: true, 

      // CONFIGURAÇÃO DOS CAMPOS DE DETALHAMENTO
      tipoServicoOptions: _tipoOptions,
      
      // O campo Anexar Arquivo é opcional (required: 0).
      includeAnexo: true,
      
      // Não há campos extras (extraFieldsBuilder) para Elevadores.
      extraFieldsBuilder: null, 
    );
  }
}