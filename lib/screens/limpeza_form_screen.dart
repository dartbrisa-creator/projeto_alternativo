import 'package:flutter/material.dart';
import 'form_template.dart';

class LimpezaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 27, profundidade -3)
  static const List<String> _localizacaoOptions = [
    'Local (Root 27): Banheiro Social', 
    'Local (Root 27): Área de Copa/Cozinha', 
    'Local (Root 27): Corredor',
    'Local (Root 27): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 45 - Exemplo)
  static const List<String> _tipoOptions = [
    'Limpeza de Emergência', 
    'Higienização de Sanitário', 
    'Limpeza de Janelas',
    'Solicitação de Material de Limpeza (Root 45)'
  ];

  const LimpezaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // O campo Urgência não está presente no JSON de Limpeza
      includeUrgencia: false, 
      
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeAnexo: true,
    );
  }
}