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
  ServiceCategory(name: "Carregadores", icon: FontAwesomeIcons.peopleCarry,  color: Color(0xFFBF9000), route: '/form/carregadores'),
  ServiceCategory(name: "Mensageria", icon: FontAwesomeIcons.envelope, color: Color(0xFFBF9000), route: '/form/mensageria'),
  ServiceCategory(name: "Pedreiro", icon: FontAwesomeIcons.screwdriverWrench, color: Color(0xFF990000), route: '/form/pedreiro'),
  ServiceCategory(name: "Pintura", icon: FontAwesomeIcons.paintRoller, color: Color(0xFF990000), route: '/form/pintura'),
  ServiceCategory(name: "Ar-Condicionado", icon: FontAwesomeIcons.snowflake, color: Color(0xFF990000), route: '/form/ar_condicionado'),
  ServiceCategory(name: "Carregadores", icon: FontAwesomeIcons.peopleCarry, color: Color(0xFFBF9000), route: '/form/carregadores'),
  ServiceCategory(name: "Jardinagem", icon: FontAwesomeIcons.leaf, color: Color(0xFFBF9000), route: '/form/jardinagem'),
  ServiceCategory(name: "Limpeza", icon: FontAwesomeIcons.broom, color: Color(0xFFBF9000), route: '/form/limpeza'),
  ServiceCategory(name: "Marcenaria", icon: FontAwesomeIcons.toolbox, color: Color(0xFF990000), route: '/form/marcenaria'),
  ServiceCategory(name: "Copa", icon: FontAwesomeIcons.mugHot, color: Color(0xFFBF9000), route: '/form/copa'),
  ServiceCategory(name: "Elevadores", icon: FontAwesomeIcons.upDown, color: Color(0xFF990000), route: '/form/elevadores'),
  ServiceCategory(name: "Elétrica", icon: FontAwesomeIcons.bolt, color: Color(0xFF990000), route: '/form/eletrica'),
  ServiceCategory(name: "Hidráulica", icon: FontAwesomeIcons.faucet, color: Color(0xFF990000), route: '/form/hidraulica'),
  ServiceCategory(name: "Projeto", icon: FontAwesomeIcons.solidPenToSquare, color: Color(0xFF990000), route: '/form/projeto'),
  ServiceCategory(name: "Técnico de Redes", icon: FontAwesomeIcons.networkWired, color: Color(0xFF990000), route: '/form/redes'),

];
