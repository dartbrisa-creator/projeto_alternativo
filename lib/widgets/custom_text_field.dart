import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String? helperText;
  final bool isRequired;
  final TextInputType keyboardType;
  final int maxLines;
  final void Function(String)? onChanged;
  final TextEditingController? controller;

  const CustomTextField({
    super.key,
    required this.label,
    this.helperText,
    this.isRequired = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.onChanged,
    this.controller, // 2. INCLUÍDO NO CONSTRUTOR
  });


  @override
  Widget build(BuildContext context) {
    final labelText = isRequired ? '$label *' : label;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            labelText,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          if (helperText != null) 
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(helperText!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ),
          const SizedBox(height: 8),
          TextFormField(
            keyboardType: keyboardType,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: maxLines > 1 ? 10.0 : 0.0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
            maxLines: maxLines,
            validator: isRequired 
                ? (value) => (value == null || value.isEmpty) ? 'Campo obrigatório' : null 
                : null,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
