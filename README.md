# ORCA – Optimized Recognition and Container Arrangement

**A Decision-Support Framework for Improving Container Space Utilization and Loading Efficiency.** ORCA takes a shipment of boxes, recognizes and checks their dimensions, and recommends a feasible, verified arrangement inside a standard container. It respects physical and unloading requirements: door clearance, payload, allowed orientations, floor-only items, full support, stacking limits and unloading order.

Senior Project 1 · Group 8 · Computer Science, University of Jeddah · Supervisor: Dr. Enas Jambi · Fall 2026

## Team

Wafaa Alharthi · Ghadah AlGhamdi · Raghad Karkadan · Raneem Abuhehimid · Hasnaa Alqarni


---

## The framework

ORCA is organized in four layers, and every plan passes through all four.

| Layer | What it does |
|---|---|
| **1. Input** | Box data enters through three channels: **manual entry**, **file import** (Excel/CSV), or **camera measurement** (planned for the second semester). |
| **2. Validation** | Dimensions are converted to whole millimeters, every box group is checked against the container, and rejected groups are shown with the reason before planning. |
| **3. ORCA engine** | Two planning modes. **Instant plan** uses Block-Building and returns in about 0.1 s. **Optimized plan** uses Beam Search with an adaptive beam width (2 → 256) within a 30 s budget. Every plan is then checked by an **independent validator**: duplicates, bounds, door, payload, orientation, floor-only, overlap, full support and stacking. |
| **4. Output** | Step-by-step 3D loading guide, list of boxes not loaded with a swap option, comparison with a manual-style (Wall-Building) plan, and PDF/CSV reports. Plans are saved locally with their history. |

## Results

| Evaluation | Result |
|---|---|
| 6 algorithms on 206 loading cases (182 benchmark instances, 13 real, 11 designed), 2,060 runs | Beam Search ranked first with **81.7%** mean utilization on the 182 benchmark instances, **+17.6 pp** over the manual-style baseline (Friedman χ² = 615.8, p < 0.001); no invalid plan in any run |
| Sample shipment SH-102 (121 boxes) | Instant 70/121 (67.4%) · Optimized **91/121 (74.9%)** · Manual-style 31 (49.9%) |
| Usability study | SUS **91.1**, 54/54 tasks completed |

## Download the app

The installable build is attached to the latest release: **Releases → ORCA v1.2 → `ORCA_v1.2.apk`**.

## Repository contents

| Folder | Contents |
|---|---|
| `flutter_app/lib` | Mobile application: screens, input layer, plan review, reports, local database |
| `flutter_app/packages/container_loading` | ORCA arrangement engine: 6 algorithms, independent validator, metrics, unit tests, benchmark runner |
| `flutter_app/test` | Integration tests (instant plan, optimized plan, swap) |
| `prototype` | Interactive design prototype (HTML/CSS/JavaScript) |
| `analysis` | Statistical analysis script and result tables |
| `sample_data` | SH-102 sample shipment (xlsx/csv) and the collected dataset workbook |

## Algorithms

| Algorithm | Role in ORCA |
|---|---|
| Block-Building | Instant plan |
| Beam Search | Optimized plan |
| Wall-Building | Manual-style comparison baseline |
| Single-Start EP, Multi-Start EP, BRKGA | Benchmark comparison only |

## Run from source

Requires Flutter 3.47+ and an emulator or device. Inside `flutter_app`:

```bash
flutter pub get
flutter run --release
```

## Tests

```bash
cd flutter_app/packages/container_loading && dart test   # engine unit tests
cd ../.. && flutter test                                  # app and integration tests
```

## Comparison with real manual loading

Five published shipments (THAI-1, THAI-2, THAI-3, SALAM-1, KLONG-1) are stored in `packages/container_loading/data/manual_cases.json`.

```bash
cd flutter_app/packages/container_loading && dart run bin/manual_compare.dart
```

