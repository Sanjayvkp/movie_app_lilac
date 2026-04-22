class Booking {
  final String movieTitle;
  final String moviePoster;
  final String date;
  final String time;
  final String row;
  final List<String> seats;

  Booking({
    required this.movieTitle,
    required this.moviePoster,
    required this.date,
    required this.time,
    required this.row,
    required this.seats,
  });
}
