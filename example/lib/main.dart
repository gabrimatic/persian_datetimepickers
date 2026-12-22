import 'package:material_ui/material_ui.dart';
import 'package:persian_datetimepickers/persian_datetimepickers.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.purple),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.purple,
        brightness: Brightness.dark,
      ),
      home: const PersianDatePickersExample(),
    );
  }
}

class PersianDatePickersExample extends StatefulWidget {
  const PersianDatePickersExample({super.key});

  @override
  State<PersianDatePickersExample> createState() =>
      _PersianDatePickersExampleState();
}

class _PersianDatePickersExampleState extends State<PersianDatePickersExample> {
  DateTime? _date;
  TimeOfDay? _time;

  Future<void> _pickJalaliDate() async {
    final date = await showPersianDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      persianDigits: true,
      previewText: (date) => date.toFancyString(persianDigits: true),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickGregorianDate() async {
    final date = await showPersianDatePicker(
      context: context,
      initialDate: _date,
      isJalali: false,
      persianDateTimeStyle: PersianDateTimeStyle(color: Colors.orange),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showPersianTimePicker(
      context: context,
      initialTime: _time,
      persianDigits: true,
    );
    if (time != null) setState(() => _time = time);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Persian datetime pickers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Pick a Jalali date'),
              subtitle: Text(
                _date?.toFancyString(persianDigits: true) ?? 'No date picked',
              ),
              onTap: _pickJalaliDate,
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Pick a Gregorian date'),
              subtitle: Text(
                _date?.toFancyString(isJalali: false) ?? 'No date picked',
              ),
              onTap: _pickGregorianDate,
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Pick a time'),
              subtitle: Text(
                _time?.toFancyString(persianDigits: true) ?? 'No time picked',
              ),
              onTap: _pickTime,
            ),
          ),
        ],
      ),
    );
  }
}
