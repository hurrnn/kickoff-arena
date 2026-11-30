class BookingDate {
  const BookingDate({
    required this.weekday,
    required this.date,
    required this.availableSlots,
  });

  final String weekday;
  final DateTime date;
  final int availableSlots;

  int get day => date.day;
}

enum BookingSlotStatus { available, booked, opponentReserved, locked }

class BookingTimeSlot {
  const BookingTimeSlot({
    required this.startTime,
    required this.endTime,
    required this.price,
    this.status = BookingSlotStatus.available,
    this.isPeak = false,
  });

  final String startTime;
  final String endTime;
  final int price;
  final BookingSlotStatus status;
  final bool isPeak;
}

class SparringOpponent {
  const SparringOpponent({
    required this.name,
    required this.rating,
    required this.playStyle,
    required this.initials,
  });

  final String name;
  final double rating;
  final String playStyle;
  final String initials;
}

abstract final class BookingSampleData {
  static const _weekdayNames = [
    'MIN',
    'SEN',
    'SEL',
    'RAB',
    'KAM',
    'JUM',
    'SAB',
  ];
  static const _availableCounts = [4, 8, 1, 3, 11];

  static List<BookingDate> datesFrom(DateTime startDate) {
    return List<BookingDate>.generate(5, (index) {
      final date = DateTime(
        startDate.year,
        startDate.month,
        startDate.day + index,
      );
      return BookingDate(
        weekday: index == 0 ? 'HARI INI' : _weekdayNames[date.weekday % 7],
        date: date,
        availableSlots: _availableCounts[index],
      );
    });
  }

  static const timeSlots = [
    BookingTimeSlot(startTime: '08:00', endTime: '09:00', price: 120000),
    BookingTimeSlot(
      startTime: '09:00',
      endTime: '10:00',
      price: 120000,
      status: BookingSlotStatus.booked,
    ),
    BookingTimeSlot(startTime: '10:00', endTime: '11:00', price: 120000),
    BookingTimeSlot(startTime: '11:00', endTime: '12:00', price: 120000),
    BookingTimeSlot(startTime: '12:00', endTime: '13:00', price: 120000),
    BookingTimeSlot(
      startTime: '14:00',
      endTime: '15:00',
      price: 120000,
      status: BookingSlotStatus.opponentReserved,
    ),
    BookingTimeSlot(startTime: '16:00', endTime: '17:00', price: 100000),
    BookingTimeSlot(
      startTime: '18:00',
      endTime: '19:00',
      price: 100000,
      isPeak: true,
    ),
    BookingTimeSlot(startTime: '19:00', endTime: '20:00', price: 100000),
    BookingTimeSlot(startTime: '20:00', endTime: '21:00', price: 100000),
    BookingTimeSlot(
      startTime: '21:00',
      endTime: '22:00',
      price: 140000,
      status: BookingSlotStatus.locked,
    ),
    BookingTimeSlot(
      startTime: '22:00',
      endTime: '23:00',
      price: 140000,
      status: BookingSlotStatus.locked,
    ),
    BookingTimeSlot(
      startTime: '23:00',
      endTime: '00:00',
      price: 130000,
      status: BookingSlotStatus.locked,
    ),
  ];

  static const opponents = [
    SparringOpponent(
      name: 'Spartan Futsal Club',
      rating: 90.2,
      playStyle: 'Casual Fun',
      initials: 'SF',
    ),
    SparringOpponent(
      name: 'Rajawali Putih',
      rating: 88.7,
      playStyle: 'Competitive',
      initials: 'RP',
    ),
    SparringOpponent(
      name: 'Bintang Selatan',
      rating: 86.4,
      playStyle: 'Friendly Match',
      initials: 'BS',
    ),
  ];
}
