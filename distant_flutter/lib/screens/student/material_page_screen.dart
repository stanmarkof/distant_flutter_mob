import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/material.dart' as models;

class MaterialPageScreen extends StatefulWidget {
  final int materialId;

  const MaterialPageScreen({super.key, required this.materialId});

  @override
  State<MaterialPageScreen> createState() => _MaterialPageScreenState();
}

class _MaterialPageScreenState extends State<MaterialPageScreen> {
  models.Material? material;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadMaterial();
  }

  Future<void> loadMaterial() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiService();
      final loadedMaterial = await apiService.getMaterial(widget.materialId);
      setState(() {
        material = loadedMaterial;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Ошибка загрузки: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(material?.title ?? 'Материал'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: loadMaterial,
                        child: const Text('Повторить'),
                      ),
                    ],
                  ),
                )
              : material == null
                  ? const Center(child: Text('Материал не найден'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            material!.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            material!.content,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
    );
  }
}

