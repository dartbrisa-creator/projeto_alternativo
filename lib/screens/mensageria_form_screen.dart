import 'package:flutter/material.dart';
import 'form_template.dart';

class MensageriaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 36)
  static const List<String> _localizacaoOptions = [
    'Local (Root 36): Protocolo',
    'Local (Root 36): Sala de Expedição',
    'Local (Root 36): Recepção Principal',
    'Local (Root 36): Outro',
  ];

  // Opções de Tipo (ITILCategory Root 128 - Exemplo)
  static const List<String> _tipoOptions = [
    'Entrega Interna',
    'Coleta de Malote',
    'Entrega Externa Urgente',
    'Registro/Protocolo',
    'Outro (Root 128)',
  ];

  const MensageriaFormScreen({super.key, required this.serviceName});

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
