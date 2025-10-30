import 'package:flutter/material.dart';

class ConfigurePage extends StatefulWidget {
  const ConfigurePage({super.key});

  @override
  State<ConfigurePage> createState() => _ConfigurePageState();
}

class _ConfigurePageState extends State<ConfigurePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Configure"),
      ),
      body: Center(
        child: Text(
          "This is Configure Page",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}