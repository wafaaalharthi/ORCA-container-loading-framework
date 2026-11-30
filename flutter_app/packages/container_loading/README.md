# Container Loading Engine

Dart package with the loading algorithms, the constraint validator and the plan metrics. It has no Flutter dependency, so the same code runs inside the Android app and in the benchmark runner.

## Run

From a terminal inside this folder:

```bash
dart pub get                          # once (needs internet)
dart test                             # unit tests
dart run bin/benchmark.dart --quick   # quick algorithm comparison
```

- `dart test` takes about 2–4 minutes.
- The quick comparison runs 206 cases with all six algorithms, 2 s per run. Deterministic algorithms run once per case and the two randomised ones (Multi-Start, BRKGA) run with 3 seeds, so one quick run is 206 × 10 = 2,060 runs. The first printed line gives an upper estimate of the total time.
- Results are written to `results/`:
  - `runs.csv` – one line per run
  - `summary_by_group.csv` – averages per case group and algorithm
  - `plans/` – loading plans for the real cases and the scenarios (JSON)

### More options

```bash
dart run bin/benchmark.dart --full                      # all 1,564 cases, 5 s, 5 seeds (several hours)
dart run bin/benchmark.dart --quick --groups SCN,REAL   # scenarios and real cases only
dart run bin/benchmark.dart --quick --workers 2         # fewer parallel runs
dart run bin/benchmark.dart --quick --algorithms beam_search,multi_start
```

## Demo shipment SH-102

```bash
dart run bin/sh102.dart
```

Runs Block-Building, Beam Search and Wall-Building on SH-102 (121 boxes, 20GP container) with a 5 s budget and prints utilization, loaded boxes, time, priority inversions and the validator result. Plans are saved in `results/sh102/`.

## Algorithms

| Name in code | Algorithm | Deterministic |
|---|---|---|
| `single_start` | Single-Start Extreme Points | Yes |
| `multi_start` | Multi-Start Extreme Points | No |
| `brkga` | Biased Random-Key Genetic Algorithm | No |
| `block_building` | Block-Building | Yes |
| `beam_search` | Beam Search over blocks | Yes |
| `wall_building` | Wall-Building, manual-style simulation (George & Robinson, 1980) | Yes |

All algorithms get the same time budget. The iterative ones (Multi-Start, BRKGA, Beam Search) run until the budget is used; the others build one plan and finish early.

## Constraints

| Level | Constraint | Note |
|---|---|---|
| Container | Inside the container, no overlap | |
| Container | Maximum payload | |
| Container | Door opening | The box enters straight, so its cross-section must fit the door |
| Box | Allowed orientations | |
| Box | Floor only | |
| Box | Stacking allowed, same type / other type on top | |
| Box | Fragile | Nothing on top of a fragile box (off for MAX-D, whose source separates fragility from stacking) |
| Plan | Full support | 100% of the base rests on the floor or on box tops |
| Plan | Load-bearing (kg/cm²) | WT, MD and scenario SC-11; load is passed down to the boxes below |
| Plan | Unloading priority | Second objective after utilization; priority 1 is unloaded first, so it should be nearest the door |

**Coordinates:** x runs along the container length; x = 0 is the back wall and the door is at x = length. The order of placements is the loading order (back wall to door).

Every plan is re-checked by an independent validator (`validatePlan`) after the algorithm finishes. A plan that breaks any constraint is marked INVALID and left out of the ranking.

## Use in Flutter

In the app's `pubspec.yaml`:

```yaml
dependencies:
  container_loading:
    path: packages/container_loading
```

```dart
import 'package:container_loading/container_loading.dart';

final result = planLoad(myCase, algorithm: 'beam_search', budget: const Duration(seconds: 5));
print(result.metrics['utilization_pct']);
```

Planning is heavy, so the app runs it with `Isolate.run(() => planLoad(...))` to keep the interface responsive.

## Data

`tool/prepare_data.py` converts `Sea_Container_Loading_Data.xlsx` into the JSON files in `data/`:

- `cases_quick.json`: the first 10 cases of each BR1–7 and WT1–7 group, 3 two-destination and 3 five-destination cases from each MD group, every real case with full box details, and 11 constraint scenarios.
- `cases_full.json`: all 1,564 cases.
- Real cases without inside container dimensions use the Hapag-Lloyd equipment profiles (20 ft, 40 ft, 40HC); this is noted in each case's `notes`.
