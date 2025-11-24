import 'package:flutter/material.dart';
import 'form_template.dart';

class PinturaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Corredor do 2º Andar',
    'Local (Root 70): Sala/Escritório',
    'Local (Root 70): Teto',
    'Local (Root 70): Outro',
  ];

  // Opções de Tipo (ITILCategory Root 85 - Exemplo)
  static const List<String> _tipoOptions = [
    'Pintura de Parede',
    'Reparo de Textura',
    'Pintura de Teto',
    'Aplicação de Verniz/Tinta Especial',
    'Outro (Root 85)',
  ];

  const PinturaFormScreen({super.key, required this.serviceName});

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
