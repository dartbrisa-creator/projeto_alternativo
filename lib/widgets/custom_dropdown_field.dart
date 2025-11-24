import 'package:flutter/material.dart';

class CustomDropdownField extends StatefulWidget {
  final String label;
  final List<String> items;
  final bool isRequired;
  final String? initialValue;
  final void Function(String?) onChanged;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.items,
    this.isRequired = false,
    this.initialValue,
    required this.onChanged,
  });

  @override
  State<CustomDropdownField> createState() => _CustomDropdownFieldState();
}

class _CustomDropdownFieldState extends State<CustomDropdownField> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  // Atualiza o estado interno se o widget pai for reconstruído com um novo valor
  @override
  void didUpdateWidget(covariant CustomDropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _selectedValue = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Resolve o aviso de lint e inclui o '*' condicionalmente.
    final labelText = widget.isRequired ? '${widget.label} *' : widget.label;
    
    // Filtra valores indesejados, como o "---" que pode vir de dumps GLPI
    final effectiveItems = widget.items.where((item) => item != "---").toList();
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Usa o labelText que inclui o '*' se for obrigatório
          Text(
            labelText,
            style: const TextStyle(
              fontWeight: FontWeight.w600, 
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12.0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              // Hint opcional (mantido se "---" estiver na lista original)
              hintText: widget.items.contains("---") ? '---' : 'Selecione',
            ),
            
            // Garante que o dropdown se expanda e resolve problemas de overflow horizontal
            isExpanded: true,
            
            // Garante que o valor inicial seja nulo se não estiver na lista efetiva
            value: effectiveItems.contains(_selectedValue) ? _selectedValue : null,
            
            items: effectiveItems.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                // 2. Correção final de sintaxe e adição do ellipsis para evitar overflow
                child: Text(
                  value, 
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            
            onChanged: (newValue) {
              setState(() {
                _selectedValue = newValue;
              });
              widget.onChanged(newValue);
            },
            
            // Validador (usa _selectedValue, que é gerenciado pelo setState)
            validator: widget.isRequired && _selectedValue == null 
                ? (value) => 'Campo obrigatório'
                : null,
          ),
        ],
      ),
    );
  }
}