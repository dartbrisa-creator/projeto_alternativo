// lib/screens/my_tickets_screen.dart
import 'package:flutter/material.dart';

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color greenAccent = Color(0xFF00A36D);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Chamados', style: TextStyle(color: Colors.white)),
        backgroundColor: greenAccent,
        // Mantém o botão de retorno para voltar ao catálogo
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.list_alt, size: 80, color: greenAccent),
              const SizedBox(height: 20),
              const Text(
                'Em Construção',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Esta área exibirá a lista de todos os seus chamados abertos e seus respectivos status (GLPI).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.0, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}