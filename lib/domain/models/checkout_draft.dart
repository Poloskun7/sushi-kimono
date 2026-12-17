import 'package:characters/characters.dart';

enum Fulfillment {
  delivery(Payment.cardToCourier),
  pickup(Payment.card);

  const Fulfillment(this.cardPayment);

  final Payment cardPayment;

  List<Payment> get paymentOptions => [cardPayment, Payment.cash];
}

enum Payment { cardToCourier, cash, card }

enum ReadyWhen { asap, scheduled }

enum CheckoutError {
  missingAddress,
  belowDeliveryMinimum,
  invalidTime,
  noteTooLong,
  invalidCutlery,
  invalidPayment,
}

class CheckoutDraft {
  const CheckoutDraft({
    required this.fulfillment,
    required this.payment,
    required this.readyWhen,
    required this.cutlery,
    required this.address,
    required this.note,
    this.readyAt,
  });

  static const noteLimit = 250;
  static const minimumDeliverySubtotalAmd = 7000;
  static const freeDeliverySubtotalAmd = 10000;
  static const deliveryChargeAmd = 700;
  static const openingHour = 12;
  static const _yerevanOffset = Duration(hours: 4);

  final Fulfillment fulfillment;
  final Payment payment;
  final ReadyWhen readyWhen;
  final int cutlery;
  final String address;
  final String note;

  /// Scheduled instant in UTC.
  final DateTime? readyAt;

  bool get isDelivery => fulfillment == Fulfillment.delivery;
  int deliveryFeeAmd(int subtotalAmd) =>
      isDelivery && subtotalAmd < freeDeliverySubtotalAmd
      ? deliveryChargeAmd
      : 0;

  static DateTime yerevanWallTime(DateTime instant) =>
      instant.toUtc().add(_yerevanOffset);

  static DateTime readyAtInUtc(DateTime day, int hours, int minutes) =>
      DateTime.utc(
        day.year,
        day.month,
        day.day,
        hours,
        minutes,
      ).subtract(_yerevanOffset);

  Set<CheckoutError> validate(DateTime now, {int? subtotalAmd}) {
    return {
      if (isDelivery &&
          subtotalAmd != null &&
          subtotalAmd < minimumDeliverySubtotalAmd)
        CheckoutError.belowDeliveryMinimum,
      if (isDelivery && address.trim().isEmpty) CheckoutError.missingAddress,
      if (readyWhen == ReadyWhen.scheduled && !isValidReadyTime(readyAt, now))
        CheckoutError.invalidTime,
      if (note.characters.length > noteLimit) CheckoutError.noteTooLong,
      if (cutlery < 0) CheckoutError.invalidCutlery,
      if (!fulfillment.paymentOptions.contains(payment))
        CheckoutError.invalidPayment,
    };
  }

  static bool isValidReadyTime(DateTime? instant, DateTime now) {
    if (instant == null || !instant.isAfter(now)) return false;
    final time = yerevanWallTime(instant);
    final minuteOfDay = time.hour * 60 + time.minute;
    return minuteOfDay >= openingHour * 60;
  }
}
