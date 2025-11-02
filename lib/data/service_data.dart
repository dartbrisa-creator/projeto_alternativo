import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Modelo de Dados para um Serviço
class ServiceCategory {
  final String name;
  final IconData icon;
  final Color color;
  final String route; 

  const ServiceCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.route,
  });
}

// Lista de Dados (Mock Data) com os Serviços (Baseado no seu Catálogo GLPI)
const List<ServiceCategory> serviceCategories = [
  ServiceCategory(name: "Ar-Condicionado", icon: FontAwesomeIcons.snowflake, color: Color(0xFF990000), route: '/form/ar_condicionado'),
  ServiceCategory(name: "Carregadores", icon: FontAwesomeIcons.peopleCarry, color: Color(0xFFBF9000), route: '/form/carregadores'),
  ServiceCategory(name: "Projeto", icon: FontAwesomeIcons.solidPenToSquare, color: Color(0xFF990000), route: '/form/projeto'),
  ServiceCategory(name: "Técnico de Redes", icon: FontAwesomeIcons.networkWired, color: Color(0xFF990000), route: '/form/redes'),
  ServiceCategory(name: "Vidraçaria", icon: FontAwesomeIcons.tableColumns, color: Color(0xFF990000), route: '/form/vidracaria'),
];
