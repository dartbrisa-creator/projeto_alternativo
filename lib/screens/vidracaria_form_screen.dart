import 'package:flutter/material.dart';
import 'form_template.dart';
import '../widgets/custom_dropdown_field.dart';

class VidracariaFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Janela/Esquadria', 
    'Local (Root 70): Porta de Vidro', 
    'Local (Root 70): Vitrine/Divisória',
    'Local (Root 70): Outro'
  ];

  // Opções de Tipo (Extraídas do JSON - campo 'Tipo' select)
  static const List<String> _tipoOptions = [
    "Instalação", 
    "Medição", 
    "Remoção", 
    "Troca"
  ];

  // Opções de Serviço (ITILCategory Root 94 - Exemplo do GLPI)
  static const List<String> _servicoOptions = [
    'Vidro Quebrado',
    'Manutenção de Esquadria',
    'Troca de Borracha/Vedação',
    'Outro (Root 94)'
  ];

  const VidracariaFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    // Usaremos o campo 'Tipo' do Detalhamento do FormTemplate (Tipo Detalhamento)
    // para o campo 'Serviço' (ITILCategory 94) do GLPI, pois o FormTemplate
    // só tem um dropdown de Tipo por padrão.

    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      
      // O 'tipoServicoOptions' (dropdown padrão) mapeará para o campo "Serviço" (ITIL Category 94)
      tipoServicoOptions: _servicoOptions,
      
      includeLocalizacao: true, 
      includeNomePessoa: true, 
      includeUrgencia: true, 
      includeAnexo: true,

      // CAMPO EXTRA: Adiciona o Dropdown do 'Tipo' (o select fixo do JSON)
      // Este campo deve aparecer antes do Assunto e Descrição no Detalhamento.
      extraFieldsBuilder: (BuildContext ctx, Function(String?) onChanged) {
        return CustomDropdownField(
          label: 'Tipo de Atendimento', // Nome do campo do JSON
          items: _tipoOptions,
          isRequired: true,
          // O onChanged do Template armazena o valor em _extraDropdownValue
          onChanged: onChanged, 
        );
      },
    );
  }
}