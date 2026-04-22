import 'package:flutter/material.dart';
import '../models/booking.dart';

class BookingProvider with ChangeNotifier {
  String _selectedDate = '';
  String get selectedDate => _selectedDate;

  String _selectedTime = '';
  String get selectedTime => _selectedTime;

  Booking? _currentBooking;
  Booking? get currentBooking => _currentBooking;

  void selectDate(String date) {
    _selectedDate = date;
    notifyListeners();
  }

  void selectTime(String time) {
    _selectedTime = time;
    notifyListeners();
  }

  void createBooking({
    required String movieTitle,
    required String moviePoster,
  }) {
    _currentBooking = Booking(
      movieTitle: movieTitle,
      moviePoster: moviePoster,
      date: _selectedDate.isEmpty ? '15 Mon' : _selectedDate,
      time: _selectedTime.isEmpty ? '09:40 AM' : _selectedTime,
      row: '2',
      seats: ['9', '10'],
    );
    notifyListeners();
  }
}
