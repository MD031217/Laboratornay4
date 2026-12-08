import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'event.dart';

class Storage {
  static const String key = 'calendar_events';
  static Future<void> saveEvents(List<Event> events) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = events.map((e) => {
      'id': e.id,
      'title': e.title,
      'date': e.date.toIso8601String(),
      'startTimeHour': e.startTime?.hour,
      'startTimeMinute': e.startTime?.minute,
      'endTimeHour': e.endTime?.hour,
      'endTimeMinute': e.endTime?.minute,
    }).toList();
    
    String jsonString = jsonEncode(jsonList);
    await prefs.setString(key, jsonString);
  }

  static Future<List<Event>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(key);
    if (jsonString == null) return [];
    List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((j) => Event(
      id: j['id'],
      title: j['title'],
      date: DateTime.parse(j['date']),
      startTime: j['startTimeHour'] != null 
          ? TimeOfDay(hour: j['startTimeHour'], minute: j['startTimeMinute']) 
          : null,
      endTime: j['endTimeHour'] != null 
          ? TimeOfDay(hour: j['endTimeHour'], minute: j['endTimeMinute']) 
          : null,
    )).toList();
  }
}