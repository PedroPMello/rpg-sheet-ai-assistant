import 'package:flutter/material.dart';

class Editor extends StatelessWidget {
  final TextEditingController controlador;
  final String rotulo;
  final String dica;
  final IconData? icone;
  final String? Function(String?)? validador;

  const Editor(
    this.controlador,
    this.rotulo,
    this.dica, {
    super.key,
    this.icone,
    this.validador,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextFormField(
        controller: controlador,
        validator: (value) {
          if (value == null || value.isEmpty) return 'Campo obrigatório';
          if (validador != null) return validador!(value);
          if (value.length > 100) return 'Digite até 100 caracteres';
          return null;
        },
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          icon: icone != null ? Icon(icone) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
          labelText: rotulo,
          hintText: dica,
        ),
      ),
    );
  }
}
