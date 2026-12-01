import 'package:container_packing_test/domain/containers.dart';
import 'package:container_packing_test/domain/planning.dart';
import 'package:container_packing_test/domain/sample.dart';
import 'package:container_packing_test/domain/shipment.dart';
import 'package:flutter_test/flutter_test.dart';

// SH-102 in a 20GP must give the same results as the recorded engine runs.
void main() {
  final ship = Shipment(
    id: 1,
    userId: 1,
    code: 'SH-102',
    name: '',
    container: containerPresets.first,
    status: 'reviewed',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  test('instant plan (Block-Building)', () async {
    final o = await runPlan(ship, sh102Groups, 'instant');
    expect(o.total, 121);
    expect(o.placed.length, 70);
    expect(o.utilization, closeTo(67.429, 0.01));
    expect(o.valid, isTrue);
    expect(o.placed.first.id, 'SH102-B02-24');
    expect(o.unplaced['SH102-B05-01'], 'reason_noOrientation');
  });

  test('optimized plan (Beam Search)', () async {
    final o = await runPlan(ship, sh102Groups, 'optimized');
    expect(o.placed.length, 91);
    expect(o.utilization, closeTo(74.876, 0.01));
    expect(o.valid, isTrue);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('swap an unplaced box into the instant plan', () async {
    final base = await runPlan(ship, sh102Groups, 'instant');
    // An unplaced box whose group also has boxes in the plan
    final swapIn = base.unplaced.entries
        .firstWhere((e) =>
            e.value == 'reason_engineNotLoaded' && base.placed.any((b) => b.group == e.key.split('-')[1]))
        .key;
    final out = base.placed.firstWhere((b) => b.group == swapIn.split('-')[1]).id;
    final r = await runSwap(ship, sh102Groups, base, swapIn, {out});
    final ids = {for (final b in r.outcome.placed) b.id};
    expect(r.outcome.valid, isTrue);
    expect(ids.contains(out), isFalse);
    expect(r.outcome.unplaced[out], 'reason_swappedOut');
    expect(r.outcome.total, 121);
    if (r.ok) expect(ids.contains(swapIn), isTrue);
  });
}
