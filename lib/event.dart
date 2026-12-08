import 'package:flutter/material.dart';

class Event {
  int id;
  String title;
  DateTime date;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  Event({
    required this.id,
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
  });
}