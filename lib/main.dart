
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const EcoAcaoApp());
}

class EcoAcaoApp extends StatelessWidget {
  const EcoAcaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoAção',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF27834A),
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

// Representa cada hábito sustentável.
class Habit {
  String name;
  bool completed;

  Habit({
    required this.name,
    this.completed = false,
  });

  // Converte o hábito para um formato que pode ser salvo.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'completed': completed,
    };
  }

  // Recupera um hábito a partir dos dados armazenados.
  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      name: json['name'] as String,
      completed: json['completed'] as bool? ?? false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String storageKey = 'eco_habits_v2';

  List<Habit> habits = [];

  bool isLoading = true;

  // Hábitos utilizados somente na primeira abertura do aplicativo.
  final List<Habit> initialHabits = [
    Habit(name: 'Separar o lixo reciclável'),
    Habit(name: 'Economizar água no banho'),
    Habit(name: 'Evitar sacolas plásticas'),
    Habit(name: 'Apagar as luzes ao sair'),
  ];

  // Recupera os hábitos salvos no dispositivo.
  @override
  void initState() {
    super.initState();
    loadHabits();
  }

  Future<void> loadHabits() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedData = prefs.getString(storageKey);

      if (savedData != null) {
        final decodedData = jsonDecode(savedData);

        if (decodedData is List) {
          habits = decodedData
              .whereType<Map>()
              .where((item) => item['name'] is String)
              .map(
                (item) => Habit.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
        } else {
          habits = initialHabits
              .map((habit) => Habit(
                    name: habit.name,
                    completed: habit.completed,
                  ))
              .toList();
        }
      } else {
        habits = initialHabits
            .map((habit) => Habit(
                  name: habit.name,
                  completed: habit.completed,
                ))
            .toList();

        await saveHabits();
      }
    } catch (e) {
      // Se houver falha na leitura, utiliza a lista inicial.
      habits = initialHabits
          .map((habit) => Habit(
                name: habit.name,
                completed: habit.completed,
              ))
          .toList();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Salva todos os hábitos no armazenamento local.
  Future<void> saveHabits() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      habits.map((habit) => habit.toJson()).toList(),
    );

    await prefs.setString(storageKey, encodedData);
  }

  // Calcula a quantidade de hábitos concluídos.
  int get completedCount {
    return habits.where((habit) => habit.completed).length;
  }

  // Calcula o progresso da lista.
  double get progress {
    if (habits.isEmpty) return 0;
    return completedCount / habits.length;
  }

  // Abre a janela de cadastro de um novo hábito.
  Future<void> addHabit() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Novo hábito'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Ex: Economizar energia',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      habits.add(Habit(name: name));
    });

    await saveHabits();
  }

  // Remove um hábito e atualiza o armazenamento.
  Future<void> removeHabit(int index) async {
    setState(() {
      habits.removeAt(index);
    });

    await saveHabits();
  }

  // Marca ou desmarca um hábito como concluído.
  Future<void> toggleHabit(int index, bool? value) async {
    setState(() {
      habits[index].completed = value ?? false;
    });

    await saveHabits();
  }

  // Abre a segunda tela do aplicativo.
  void openTipsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TipsPage(
          completedCount: completedCount,
          totalCount: habits.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = habits.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8F4),
        title: const Row(
          children: [
            Icon(
              Icons.eco,
              color: Color(0xFF27834A),
              size: 30,
            ),
            SizedBox(width: 8),
            Text(
              'EcoAção',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF205B36),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: openTipsPage,
            tooltip: 'Dicas sustentáveis',
            icon: const Icon(
              Icons.lightbulb_outline,
              color: Color(0xFF205B36),
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF27834A),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Olá! Vamos cuidar do planeta?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF205B36),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Pequenas atitudes fazem uma grande diferença.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Cartão de acompanhamento do progresso.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF27834A),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Seu progresso',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$completedCount de $total hábitos concluídos',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${(progress * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 9,
                              backgroundColor: Colors.white30,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Meus hábitos',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF205B36),
                          ),
                        ),
                        Text(
                          '$total itens',
                          style: const TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Lista de hábitos cadastrados.
                    Expanded(
                      child: habits.isEmpty
                          ? const Center(
                              child: Text(
                                'Nenhum hábito cadastrado.\nAdicione seu primeiro hábito!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black54,
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: habits.length,
                              itemBuilder: (context, index) {
                                final habit = habits[index];

                                return Card(
                                  elevation: 0,
                                  color: Colors.white,
                                  margin: const EdgeInsets.only(
                                    bottom: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    leading: Checkbox(
                                      value: habit.completed,
                                      activeColor:
                                          const Color(0xFF27834A),
                                      onChanged: (value) {
                                        toggleHabit(index, value);
                                      },
                                    ),
                                    title: Text(
                                      habit.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        decoration: habit.completed
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                        color: habit.completed
                                            ? Colors.grey
                                            : const Color(0xFF333333),
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () {
                                        removeHabit(index);
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading ? null : addHabit,
        backgroundColor: const Color(0xFF27834A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo hábito'),
      ),
    );
  }
}

// Segunda tela: dicas sustentáveis e acompanhamento.
class TipsPage extends StatelessWidget {
  final int completedCount;
  final int totalCount;

  const TipsPage({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  static const List<Map<String, String>> tips = [
    {
      'title': 'Economize água',
      'description':
          'Reduza o tempo do banho e feche a torneira enquanto escova os dentes.',
      'icon': 'water_drop',
    },
    {
      'title': 'Recicle corretamente',
      'description':
          'Separe papel, plástico, vidro e metal para facilitar a reciclagem.',
      'icon': 'recycling',
    },
    {
      'title': 'Economize energia',
      'description':
          'Apague as luzes ao sair dos ambientes e aproveite a iluminação natural.',
      'icon': 'lightbulb',
    },
    {
      'title': 'Reduza o plástico',
      'description':
          'Utilize sacolas reutilizáveis e evite produtos descartáveis.',
      'icon': 'shopping_bag',
    },
    {
      'title': 'Preserve a natureza',
      'description':
          'Cuide das áreas verdes e descarte o lixo sempre nos locais adequados.',
      'icon': 'park',
    },
  ];

  IconData getIcon(String name) {
    switch (name) {
      case 'water_drop':
        return Icons.water_drop_outlined;
      case 'recycling':
        return Icons.recycling;
      case 'lightbulb':
        return Icons.lightbulb_outline;
      case 'shopping_bag':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.park_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyTip = tips[DateTime.now().day % tips.length];

    final percentage = totalCount == 0
        ? 0
        : (completedCount / totalCount * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dicas sustentáveis',
          style: TextStyle(
            color: Color(0xFF205B36),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF5F8F4),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aprenda e transforme seus hábitos!',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF205B36),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Pequenas mudanças na rotina ajudam a construir um futuro mais sustentável.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 24),

            // Diferencial criativo: dica sustentável do dia.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF27834A),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'DICA DO DIA',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Text(
                    dailyTip['title']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    dailyTip['description']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'Seu impacto',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF205B36),
              ),
            ),

            const SizedBox(height: 12),

            Card(
              elevation: 0,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(
                      Icons.eco,
                      color: Color(0xFF27834A),
                      size: 38,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$completedCount de $totalCount hábitos concluídos',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Você completou $percentage% da sua lista!',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'Mais atitudes sustentáveis',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF205B36),
              ),
            ),

            const SizedBox(height: 12),

            ...tips.map((tip) {
              return Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE6F2E8),
                    child: Icon(
                      getIcon(tip['icon']!),
                      color: const Color(0xFF27834A),
                    ),
                  ),
                  title: Text(
                    tip['title']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(tip['description']!),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
