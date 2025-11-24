import 'package:flutter/material.dart';
import 'form_template.dart';

class PedreiroFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Parede Interna',
    'Local (Root 70): Piso/Calçada',
    'Local (Root 70): Alvenaria Externa',
    'Local (Root 70): Outro',
  ];

  // Opções de Tipo (ITILCategory Root 81 - Exemplo)
  static const List<String> _tipoOptions = [
    'Reparo de Alvenaria (Tijolo/Bloco)',
    'Assentamento de Piso ou Revestimento',
    'Pequenas Obras Civis',
    'Chumbamento/Instalação de Estrutura',
    'Outro (Root 81)',
  ];

  const PedreiroFormScreen({super.key, required this.serviceName});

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
