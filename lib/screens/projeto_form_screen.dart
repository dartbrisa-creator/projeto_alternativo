import 'package:flutter/material.dart';
import 'form_template.dart';
import '../widgets/custom_dropdown_field.dart';

class ProjetoFormScreen extends StatelessWidget {
  final String serviceName;

  // Opções para o campo Tipo (Detalhamento)
  static const List<String> _tipoOptions = [
    "Projetos DCMPC", 
    "Projetos Secretaria Executiva GG", 
    "Gestão de Espaços", 
    "Outras atividades"
  ];
  
  // Opções de Localização (Extraídas do JSON - root 70)
  static const List<String> _localizacaoOptions = [
    'Local (Root 70): Sede Principal', 
    'Local (Root 70): Anexo I', 
    'Local (Root 70): Outro'
  ];

  // Opções para o campo Divisão / Departamento (glpiselect Entity root 1)
  // Nota: Em uma app real, estas viriam de uma API
  static const List<String> _divisaoOptions = [
    'Divisão/Departamento 1', 
    'Divisão/Departamento 2', 
    'Outro'
  ];


  const ProjetoFormScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return FormTemplate(
      serviceName: serviceName,
      localizacaoOptions: _localizacaoOptions,
      tipoServicoOptions: _tipoOptions,
      
      // O campo "Este atendimento é para quem?" NÃO EXISTE neste formulário.
      includeNomePessoa: false,
      // O campo de localização é obrigatório (e incluído por padrão)
      includeLocalizacao: true,
      // Urgência é opcional (e incluída por padrão)
      includeUrgencia: true, 
      includeAnexo: true,
      
      // CAMPO EXTRA: Adiciona o Dropdown de Divisão/Departamento
      extraFieldsBuilder: (BuildContext ctx, Function(String?) onChanged) {
        return CustomDropdownField(
          label: 'Divisão / Departamento',
          items: _divisaoOptions,
          isRequired: true,
          // O onChanged do Template armazena o valor em _extraDropdownValue
          onChanged: onChanged, 
        );
      },
    );
  }
}