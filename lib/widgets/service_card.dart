import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../data/service_data.dart';
import '../screens/generic_form_screen.dart';



// 1. MAPA QUE ASSOCIA O NOME DO SERVIÇO À FUNÇÃO CONSTRUTORA DO SEU WIDGET
final Map<String, Widget Function(String)> formRouteMap = {


};

class ServiceCard extends StatelessWidget {
  final ServiceCategory service;

  const ServiceCard({super.key, required this.service});

  // 2. NO BUILD, USAMOS O MAPA DE ROTAS
  @override
  Widget build(BuildContext context) {
    // Tenta encontrar o construtor do formulário no mapa
    final formBuilder = formRouteMap[service.name];
    
    // Define a tela de destino (usa o construtor específico ou o Genérico como fallback)
    final Widget targetScreen = formBuilder != null 
        ? formBuilder(service.name)
        : GenericFormScreen(serviceName: service.name);

    return InkWell(
      onTap: () {
        // Lógica de Navegação UNIFICADA
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => targetScreen,
          ),
        );
      },
      child: Container(
        // ... (CÓDIGO DE ESTILIZAÇÃO DO CARD PERMANECE O MESMO)
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: service.color.withOpacity(0.5), width: 1.5), 
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2), 
            ),
          ],
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            FaIcon(
              service.icon,
              size: 32.0,
              color: service.color,
            ),
            const SizedBox(height: 10.0),
            Text(
              service.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Observação: Lembre-se de criar a classe TecnicoDeRedesScreen
// no arquivo tecnico_de_redes.dart (ou GenericFormScreen se ela ainda não existir).