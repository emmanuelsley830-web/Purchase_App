# AutoKabely Purchase - Complete Flutter Project

## 📁 Folder Structure

```
autokabely_purchase/
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart
│   │   │   └── app_theme.dart
│   │   ├── utils/
│   │   │   ├── formatters.dart
│   │   │   └── date_utils.dart
│   │   └── widgets/
│   │       ├── app_card.dart
│   │       └── confirmation_dialog.dart
│   ├── data/
│   │   ├── database/
│   │   │   ├── app_database.dart         ← Drift DB
│   │   │   ├── app_database.g.dart       ← Generated
│   │   │   ├── tables/
│   │   │   │   ├── purchases_table.dart
│   │   │   │   ├── purchase_items_table.dart
│   │   │   │   └── logs_table.dart
│   │   │   └── daos/
│   │   │       ├── purchases_dao.dart
│   │   │       ├── purchase_items_dao.dart
│   │   │       └── logs_dao.dart
│   │   └── models/
│   │       ├── purchase_model.dart
│   │       ├── purchase_item_model.dart
│   │       └── log_model.dart
│   ├── features/
│   │   ├── auth/
│   │   │   ├── presentation/
│   │   │   │   └── auth_screen.dart
│   │   │   └── providers/
│   │   │       └── auth_provider.dart
│   │   ├── dashboard/
│   │   │   └── presentation/
│   │   │       └── dashboard_screen.dart
│   │   ├── create_purchase/
│   │   │   ├── presentation/
│   │   │   │   └── create_purchase_screen.dart
│   │   │   └── providers/
│   │   │       └── create_purchase_provider.dart
│   │   ├── view_purchases/
│   │   │   ├── presentation/
│   │   │   │   └── view_purchases_screen.dart
│   │   │   └── providers/
│   │   │       └── view_purchases_provider.dart
│   │   └── log_track/
│   │       ├── presentation/
│   │       │   └── log_track_screen.dart
│   │       └── providers/
│   │           └── log_track_provider.dart
│   └── providers/
│       └── database_provider.dart
```

---

## 📄 pubspec.yaml

```yaml
name: autokabely_purchase
description: Premium travel purchase tracker with biometric security.
version: 1.0.0+1

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  
  # Database
  drift: ^2.14.0
  sqlite3_flutter_libs: ^0.5.0
  path_provider: ^2.1.0
  path: ^1.8.3
  
  # Auth
  local_auth: ^2.1.8
  
  # State Management
  flutter_riverpod: ^2.4.0
  riverpod_annotation: ^2.3.0
  
  # UI
  intl: ^0.18.1
  animate_do: ^3.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  drift_dev: ^2.14.0
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.0

flutter:
  uses-material-design: true
  fonts:
    - family: Outfit
      fonts:
        - asset: assets/fonts/Outfit-Regular.ttf
        - asset: assets/fonts/Outfit-Medium.ttf
          weight: 500
        - asset: assets/fonts/Outfit-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Outfit-Bold.ttf
          weight: 700
```

---

## 📄 lib/main.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AutoKabelyApp()));
}
```

---

## 📄 lib/app.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_theme.dart';
import 'features/auth/presentation/auth_screen.dart';

class AutoKabelyApp extends ConsumerWidget {
  const AutoKabelyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'AutoKabely Purchase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthScreen(),
    );
  }
}
```

---

## 📄 lib/core/constants/app_colors.dart

```dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const primary = Color(0xFF1A1A2E);
  static const primaryLight = Color(0xFF16213E);
  static const accent = Color(0xFF0F3460);
  static const gold = Color(0xFFE94560);
  static const goldLight = Color(0xFFFF6B6B);

  // Neutrals
  static const surface = Color(0xFFF8F9FA);
  static const surfaceDark = Color(0xFF1E1E2E);
  static const cardLight = Color(0xFFFFFFFF);
  static const cardDark = Color(0xFF2A2A3E);

  // Status
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // Text
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF6B7280);
  static const textOnDark = Color(0xFFF9FAFB);
}
```

---

## 📄 lib/core/constants/app_theme.dart

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.light,
    ),
    fontFamily: 'Outfit',
    scaffoldBackgroundColor: AppColors.surface,
    cardTheme: CardTheme(
      color: AppColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Outfit',
    scaffoldBackgroundColor: AppColors.surfaceDark,
    cardTheme: CardTheme(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
```

---

## 📄 lib/core/utils/formatters.dart

```dart
import 'package:intl/intl.dart';

class AppFormatters {
  static final _currencyFormatter = NumberFormat('#,##0.00', 'en_US');
  static final _dateFormatter = DateFormat('EEEE dd/MM/yyyy');
  static final _dayName = DateFormat('EEEE');

  static String formatCurrency(double amount) =>
      _currencyFormatter.format(amount);

  static String formatDate(DateTime date) =>
      _dateFormatter.format(date).toUpperCase();

  static String formatDayName(DateTime date) =>
      _dayName.format(date).toUpperCase();

  static double parseAmount(String value) =>
      double.tryParse(value.replaceAll(',', '')) ?? 0.0;
}
```

---

## 📄 lib/data/database/tables/purchases_table.dart

```dart
import 'package:drift/drift.dart';

class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  RealColumn get overallTotal => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
```

---

## 📄 lib/data/database/tables/purchase_items_table.dart

```dart
import 'package:drift/drift.dart';
import 'purchases_table.dart';

class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseId => integer().references(Purchases, #id)();
  TextColumn get articleName => text()();
  RealColumn get quantity => real()();
  RealColumn get purchasePrice => real()();
  RealColumn get totalPrice => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
```

---

## 📄 lib/data/database/tables/logs_table.dart

```dart
import 'package:drift/drift.dart';

class Logs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get action => text()();
  TextColumn get entityType => text().nullable()();
  IntColumn get entityId => integer().nullable()();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
}
```

---

## 📄 lib/data/database/app_database.dart

```dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/purchases_table.dart';
import 'tables/purchase_items_table.dart';
import 'tables/logs_table.dart';
import 'daos/purchases_dao.dart';
import 'daos/purchase_items_dao.dart';
import 'daos/logs_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Purchases, PurchaseItems, Logs],
  daos: [PurchasesDao, PurchaseItemsDao, LogsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'autokabely.db'));
    return NativeDatabase.createInBackground(file);
  });
}
```

---

## 📄 lib/data/database/daos/purchases_dao.dart

```dart
import 'package:drift/drift.dart';
import '../app_database.dart';

part 'purchases_dao.g.dart';

@DriftAccessor(tables: [Purchases, PurchaseItems])
class PurchasesDao extends DatabaseAccessor<AppDatabase>
    with _$PurchasesDaoMixin {
  PurchasesDao(super.db);

  Future<List<Purchase>> getAllPurchases() => select(purchases).get();

  Stream<List<Purchase>> watchAllPurchases() => select(purchases).watch();

  Future<List<Purchase>> getPurchasesByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return (select(purchases)
          ..where((p) => p.date.isBetweenValues(start, end)))
        .get();
  }

  Future<int> insertPurchase(PurchasesCompanion purchase) =>
      into(purchases).insert(purchase);

  Future<bool> updatePurchase(Purchase purchase) =>
      update(purchases).replace(purchase);

  Future<int> deletePurchase(int id) =>
      (delete(purchases)..where((p) => p.id.equals(id))).go();
}
```

---

## 📄 lib/data/database/daos/purchase_items_dao.dart

```dart
import 'package:drift/drift.dart';
import '../app_database.dart';

part 'purchase_items_dao.g.dart';

@DriftAccessor(tables: [PurchaseItems])
class PurchaseItemsDao extends DatabaseAccessor<AppDatabase>
    with _$PurchaseItemsDaoMixin {
  PurchaseItemsDao(super.db);

  Future<List<PurchaseItem>> getItemsForPurchase(int purchaseId) =>
      (select(purchaseItems)
            ..where((i) => i.purchaseId.equals(purchaseId)))
          .get();

  Stream<List<PurchaseItem>> watchItemsForPurchase(int purchaseId) =>
      (select(purchaseItems)
            ..where((i) => i.purchaseId.equals(purchaseId)))
          .watch();

  Future<int> insertItem(PurchaseItemsCompanion item) =>
      into(purchaseItems).insert(item);

  Future<bool> updateItem(PurchaseItem item) =>
      update(purchaseItems).replace(item);

  Future<int> deleteItem(int id) =>
      (delete(purchaseItems)..where((i) => i.id.equals(id))).go();

  Future<int> deleteItemsForPurchase(int purchaseId) =>
      (delete(purchaseItems)
            ..where((i) => i.purchaseId.equals(purchaseId)))
          .go();
}
```

---

## 📄 lib/data/database/daos/logs_dao.dart

```dart
import 'package:drift/drift.dart';
import '../app_database.dart';

part 'logs_dao.g.dart';

@DriftAccessor(tables: [Logs])
class LogsDao extends DatabaseAccessor<AppDatabase> with _$LogsDaoMixin {
  LogsDao(super.db);

  Stream<List<Log>> watchAllLogs() =>
      (select(logs)..orderBy([(l) => OrderingTerm.desc(l.timestamp)])).watch();

  Future<int> insertLog({
    required String action,
    String? entityType,
    int? entityId,
  }) =>
      into(logs).insert(LogsCompanion(
        action: Value(action),
        entityType: Value(entityType),
        entityId: Value(entityId),
      ));

  Future<int> clearAllLogs() => delete(logs).go();
}
```

---

## 📄 lib/providers/database_provider.dart

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
```

---

## 📄 lib/features/auth/providers/auth_provider.dart

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final localAuthProvider = Provider<LocalAuthentication>(
  (_) => LocalAuthentication(),
);

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(localAuthProvider),
    ref.watch(databaseProvider),
  );
});

class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;
  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });
  AuthState copyWith({bool? isAuthenticated, bool? isLoading, String? error}) =>
      AuthState(
        isAuthenticated: isAuthenticated ?? this.isAuthenticated,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LocalAuthentication _auth;
  final AppDatabase _db;

  AuthNotifier(this._auth, this._db) : super(const AuthState());

  Future<void> authenticate() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final canAuth = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();

      if (!canAuth && !isDeviceSupported) {
        await _log('Auth failed: device not supported');
        state = state.copyWith(
          isLoading: false,
          error: 'Biometric authentication not available on this device.',
        );
        return;
      }

      final authenticated = await _auth.authenticate(
        localizedReason: 'Authenticate to access AutoKabely Purchase',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (authenticated) {
        await _log('Auth success');
        state = state.copyWith(isAuthenticated: true, isLoading: false);
      } else {
        await _log('Auth failed: user cancelled');
        state = state.copyWith(
          isLoading: false,
          error: 'Authentication failed. Please try again.',
        );
      }
    } catch (e) {
      await _log('Auth error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Authentication error: ${e.toString()}',
      );
    }
  }

  Future<void> _log(String action) async {
    await _db.logsDao.insertLog(action: action, entityType: 'auth');
  }
}
```

---

## 📄 lib/features/auth/presentation/auth_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../../core/constants/app_colors.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (_, next) {
      if (next.isAuthenticated) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo / Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 52,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'AutoKabely',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const Text(
                        'PURCHASE',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 56),
                      const Text(
                        'Secure Access',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (authState.error != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.error.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: AppColors.error, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  authState.error!,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Auth button
                      GestureDetector(
                        onTap: authState.isLoading
                            ? null
                            : () =>
                                ref.read(authProvider.notifier).authenticate(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: authState.isLoading
                                ? Colors.white.withOpacity(0.05)
                                : Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: authState.isLoading
                              ? const Center(
                                  child: SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.fingerprint,
                                  size: 42,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tap to authenticate',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 📄 lib/features/dashboard/presentation/dashboard_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../create_purchase/presentation/create_purchase_screen.dart';
import '../../view_purchases/presentation/view_purchases_screen.dart';
import '../../log_track/presentation/log_track_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'AutoKabely',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Text(
                'PURCHASE TRACKER',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 48),
              Expanded(
                child: Column(
                  children: [
                    _DashCard(
                      icon: Icons.add_shopping_cart_rounded,
                      label: 'Create Purchase',
                      subtitle: 'Record new items',
                      gradient: const [Color(0xFF0F3460), Color(0xFF16213E)],
                      delay: 0,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const CreatePurchaseScreen())),
                    ),
                    const SizedBox(height: 16),
                    _DashCard(
                      icon: Icons.receipt_long_rounded,
                      label: 'View Purchases',
                      subtitle: 'Browse & manage records',
                      gradient: const [Color(0xFF1A1A2E), Color(0xFF2D2D44)],
                      delay: 100,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const ViewPurchasesScreen())),
                    ),
                    const SizedBox(height: 16),
                    _DashCard(
                      icon: Icons.history_rounded,
                      label: 'Log Track',
                      subtitle: 'Activity history',
                      gradient: const [Color(0xFF16213E), Color(0xFF0F3460)],
                      delay: 200,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LogTrackScreen())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final List<Color> gradient;
  final int delay;
  final VoidCallback onTap;

  const _DashCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.delay,
    required this.onTap,
  });

  @override
  State<_DashCard> createState() => _DashCardState();
}

class _DashCardState extends State<_DashCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Expanded(
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: widget.gradient.first.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(widget.icon,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.subtitle,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.white.withOpacity(0.4), size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 📄 lib/features/create_purchase/providers/create_purchase_provider.dart

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

class PurchaseRow {
  final String id;
  String articleName;
  double quantity;
  double purchasePrice;

  PurchaseRow({
    required this.id,
    this.articleName = '',
    this.quantity = 0,
    this.purchasePrice = 0,
  });

  double get total => quantity * purchasePrice;

  PurchaseRow copyWith({
    String? articleName,
    double? quantity,
    double? purchasePrice,
  }) =>
      PurchaseRow(
        id: id,
        articleName: articleName ?? this.articleName,
        quantity: quantity ?? this.quantity,
        purchasePrice: purchasePrice ?? this.purchasePrice,
      );
}

class CreatePurchaseState {
  final List<PurchaseRow> rows;
  final bool isSaving;
  final String? error;
  final bool saved;

  const CreatePurchaseState({
    this.rows = const [],
    this.isSaving = false,
    this.error,
    this.saved = false,
  });

  double get overallTotal => rows.fold(0, (sum, r) => sum + r.total);

  CreatePurchaseState copyWith({
    List<PurchaseRow>? rows,
    bool? isSaving,
    String? error,
    bool? saved,
  }) =>
      CreatePurchaseState(
        rows: rows ?? this.rows,
        isSaving: isSaving ?? this.isSaving,
        error: error,
        saved: saved ?? this.saved,
      );
}

class CreatePurchaseNotifier extends StateNotifier<CreatePurchaseState> {
  final AppDatabase _db;

  CreatePurchaseNotifier(this._db) : super(const CreatePurchaseState()) {
    addRow(); // Start with one empty row
  }

  void addRow() {
    final row = PurchaseRow(id: DateTime.now().millisecondsSinceEpoch.toString());
    state = state.copyWith(rows: [...state.rows, row]);
  }

  void updateRow(String id, {String? articleName, double? quantity, double? purchasePrice}) {
    state = state.copyWith(
      rows: state.rows.map((r) {
        if (r.id == id) {
          return r.copyWith(
            articleName: articleName,
            quantity: quantity,
            purchasePrice: purchasePrice,
          );
        }
        return r;
      }).toList(),
    );
  }

  void deleteRow(String id) {
    state = state.copyWith(
      rows: state.rows.where((r) => r.id != id).toList(),
    );
  }

  bool _validate() {
    if (state.rows.isEmpty) {
      state = state.copyWith(error: 'Add at least one item.');
      return false;
    }
    for (final r in state.rows) {
      if (r.articleName.trim().isEmpty) {
        state = state.copyWith(error: 'All rows must have an article name.');
        return false;
      }
      if (r.quantity <= 0) {
        state = state.copyWith(error: 'Quantity must be greater than 0.');
        return false;
      }
      if (r.purchasePrice <= 0) {
        state = state.copyWith(error: 'Price must be greater than 0.');
        return false;
      }
    }
    return true;
  }

  Future<void> savePurchase() async {
    if (!_validate()) return;

    state = state.copyWith(isSaving: true, error: null);
    try {
      final now = DateTime.now();
      final purchaseId = await _db.purchasesDao.insertPurchase(
        PurchasesCompanion.insert(
          date: now,
          overallTotal: state.overallTotal,
        ),
      );

      for (final row in state.rows) {
        await _db.purchaseItemsDao.insertItem(
          PurchaseItemsCompanion.insert(
            purchaseId: purchaseId,
            articleName: row.articleName,
            quantity: row.quantity,
            purchasePrice: row.purchasePrice,
            totalPrice: row.total,
          ),
        );
      }

      await _db.logsDao.insertLog(
        action: 'Purchase created with ${state.rows.length} items',
        entityType: 'purchase',
        entityId: purchaseId,
      );

      // Reset state
      state = const CreatePurchaseState(saved: true);
      addRow();
    } catch (e) {
      state = state.copyWith(isSaving: false, error: 'Save failed: $e');
    }
  }

  void clearSaved() {
    state = state.copyWith(saved: false);
  }
}

final createPurchaseProvider =
    StateNotifierProvider.autoDispose<CreatePurchaseNotifier, CreatePurchaseState>(
  (ref) => CreatePurchaseNotifier(ref.watch(databaseProvider)),
);
```

---

## 📄 lib/features/create_purchase/presentation/create_purchase_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../providers/create_purchase_provider.dart';

class CreatePurchaseScreen extends ConsumerStatefulWidget {
  const CreatePurchaseScreen({super.key});
  @override
  ConsumerState<CreatePurchaseScreen> createState() =>
      _CreatePurchaseScreenState();
}

class _CreatePurchaseScreenState extends ConsumerState<CreatePurchaseScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createPurchaseProvider);
    final notifier = ref.read(createPurchaseProvider.notifier);
    final now = DateTime.now();

    ref.listen<CreatePurchaseState>(createPurchaseProvider, (_, next) {
      if (next.saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Purchase saved successfully!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        notifier.clearSaved();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('AutoKabely Purchase'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppFormatters.formatDate(now),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'PURCHASES',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 11,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Error banner
          if (state.error != null)
            Container(
              width: double.infinity,
              color: AppColors.error.withOpacity(0.1),
              padding: const EdgeInsets.all(12),
              child: Text(
                state.error!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),

          // Table header
          Container(
            color: Colors.grey.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: const Row(
              children: [
                SizedBox(width: 28, child: Text('N', style: _headerStyle)),
                SizedBox(width: 8),
                Expanded(flex: 3, child: Text('Article Name', style: _headerStyle)),
                SizedBox(width: 8),
                SizedBox(width: 60, child: Text('Qty', style: _headerStyle)),
                SizedBox(width: 8),
                SizedBox(width: 80, child: Text('Price', style: _headerStyle)),
                SizedBox(width: 8),
                SizedBox(width: 80, child: Text('Total', style: _headerStyle)),
                SizedBox(width: 32),
              ],
            ),
          ),

          const Divider(height: 1),

          // Rows
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final row = state.rows[index];
                return _PurchaseRowWidget(
                  index: index,
                  row: row,
                  onArticleChanged: (v) =>
                      notifier.updateRow(row.id, articleName: v),
                  onQtyChanged: (v) =>
                      notifier.updateRow(row.id, quantity: v),
                  onPriceChanged: (v) =>
                      notifier.updateRow(row.id, purchasePrice: v),
                  onDelete: () => notifier.deleteRow(row.id),
                );
              },
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Overall Total Purchase:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      AppFormatters.formatCurrency(state.overallTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: notifier.addRow,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Row'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: state.isSaving ? null : notifier.savePurchase,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: state.isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Save Purchase',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _headerStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );
}

class _PurchaseRowWidget extends StatefulWidget {
  final int index;
  final PurchaseRow row;
  final ValueChanged<String> onArticleChanged;
  final ValueChanged<double> onQtyChanged;
  final ValueChanged<double> onPriceChanged;
  final VoidCallback onDelete;

  const _PurchaseRowWidget({
    required this.index,
    required this.row,
    required this.onArticleChanged,
    required this.onQtyChanged,
    required this.onPriceChanged,
    required this.onDelete,
  });

  @override
  State<_PurchaseRowWidget> createState() => _PurchaseRowWidgetState();
}

class _PurchaseRowWidgetState extends State<_PurchaseRowWidget> {
  late TextEditingController _articleCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _articleCtrl = TextEditingController(text: widget.row.articleName);
    _qtyCtrl = TextEditingController(
        text: widget.row.quantity > 0 ? widget.row.quantity.toString() : '');
    _priceCtrl = TextEditingController(
        text: widget.row.purchasePrice > 0
            ? widget.row.purchasePrice.toString()
            : '');
  }

  @override
  void dispose() {
    _articleCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '${widget.index + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _articleCtrl,
              decoration: const InputDecoration(
                hintText: 'Article...',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onChanged: widget.onArticleChanged,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: '0',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onChanged: (v) =>
                  widget.onQtyChanged(double.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: TextField(
              controller: _priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                hintText: '0.00',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
              onChanged: (v) =>
                  widget.onPriceChanged(double.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              AppFormatters.formatCurrency(widget.row.total),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.accent,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: widget.onDelete,
            icon: const Icon(Icons.close, size: 16),
            color: AppColors.error,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(maxWidth: 28, maxHeight: 28),
          ),
        ],
      ),
    );
  }
}
```

---

## 📄 lib/features/view_purchases/providers/view_purchases_provider.dart

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final purchasesByDateProvider =
    FutureProvider.autoDispose.family<List<Purchase>, DateTime>((ref, date) {
  final db = ref.watch(databaseProvider);
  return db.purchasesDao.getPurchasesByDate(date);
});

final purchaseItemsProvider =
    FutureProvider.autoDispose.family<List<PurchaseItem>, int>((ref, purchaseId) {
  final db = ref.watch(databaseProvider);
  return db.purchaseItemsDao.getItemsForPurchase(purchaseId);
});
```

---

## 📄 lib/features/view_purchases/presentation/view_purchases_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';
import '../providers/view_purchases_provider.dart';

class ViewPurchasesScreen extends ConsumerWidget {
  const ViewPurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final purchasesAsync = ref.watch(purchasesByDateProvider(selectedDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('View Purchases'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
              );
              if (picked != null) {
                ref.read(selectedDateProvider.notifier).state = picked;
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date header
          Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Text(
              AppFormatters.formatDate(selectedDate),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),

          Expanded(
            child: purchasesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (purchases) {
                if (purchases.isEmpty) {
                  return const Center(
                    child: Text(
                      'No purchases for this date.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: purchases.length,
                  itemBuilder: (context, index) => _PurchaseCard(
                    purchase: purchases[index],
                    index: index + 1,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseCard extends ConsumerWidget {
  final Purchase purchase;
  final int index;

  const _PurchaseCard({required this.purchase, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(purchaseItemsProvider(purchase.id));

    Future<void> deletePurchase() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Delete Purchase'),
          content: const Text('Are you sure you want to delete this purchase?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        final db = ref.read(databaseProvider);
        await db.purchaseItemsDao.deleteItemsForPurchase(purchase.id);
        await db.purchasesDao.deletePurchase(purchase.id);
        await db.logsDao.insertLog(
          action: 'Purchase #${purchase.id} deleted',
          entityType: 'purchase',
          entityId: purchase.id,
        );
        ref.invalidate(purchasesByDateProvider(purchase.date));
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Purchase header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text('$index',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        )),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppFormatters.formatDate(purchase.date),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                Text(
                  AppFormatters.formatCurrency(purchase.overallTotal),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: deletePurchase,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.error,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // Items
          itemsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => const SizedBox(),
            data: (items) => Column(
              children: items.asMap().entries.map((entry) {
                final item = entry.value;
                return _ItemRow(item: item, index: entry.key + 1);
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  final PurchaseItem item;
  final int index;
  const _ItemRow({required this.item, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text('$index',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                )),
          ),
          Expanded(
            child: Text(item.articleName,
                style: const TextStyle(fontSize: 14)),
          ),
          Text('×${item.quantity.toStringAsFixed(0)}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(width: 12),
          Text(AppFormatters.formatCurrency(item.purchasePrice),
              style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              AppFormatters.formatCurrency(item.totalPrice),
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 📄 lib/features/log_track/providers/log_track_provider.dart

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';

final logsProvider = StreamProvider.autoDispose<List<Log>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.logsDao.watchAllLogs();
});
```

---

## 📄 lib/features/log_track/presentation/log_track_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/database/app_database.dart';
import '../../../providers/database_provider.dart';
import '../providers/log_track_provider.dart';

class LogTrackScreen extends ConsumerWidget {
  const LogTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(logsProvider);

    Future<void> clearLogs() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Clear All Logs'),
          content: const Text('This will permanently delete all log entries. Continue?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Clear'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        final db = ref.read(databaseProvider);
        await db.logsDao.clearAllLogs();
        await db.logsDao.insertLog(action: 'Logs Cleared', entityType: 'system');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Track'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: clearLogs,
            tooltip: 'Clear all logs',
          ),
        ],
      ),
      body: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(
              child: Text(
                'No activity yet.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _LogItem(log: logs[index]),
          );
        },
      ),
    );
  }
}

class _LogItem extends StatelessWidget {
  final Log log;
  const _LogItem({required this.log});

  @override
  Widget build(BuildContext context) {
    final isAuth = log.entityType == 'auth';
    final isSystem = log.entityType == 'system';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isAuth
                  ? AppColors.accent.withOpacity(0.1)
                  : isSystem
                      ? AppColors.warning.withOpacity(0.1)
                      : AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isAuth
                  ? Icons.fingerprint
                  : isSystem
                      ? Icons.settings_outlined
                      : Icons.receipt_outlined,
              size: 18,
              color: isAuth
                  ? AppColors.accent
                  : isSystem
                      ? AppColors.warning
                      : AppColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.action,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm:ss').format(log.timestamp),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 📄 AndroidManifest.xml additions (android/app/src/main/AndroidManifest.xml)

```xml
<!-- Add inside <manifest> -->
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
<uses-permission android:name="android.permission.USE_FINGERPRINT"/>

<!-- Add inside <activity> -->
<intent-filter>
  <action android:name="android.intent.action.MAIN"/>
  <category android:name="android.intent.category.LAUNCHER"/>
</intent-filter>
```

---

## 🚀 Setup Commands

```bash
# Create project
flutter create autokabely_purchase --org=com.autokabely

# Navigate in
cd autokabely_purchase

# Get dependencies
flutter pub get

# Run build_runner for Drift code generation
dart run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

---

## 📋 Notes

1. Run `dart run build_runner build` after adding Drift tables to regenerate `.g.dart` files.
2. The `local_auth` package requires minSdkVersion 23+ in `android/app/build.gradle`.
3. Add `minSdkVersion 23` in `android/app/build.gradle` under `defaultConfig`.
4. Google fonts (Outfit) must be placed in `assets/fonts/` or fetched via `google_fonts` package.
5. All foreign key cascades should be handled in DAOs (delete items when purchase is deleted).
