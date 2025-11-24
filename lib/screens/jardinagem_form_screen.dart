import 'package:flutter/material.dart';
import 'form_template.dart';

class JardinagemFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 31, profundidade -3)
  static const List<String> _localizacaoOptions = [
    'Local (Root 31): Área Externa Principal', 
    'Local (Root 31): Canteiro do Estacionamento', 
    'Local (Root 31): Floreira da Recepção',
    'Local (Root 31): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 37 - Exemplo)
  static const List<String> _tipoOptions = [
    'Poda de Árvore/Arbusto', 
    'Limpeza de Canteiro', 
    'Implantação de Paisagismo',
    'Remoção de Resíduos Verdes',
    'Outro (Root 37)'
  ];

  const JardinagemFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // O campo Urgência não está presente no JSON de Jardinagem
      includeUrgencia: false, 
      
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeAnexo: true,
    );
  }
}