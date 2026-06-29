import 'package:flutter/material.dart';
import 'services/validation_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Form Validation Demo',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const ValidationPage(),
    );
  }
}

class ValidationPage extends StatefulWidget {
  const ValidationPage({super.key});

  @override
  State<ValidationPage> createState() => _ValidationPageState();
}

class _ValidationPageState extends State<ValidationPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final ValidationService _service = ValidationService();

  String? nameError;
  String? emailError;
  String? passwordError;
  String? message;

  bool isLoading = false;

  Future<void> validateForm() async {
    setState(() {
      isLoading = true;
      message = null;
      nameError = null;
      emailError = null;
      passwordError = null;
    });

    try {
      final result = await _service.validate(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      setState(() {
        if (result["success"] == true) {
          message = result["message"];
        } else {
          final errors = Map<String, dynamic>.from(result["errors"] ?? {});

          nameError = errors["name"];
          emailError = errors["email"];
          passwordError = errors["password"];
        }
      });
    } catch (e) {
      setState(() {
        message = "Something went wrong.";
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    String? error,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Form Validation")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            buildField(
              label: "Name",
              controller: _nameController,
              error: nameError,
            ),
            buildField(
              label: "Email",
              controller: _emailController,
              error: emailError,
            ),
            buildField(
              label: "Password",
              controller: _passwordController,
              error: passwordError,
              obscure: true,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: isLoading ? null : validateForm,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Validate"),
            ),
            const SizedBox(height: 20),
            if (message != null)
              Text(
                message!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
