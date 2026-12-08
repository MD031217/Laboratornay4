import 'package:flutter/material.dart';
import 'event.dart';
import 'add_event_page.dart';
import 'storage.dart';

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  List<Event> events = [];
  DateTime focusedDay = DateTime.now();
  DateTime selectedDay = DateTime.now();
  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() async {
    List<Event> loaded = await Storage.loadEvents();
    setState(() {
      events = loaded;
    });
  }

  void addEvent(String title, DateTime date, TimeOfDay? startTime, TimeOfDay? endTime) {
    setState(() {
      events.add(Event(
        id: events.isNotEmpty ? events.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1 : 1,
        title: title,
        date: date,
        startTime: startTime,
        endTime: endTime,
      ));
    });
    Storage.saveEvents(events);
  }

  void deleteEvent(int id) {
    setState(() {
      events.removeWhere((event) => event.id == id);
    });
    Storage.saveEvents(events);
  }

  void updateEvent(int id, String title, DateTime date, TimeOfDay? startTime, TimeOfDay? endTime) {
    setState(() {
      Event event = events.firstWhere((e) => e.id == id);
      event.title = title;
      event.date = date;
      event.startTime = startTime;
      event.endTime = endTime;
    });
    Storage.saveEvents(events);
  }

  List<Event> getEventsForDay(DateTime day) {
    return events.where((event) {
      return event.date.year == day.year &&
             event.date.month == day.month &&
             event.date.day == day.day;
    }).toList();
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return '';
    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String getMonthName(int month) {
    List<String> months = [
      'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
      'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
    ];
    return months[month - 1];
  }

  void goToPreviousMonth() {
    setState(() {
      focusedDay = DateTime(focusedDay.year, focusedDay.month - 1, 1);
    });
  }

  void goToNextMonth() {
    setState(() {
      focusedDay = DateTime(focusedDay.year, focusedDay.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Event> dayEvents = getEventsForDay(selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: Text('Календарь'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.blue.shade50,
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left),
                      onPressed: goToPreviousMonth,
                    ),
                    DropdownButton<int>(
                      value: focusedDay.month,
                      items: List.generate(12, (index) {
                        int monthNumber = index + 1;
                        return DropdownMenuItem(
                          value: monthNumber,
                          child: Text(getMonthName(monthNumber)),
                        );
                      }),
                      onChanged: (newMonth) {
                        if (newMonth != null) {
                          setState(() {
                            focusedDay = DateTime(focusedDay.year, newMonth, 1);
                          });
                        }
                      },
                    ),
                    SizedBox(width: 8),
                    DropdownButton<int>(
                      value: focusedDay.year,
                      items: List.generate(201, (index) {
                        int year = 1900 + index;
                        return DropdownMenuItem(
                          value: year,
                          child: Text('$year'),
                        );
                      }),
                      onChanged: (newYear) {
                        if (newYear != null) {
                          setState(() {
                            focusedDay = DateTime(newYear, focusedDay.month, 1);
                          });
                        }
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right),
                      onPressed: goToNextMonth,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
                      .map((day) => Container(
                            width: 40,
                            child: Text(
                              day,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                SizedBox(height: 5),
                _buildDaysGrid(),
              ],
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Text(
                  'События на ${selectedDay.day}.${selectedDay.month}.${selectedDay.year}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  'Всего: ${dayEvents.length}',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: dayEvents.isEmpty
                ? Center(
                    child: Text(
                      'Нет событий на этот день',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: dayEvents.length,
                    itemBuilder: (context, index) {
                      Event event = dayEvents[index];
                      return ListTile(
                        leading: Icon(Icons.event, color: Colors.blue),
                        title: Text(event.title),
                        subtitle: Text(
                          event.startTime != null
                              ? 'Время: ${formatTime(event.startTime)}${event.endTime != null ? ' - ${formatTime(event.endTime)}' : ''}'
                              : 'Время не указано',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blue),
                              onPressed: () async {
                                final updatedData = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddEventPage(eventToEdit: event),
                                  ),
                                );
                                if (updatedData != null) {
                                  updateEvent(
                                    event.id,
                                    updatedData['title'],
                                    updatedData['date'],
                                    updatedData['startTime'],
                                    updatedData['endTime'],
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteEvent(event.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final newEventData = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEventPage(initialDate: selectedDay),
            ),
          );
          if (newEventData != null) {
            addEvent(
              newEventData['title'],
              newEventData['date'],
              newEventData['startTime'],
              newEventData['endTime'],
            );
          }
        },
      ),
    );
  }
  Widget _buildDaysGrid() {
    int year = focusedDay.year;
    int month = focusedDay.month;
    int daysInMonth = DateTime(year, month + 1, 0).day;
    int firstWeekday = DateTime(year, month, 1).weekday;
    int emptyCells = firstWeekday - 1;
    int totalCells = emptyCells + daysInMonth;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      childAspectRatio: 1,
      children: List.generate(totalCells, (index) {
        if (index < emptyCells) {
          return SizedBox();
        }
        int day = index - emptyCells + 1;
        DateTime thisDay = DateTime(year, month, day);
        bool isSelected = thisDay.year == selectedDay.year &&
            thisDay.month == selectedDay.month &&
            thisDay.day == selectedDay.day;
        DateTime today = DateTime.now();
        bool isToday = thisDay.year == today.year &&
            thisDay.month == today.month &&
            thisDay.day == today.day;
        bool hasEvents = getEventsForDay(thisDay).isNotEmpty;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedDay = thisDay;
            });
          },
          child: Container(
            margin: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue
                  : isToday
                      ? Colors.blue.shade100
                      : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (hasEvents)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }
}