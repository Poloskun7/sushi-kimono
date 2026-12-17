import 'package:flutter_test/flutter_test.dart';
import 'package:sushi_kimono/domain/models/checkout_draft.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12, 6);
  const day = '2026-12-12';

  CheckoutDraft draft({
    Fulfillment fulfillment = Fulfillment.delivery,
    String address = 'Хоренаци, 164',
    ReadyWhen readyWhen = ReadyWhen.asap,
    DateTime? readyAt,
    String note = '',
    int cutlery = 1,
    Payment? payment,
  }) {
    return CheckoutDraft(
      fulfillment: fulfillment,
      payment: payment ?? fulfillment.cardPayment,
      readyWhen: readyWhen,
      cutlery: cutlery,
      address: address,
      note: note,
      readyAt: readyAt,
    );
  }

  test('delivery requires an address and carries a minimum fee', () {
    final delivery = draft(address: '  ');
    expect(delivery.validate(now), {CheckoutError.missingAddress});
    expect(delivery.deliveryFeeAmd(7000), 700);
    expect(delivery.deliveryFeeAmd(10000), 0);
    expect(draft().validate(now, subtotalAmd: 6999), {
      CheckoutError.belowDeliveryMinimum,
    });
    expect(draft().validate(now), isEmpty);
  });

  test('pickup permits empty address and zero cutlery', () {
    final pickup = draft(
      fulfillment: Fulfillment.pickup,
      address: '',
      cutlery: 0,
    );
    expect(pickup.validate(now), isEmpty);
    expect(pickup.deliveryFeeAmd(0), 0);
  });

  test('accepts only the payment methods for the fulfillment', () {
    for (final fulfillment in Fulfillment.values) {
      for (final payment in Payment.values) {
        final errors = draft(
          fulfillment: fulfillment,
          payment: payment,
        ).validate(now);
        final allowed =
            payment == Payment.cash ||
            (fulfillment == Fulfillment.pickup
                ? payment == Payment.card
                : payment == Payment.cardToCourier);
        expect(errors, allowed ? isEmpty : {CheckoutError.invalidPayment});
      }
    }
  });

  test('checks the limits of the Yerevan service window', () {
    final date = DateTime.parse(day);
    DateTime slot(int hour, int minute) =>
        CheckoutDraft.readyAtInUtc(date, hour, minute);
    Set<CheckoutError> errorsAt(int hour, int minute) => draft(
      readyWhen: ReadyWhen.scheduled,
      readyAt: slot(hour, minute),
    ).validate(now);

    expect(slot(12, 0), DateTime.utc(2026, 12, 12, 8));
    expect(errorsAt(11, 59), {CheckoutError.invalidTime});
    expect(errorsAt(12, 0), isEmpty);
    expect(errorsAt(23, 0), isEmpty);
    expect(errorsAt(23, 59), isEmpty);
    expect(errorsAt(24, 0), {CheckoutError.invalidTime});
    expect(
      draft(
        readyWhen: ReadyWhen.scheduled,
        readyAt: slot(12, 0),
      ).validate(DateTime.utc(2026, 12, 12, 8)),
      {CheckoutError.invalidTime},
    );
  });

  test('counts comment length by visible characters', () {
    final emoji = List.filled(CheckoutDraft.noteLimit, '🍣').join();
    expect(draft(note: emoji).validate(now), isEmpty);
    expect(draft(note: '$emoji🍣').validate(now), {CheckoutError.noteTooLong});
  });
}
