import 'package:flutter/material.dart';
import 'form_template.dart';

class TecnicoDeRedesScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Sala de Servidores', 
    'Local (Root 70): Ponto de Rede Específico', 
    'Local (Root 70): Escritório/Sala',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 88 - Exemplo)
  static const List<String> _tipoOptions = [
    'Problema de Conectividade (Cabo)', 
    'Solicitação de Novo Ponto de Rede', 
    'Configuração de Equipamento de Rede',
    'Problema com WiFi (Root 88)',
    'Outro'
  ];

  const TecnicoDeRedesScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Campos padrão incluídos
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true, 
      includeAnexo: true,
    );
  }
}