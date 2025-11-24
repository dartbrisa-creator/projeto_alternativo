import 'package:flutter/material.dart';
import 'form_template.dart';

class ArCondicionadoFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Sala/Escritório', 
    'Local (Root 70): Sala de Reunião', 
    'Local (Root 70): Área Técnica/Servidores',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (ITILCategory Root 1 - Exemplo)
  static const List<String> _tipoOptions = [
    'Manutenção Preventiva Agendada', 
    'Aparelho Não Liga', 
    'Vazamento/Gotejamento',
    'Barulho Anormal (Root 1)',
    'Outro'
  ];

  const ArCondicionadoFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // Todos os campos padrão são incluídos
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true, 
      includeAnexo: true,
    );
  }
}