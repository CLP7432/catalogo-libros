import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class NewBookPage extends StatefulWidget {
  const NewBookPage({super.key});
  @override
  State<NewBookPage> createState() => _NewBookPageState();
}

class _NewBookPageState extends State<NewBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _year = TextEditingController();
  final _description = TextEditingController();
  String? _imagePath;
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _year.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (x != null) setState(() => _imagePath = x.path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecciona una imagen")),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final ok = await ApiService.createBook(
        title: _title.text.trim(),
        author: _author.text.trim(),
        year: int.parse(_year.text.trim()),
        description: _description.text.trim(),
        imagePath: _imagePath!,
      );
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Libro creado")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al crear libro")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imgName = _imagePath == null ? "Sin imagen seleccionada" : _imagePath!.split('/').last;
    return Scaffold(
      appBar: AppBar(title: const Text("Nuevo libro")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: "Título"),
                validator: (v) => (v == null || v.trim().isEmpty) ? "Requerido" : null,
              ),
              TextFormField(
                controller: _author,
                decoration: const InputDecoration(labelText: "Autor"),
                validator: (v) => (v == null || v.trim().isEmpty) ? "Requerido" : null,
              ),
              TextFormField(
                controller: _year,
                decoration: const InputDecoration(labelText: "Año"),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Requerido";
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 1) return "Año inválido";
                  return null;
                },
              ),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(labelText: "Descripción"),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _sending ? null : _pickImage,
                    icon: const Icon(Icons.image),
                    label: const Text("Seleccionar imagen"),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(imgName, overflow: TextOverflow.ellipsis)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _sending ? null : _submit,
                  icon: _sending
                      ? const SizedBox(
                      width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save),
                  label: Text(_sending ? "Guardando..." : "Guardar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
