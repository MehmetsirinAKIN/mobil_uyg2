import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

class StepSortGame extends StatefulWidget {
  final VoidCallback onSuccess;
  const StepSortGame({super.key, required this.onSuccess});

  @override
  State<StepSortGame> createState() => _StepSortGameState();
}

class _StepSortGameState extends State<StepSortGame> {
  List<String> steps = [
    'Ayakları yıka',
    'Niyet et',
    'Ellerini yıka',
    'Ağız ve burunu yıka',
    'Yüzünü yıka',
    'Kolları yıka',
    'Başını mesh et',
    'Kulaklarını mesh et',
  ];

  final List<String> correctOrder = [
    'Niyet et',
    'Ellerini yıka',
    'Ağız ve burunu yıka',
    'Yüzünü yıka',
    'Kolları yıka',
    'Başını mesh et',
    'Kulaklarını mesh et',
    'Ayakları yıka',
  ];

  @override
  void initState() {
    super.initState();
    steps.shuffle(); // karıştırılmış başlasın
  }

  void checkOrder() {
    if (ListEquality().equals(steps, correctOrder)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Tebrikler! Doğru sıradasın.")),
      );
      widget.onSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Sıralama hatalı, tekrar dene.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text("Adımları doğru sıraya göre sürükleyerek yerleştir", style: TextStyle(fontSize: 16)),
        const SizedBox(height: 20),
        Expanded(
          child: ReorderableListView(
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (oldIndex < newIndex) newIndex--;
                final item = steps.removeAt(oldIndex);
                steps.insert(newIndex, item);
              });
            },
            children: [
              for (final step in steps)
                ListTile(
                  key: ValueKey(step),
                  title: Text(step),
                  tileColor: Colors.teal.shade50,
                )
            ],
          ),
        ),
        ElevatedButton(
          onPressed: checkOrder,
          child: const Text("Kontrol Et"),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
