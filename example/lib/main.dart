import 'package:material_ui/material_ui.dart';
import 'package:persian_datetimepickers/persian_datetimepickers.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Persian Datetime Pickers',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const ReminderScreen(),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: brightness,
    );
    return ThemeData(
      // The pickers use the secondary color for the selected numbers.
      colorScheme: colorScheme.copyWith(secondary: colorScheme.primary),
    );
  }
}

/// A new reminder: the date and time open as dialogs, the birthday sits inside
/// the page.
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  DateTime _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 30);
  DateTime _birthday = DateTime(1999, 3, 21);

  Future<void> _pickJalaliDate() async {
    final date = await showPersianDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      persianDigits: true,
      monthNames: MonthNames.jalali,
      previewText: (date) => date.toFancyString(persianDigits: true),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickGregorianDate() async {
    final date = await showPersianDatePicker(
      context: context,
      initialDate: _date,
      isJalali: false,
      monthNames: MonthNames.gregorian,
      previewText: (date) => date.toFancyString(isJalali: false),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showPersianTimePicker(
      context: context,
      initialTime: _time,
      persianDigits: true,
      minuteInterval: 5,
    );
    if (time != null) setState(() => _time = time);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('یادآوری تازه')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Field(
              icon: Icons.calendar_month_outlined,
              label: 'تاریخ شمسی',
              value: _date.toFancyString(persianDigits: true),
              onTap: _pickJalaliDate,
            ),
            _Field(
              icon: Icons.public,
              label: 'تاریخ میلادی',
              value: _date.toFancyString(isJalali: false),
              onTap: _pickGregorianDate,
            ),
            _Field(
              icon: Icons.schedule,
              label: 'ساعت',
              value: _time.toFancyString(persianDigits: true),
              onTap: _pickTime,
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 12,
                  children: [
                    Text(
                      'تاریخ تولد: ${_birthday.toPersianDate(persianDigits: true)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    PersianDatePicker(
                      initialDate: _birthday,
                      lastDate: DateTime.now(),
                      persianDigits: true,
                      monthNames: MonthNames.jalali,
                      onChanged: (date) => setState(() => _birthday = date),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
        onTap: onTap,
      ),
    );
  }
}
