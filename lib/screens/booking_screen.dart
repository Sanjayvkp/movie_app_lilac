import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../providers/booking_provider.dart';
import '../utils/constants.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          final booking = provider.currentBooking;
          if (booking == null) {
            return const Center(child: Text('No booking details', style: TextStyle(color: Colors.black)));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 40, weight: 800),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Booking Successful', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
                const SizedBox(height: 4),
                Text('For ${booking.movieTitle}', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                const SizedBox(height: 40),
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.85,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15)),
                          ]
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                              child: Stack(
                                children: [
                                  booking.moviePoster == 'N/A' || booking.moviePoster.isEmpty
                                      ? Container(height: 320, color: AppColors.primaryPurple)
                                      : Image.network(booking.moviePoster, height: 320, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(height: 320, color: AppColors.primaryPurple)),
                                  Container(
                                    height: 320,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [const Color(0xFF4A0E6B).withOpacity(0.8), Colors.transparent, const Color(0xFFD3108B).withOpacity(0.8)],
                                        stops: const [0.0, 0.4, 1.0],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 24,
                                    left: 16,
                                    right: 16,
                                    child: Column(
                                      children: [
                                        Text(booking.movieTitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              color: const Color(0xFFFBF4FA),
                              height: 1,
                              width: double.infinity,
                            ),
                            Container(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Color(0xFFFBF4FA), Colors.white],
                                  stops: [0.0, 0.6],
                                ),
                              ),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  const Text('Date: ', style: TextStyle(color: Color(0xFF6B268B), fontSize: 13, fontWeight: FontWeight.bold)),
                                                  Text(booking.date, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  const Text('Time: ', style: TextStyle(color: Color(0xFF6B268B), fontSize: 13, fontWeight: FontWeight.bold)),
                                                  Text(booking.time.toLowerCase(), style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  const Text('Row: ', style: TextStyle(color: Color(0xFF6B268B), fontSize: 13, fontWeight: FontWeight.bold)),
                                                  Text(booking.row, style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  const Text('Seats: ', style: TextStyle(color: Color(0xFF6B268B), fontSize: 13, fontWeight: FontWeight.bold)),
                                                  Text(booking.seats.join(' , '), style: const TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 32),
                                        BarcodeWidget(
                                          barcode: Barcode.code128(),
                                          data: 'TICKET-${booking.movieTitle.toUpperCase()}-${booking.date}',
                                          width: double.infinity,
                                          height: 70,
                                          drawText: false,
                                          color: Colors.black87,
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      Positioned(
                        top: 320 - 1, // At the boundary between image and bottom details
                        left: 16,
                        right: 16,
                        child: CustomPaint(
                          painter: DashedLinePainter(),
                          size: const Size(double.infinity, 1),
                        ),
                      ),
                      Positioned(
                        left: -20,
                        top: 320 - 20, 
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        )
                      ),
                      Positioned(
                        right: -20,
                        top: 320 - 20, 
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        )
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 8, dashSpace = 6, startX = 0;
    final paint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1.5;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
