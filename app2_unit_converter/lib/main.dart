import 'package:flutter/material.dart';

void main() => runApp(const UtilityApp());

class UtilityApp extends StatelessWidget {
  const UtilityApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student toolkit',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xff008b79),
        ),
        home: const UtilityHome(),
      );
}

class Course {
  const Course(this.name, this.units, this.grade);
  final String name;
  final int units;
  final String grade;
  int get points => const {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0}[grade]!;
}

class UtilityHome extends StatefulWidget {
  const UtilityHome({super.key});

  @override
  State<UtilityHome> createState() => _UtilityHomeState();
}

class _UtilityHomeState extends State<UtilityHome> {
  final _valueController = TextEditingController();
  final _courseController = TextEditingController();
  final _unitsController = TextEditingController();
  String _category = 'Temperature';
  String _grade = 'A';
  String _from = '°C';
  String _to = '°F';
  final List<Course> _courses = [];

  List<String> get _units => switch (_category) {
        'Length' => ['m', 'ft', 'cm'],
        'Weight' => ['kg', 'lb', 'g'],
        _ => ['°C', '°F'],
      };

  double? get _converted {
    final input = double.tryParse(_valueController.text.trim());
    if (input == null || !input.isFinite) return null;
    if (_from == _to) return input;
    if (_from == '°C') return input * 9 / 5 + 32;
    if (_from == '°F') return (input - 32) * 5 / 9;
    if (_from == 'm') return _to == 'ft' ? input * 3.28084 : input * 100;
    if (_from == 'ft') return _to == 'm' ? input / 3.28084 : input * 30.48;
    if (_from == 'cm') return _to == 'm' ? input / 100 : input / 30.48;
    if (_from == 'kg') return _to == 'lb' ? input * 2.20462 : input * 1000;
    if (_from == 'lb') return _to == 'kg' ? input / 2.20462 : input * 453.592;
    return _to == 'kg' ? input / 1000 : input / 453.592;
  }

  double get _gpa {
    final credits = _courses.fold<int>(0, (sum, course) => sum + course.units);
    if (credits == 0) return 0;
    final points = _courses.fold<int>(
      0,
      (sum, course) => sum + course.points * course.units,
    );
    return points / credits;
  }

  void _selectCategory(String? category) {
    if (category == null) return;
    setState(() {
      _category = category;
      _from = _units.first;
      _to = _units.last;
    });
  }

  void _addCourse() {
    final name = _courseController.text.trim();
    final units = int.tryParse(_unitsController.text.trim());
    if (name.isEmpty || units == null || units <= 0 || units > 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a course name and 1–60 credit units.')),
      );
      return;
    }
    setState(() {
      _courses.add(Course(name, units, _grade));
      _courseController.clear();
      _unitsController.clear();
    });
  }

  @override
  void dispose() {
    _valueController.dispose();
    _courseController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Student toolkit'),
            bottom: const TabBar(tabs: [
              Tab(icon: Icon(Icons.swap_horiz), text: 'Converter'),
              Tab(icon: Icon(Icons.school_outlined), text: 'Quick CGPA'),
            ]),
          ),
          body: TabBarView(children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ['Temperature', 'Length', 'Weight']
                      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: _selectCategory,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _valueController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(
                    labelText: 'Value',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _unitPicker(_from, (value) => setState(() => _from = value))),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.arrow_forward),
                  ),
                  Expanded(child: _unitPicker(_to, (value) => setState(() => _to = value))),
                ]),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _converted == null
                          ? 'Enter a number to convert'
                          : '${_converted!.toStringAsFixed(2)} $_to',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Add a course', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: _courseController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Course name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _unitsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Credit units',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _grade,
                      decoration: const InputDecoration(
                        labelText: 'Grade',
                        border: OutlineInputBorder(),
                      ),
                      items: ['A', 'B', 'C', 'D', 'E', 'F']
                          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _grade = value);
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _addCourse,
                  icon: const Icon(Icons.add),
                  label: const Text('Add course'),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    title: const Text('Semester GPA'),
                    trailing: Text(
                      _gpa.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                if (_courses.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Add courses to calculate your GPA.', textAlign: TextAlign.center),
                  ),
                ..._courses.asMap().entries.map((entry) {
                  final index = entry.key;
                  final course = entry.value;
                  return Card(
                    child: ListTile(
                      title: Text(course.name),
                      subtitle: Text('${course.units} units · Grade ${course.grade}'),
                      trailing: IconButton(
                        tooltip: 'Remove course',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _courses.removeAt(index)),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ]),
        ),
      );

  Widget _unitPicker(String value, ValueChanged<String> onChanged) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        items: _units.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
        onChanged: (unit) {
          if (unit != null) onChanged(unit);
        },
      );
}
