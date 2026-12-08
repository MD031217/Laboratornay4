import 'package:flutter/material.dart';
import 'event.dart';

class AddEventPage extends StatefulWidget {
  final Event? eventToEdit;
  final DateTime? initialDate;
  
  AddEventPage({this.eventToEdit, this.initialDate});
  
  @override
  _AddEventPageState createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();
  
  String title = '';
  DateTime date = DateTime.now();
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  @override
  void initState() {
    super.initState();
    if (widget.eventToEdit != null) {
      title = widget.eventToEdit!.title;
      date = widget.eventToEdit!.date;
      startTime = widget.eventToEdit!.startTime;
      endTime = widget.eventToEdit!.endTime;
    } else if (widget.initialDate != null) {
      date = widget.initialDate!;
    }
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return 'Не указано';
    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.eventToEdit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать событие' : 'Новое событие'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: title,
                decoration: InputDecoration(labelText: 'Название события'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Название не может быть пустым!';
                  }
                  return null;
                },
                onSaved: (value) { title = value!; },
              ),    
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() { date = picked; });
                  }
                },
                icon: Icon(Icons.calendar_today),
                label: Text('Дата: ${date.day}.${date.month}.${date.year}'),
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: startTime ?? TimeOfDay.now(),
                  );
                  if (picked != null) {
                    setState(() { startTime = picked; });
                  }
                },
                icon: Icon(Icons.access_time),
                label: Text('Начало: ${formatTime(startTime)}'),
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: endTime ?? TimeOfDay.now(),
                  );
                  if (picked != null) {
                    setState(() { endTime = picked; });
                  }
                },
                icon: Icon(Icons.access_time_filled),
                label: Text('Окончание: ${formatTime(endTime)}'),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (startTime != null && endTime != null) {
                      int startMinutes = startTime!.hour * 60 + startTime!.minute;
                      int endMinutes = endTime!.hour * 60 + endTime!.minute;
                      if (endMinutes <= startMinutes) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Время окончания не может быть раньше или равно времени начала!'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 3),
                          ),
                        );
                        return;
                      }
                    }
                    _formKey.currentState!.save();
                    Navigator.pop(context, {
                      'title': title,
                      'date': date,
                      'startTime': startTime,
                      'endTime': endTime,
                    });
                  }
                },
                child: Text(isEditing ? 'Сохранить изменения' : 'Создать событие'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}