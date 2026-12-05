# Improving Container Space Utilization and Loading Efficiency Through Intelligent Decision Support

ORCA – Optimized Recognition and Container Arrangement: a decision-support framework for container loading.

**Senior Project 1 — Group 8** | **Fall 2026**  
**Major:** Computer Science  
**Department:** Department of Computer Science and Artificial Intelligence  
**College:** College of Computer Science and Engineering, University of Jeddah  

---

### Project Team & Supervision
* **Team Members:** Wafaa Alharthi, Ghadah AlGhamdi, Raghad Karkadan, Raneem Mohammed, Hasnaa Alqarni
* **Supervisor:** Dr. Enas Jambi

## Contents
| Folder | What it is |
|---|---|
| `flutter_app/lib` | Flutter application (Dart): screens, domain logic, SQLite data layer |
| `flutter_app/packages/container_loading` | Loading engine (Dart package): 6 algorithms, independent validator, metrics, 67 unit tests, benchmark runner |
| `flutter_app/test` | Integration test (`planning_test.dart`) |
| `prototype` | Interactive design prototype (HTML/CSS/JavaScript) |
| `analysis` | Statistical analysis script (Python) and result tables |
| `sample_data` | SH-102 sample (xlsx/csv) and the collected dataset workbook |

## Install the app
An Android build (APK) is attached to the latest release under **Releases** on this repository page. Download it to an Android phone or drag it onto a running emulator to install.

## Run the app from source
Requires Flutter 3.47+ and an Android emulator or device. Run these commands inside `flutter_app`:
```bash
flutter create --platforms=android .   # only if android/ is incomplete; keeps lib/ untouched
flutter pub get
flutter analyze
flutter run
```

## Tests
```bash
cd packages/container_loading && dart test      # 67 engine unit tests
cd ../.. && flutter test test/planning_test.dart  # SH-102: 70/121 instant, 91/121 optimized
```

## Comparison with real manual loading
Five published shipments (THAI-1, THAI-2, THAI-3, SALAM-1, KLONG-1) are stored in `packages/container_loading/data/manual_cases.json`.
```bash
cd packages/container_loading && dart run bin/manual_compare.dart
```

## Algorithms in the app
Instant plan = Block-Building · Optimized plan = Beam Search · Manual-style comparison = Wall-Building (George & Robinson, 1980).
