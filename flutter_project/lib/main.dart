// ============================================================================
// MejaAntre — Studio Denah Meja Kafe & Manajemen Antrean Interaktif
// ============================================================================
// Mata Kuliah   : Pemrograman Mobile (UAS Gasal 2026/2027)
// Platform      : Flutter / Dart (Single-file, kompatibel dengan dartpad.dev)
// Arsitektur    : ChangeNotifier + InheritedNotifier + ListenableBuilder
//                 (Global/App State) + StatefulWidget/setState (Local UI State)
// Visual & UX   : Responsive 3-Pane Hospitality Console (Desktop >= 1060px),
//                 NavigationRail (Tablet), Bottom NavigationBar (Mobile),
//                 CustomPainter vector furniture & floorplan, animasi halus
//                 dengan dukungan reduced-motion & tema Light/Dark.
// Dependensi    : Hanya library bawaan Flutter (tanpa package eksternal).
// ============================================================================

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const MejaAntreApp());
}

// ============================================================================
// 1. HELPER FORMATTER & MOTION TOKENS
// ============================================================================

/// Memformat angka menjadi Rupiah ringkas: 125000 -> "Rp125.000".
String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buffer.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-' : ''}Rp${buffer.toString()}';
}

/// Memformat jumlah menit sejak tengah malam (0..1439+) ke "HH:MM".
String formatSimClock(int totalMinutes) {
  final normalized = ((totalMinutes % 1440) + 1440) % 1440;
  final hh = (normalized ~/ 60).toString().padLeft(2, '0');
  final mm = (normalized % 60).toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// Durasi animasi yang otomatis menghormati preferensi reduced-motion OS.
Duration motionDuration(BuildContext context, int milliseconds) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
    return Duration.zero;
  }
  return Duration(milliseconds: milliseconds);
}

/// Tabular figures agar angka jam, durasi, persen, dan Rupiah tidak bergeser.
const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];

// ============================================================================
// 2. DESIGN TOKENS — Editorial Warm Limestone & Espresso
// ============================================================================

@immutable
class CafePalette {
  const CafePalette({
    required this.isDark,
    required this.railBg,
    required this.canvasBg,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.woodTop,
    required this.woodEdge,
    required this.floorDot,
    required this.availableFg,
    required this.availableSoft,
    required this.availableLine,
    required this.occupiedFg,
    required this.occupiedSoft,
    required this.occupiedLine,
    required this.reservedFg,
    required this.reservedSoft,
    required this.reservedLine,
    required this.cleaningFg,
    required this.cleaningSoft,
    required this.cleaningLine,
    required this.vipFg,
    required this.vipSoft,
    required this.vipLine,
  });

  final bool isDark;
  final Color railBg;
  final Color canvasBg;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color woodTop;
  final Color woodEdge;
  final Color floorDot;

  final Color availableFg;
  final Color availableSoft;
  final Color availableLine;

  final Color occupiedFg;
  final Color occupiedSoft;
  final Color occupiedLine;

  final Color reservedFg;
  final Color reservedSoft;
  final Color reservedLine;

  final Color cleaningFg;
  final Color cleaningSoft;
  final Color cleaningLine;

  final Color vipFg;
  final Color vipSoft;
  final Color vipLine;

  static const light = CafePalette(
    isDark: false,
    railBg: Color(0xFFEEE9E1),
    canvasBg: Color(0xFFF7F4EE),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF3EFE8),
    border: Color(0xFFE0D9CE),
    borderStrong: Color(0xFFCBBFAD),
    ink: Color(0xFF1E1712),
    inkMuted: Color(0xFF5E5247),
    inkFaint: Color(0xFF8C7D6F),
    accent: Color(0xFF8C3E18),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFF5E9E0),
    woodTop: Color(0xFFF2E6D6),
    woodEdge: Color(0xFFCFA982),
    floorDot: Color(0xFFDCD3C6),
    availableFg: Color(0xFF17664B),
    availableSoft: Color(0xFFEAF4F0),
    availableLine: Color(0xFF8ECAB3),
    occupiedFg: Color(0xFFB3431C),
    occupiedSoft: Color(0xFFFBF0EB),
    occupiedLine: Color(0xFFE6AB95),
    reservedFg: Color(0xFF234D8B),
    reservedSoft: Color(0xFFEDF2F9),
    reservedLine: Color(0xFFA0BAE0),
    cleaningFg: Color(0xFF8F610A),
    cleaningSoft: Color(0xFFFAF3E2),
    cleaningLine: Color(0xFFE2C379),
    vipFg: Color(0xFF66317D),
    vipSoft: Color(0xFFF4EDF7),
    vipLine: Color(0xFFCBA6DA),
  );

  static const dark = CafePalette(
    isDark: true,
    railBg: Color(0xFF110D0A),
    canvasBg: Color(0xFF18130F),
    surface: Color(0xFF221B15),
    surfaceSubtle: Color(0xFF2A211A),
    border: Color(0xFF372C24),
    borderStrong: Color(0xFF4D3E33),
    ink: Color(0xFFF4EDE5),
    inkMuted: Color(0xFFC2B1A2),
    inkFaint: Color(0xFF917F70),
    accent: Color(0xFFE39752),
    onAccent: Color(0xFF1D1107),
    accentSoft: Color(0xFF352518),
    woodTop: Color(0xFF3B2E24),
    woodEdge: Color(0xFF6F533B),
    floorDot: Color(0xFF2D241C),
    availableFg: Color(0xFF63D4A8),
    availableSoft: Color(0xFF132A22),
    availableLine: Color(0xFF265C47),
    occupiedFg: Color(0xFFF59D79),
    occupiedSoft: Color(0xFF301C15),
    occupiedLine: Color(0xFF6B3826),
    reservedFg: Color(0xFF8BB8F5),
    reservedSoft: Color(0xFF15243A),
    reservedLine: Color(0xFF2D4E7E),
    cleaningFg: Color(0xFFF0C665),
    cleaningSoft: Color(0xFF2E2410),
    cleaningLine: Color(0xFF6A531E),
    vipFg: Color(0xFFD2A4EA),
    vipSoft: Color(0xFF281A33),
    vipLine: Color(0xFF5A3771),
  );

  static CafePalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  StatusStyle styleFor(TableStatus status) {
    switch (status) {
      case TableStatus.available:
        return StatusStyle(
          fg: availableFg,
          soft: availableSoft,
          line: availableLine,
          icon: Icons.check_circle_outline_rounded,
          shortLabel: 'Kosong',
        );
      case TableStatus.occupied:
        return StatusStyle(
          fg: occupiedFg,
          soft: occupiedSoft,
          line: occupiedLine,
          icon: Icons.person_outline_rounded,
          shortLabel: 'Terisi',
        );
      case TableStatus.reserved:
        return StatusStyle(
          fg: reservedFg,
          soft: reservedSoft,
          line: reservedLine,
          icon: Icons.bookmark_border_rounded,
          shortLabel: 'Dipesan',
        );
      case TableStatus.cleaning:
        return StatusStyle(
          fg: cleaningFg,
          soft: cleaningSoft,
          line: cleaningLine,
          icon: Icons.auto_awesome_outlined,
          shortLabel: 'Bersih-bersih',
        );
    }
  }
}

class StatusStyle {
  const StatusStyle({
    required this.fg,
    required this.soft,
    required this.line,
    required this.icon,
    required this.shortLabel,
  });

  final Color fg;
  final Color soft;
  final Color line;
  final IconData icon;
  final String shortLabel;
}

ThemeData buildCafeTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? CafePalette.dark : CafePalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.inkMuted,
    secondary: p.isDark ? const Color(0xFFC98B56) : const Color(0xFF704224),
    secondaryContainer: p.accentSoft,
    onSecondaryContainer: p.isDark ? const Color(0xFFFFE2C7) : const Color(0xFF4F210A),
    outline: p.border,
    outlineVariant: p.border,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.canvasBg,
    iconTheme: IconThemeData(color: p.ink),
    dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvasBg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.ink,
      iconTheme: IconThemeData(color: p.ink),
      actionsIconTheme: IconThemeData(color: p.ink),
      elevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        side: BorderSide(color: p.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surfaceSubtle,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.accent, width: 1.5),
      ),
      labelStyle: TextStyle(color: p.inkMuted, fontSize: 13.5),
      hintStyle: TextStyle(color: p.inkFaint, fontSize: 13.5),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.isDark ? const Color(0xFF33281F) : const Color(0xFF1E1712),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
      actionTextColor: const Color(0xFFF3B872),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      height: 68,
      indicatorColor: p.accentSoft,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? p.accent : p.inkMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22,
          color: selected ? p.accent : p.inkMuted,
        );
      }),
    ),
  );
}

// ============================================================================
// 3. DATA MODEL & IMMUTABLE SNAPSHOT
// ============================================================================

enum TableZone {
  indoor('Indoor AC', 'Area Sejuk · Stopkontak', Icons.air_rounded),
  outdoor('Teras', 'Semi-Outdoor · Santai', Icons.deck_outlined),
  bar('Bar Kopi', 'Slow Bar · Espresso', Icons.countertops_outlined);

  const TableZone(this.label, this.subtitle, this.icon);
  final String label;
  final String subtitle;
  final IconData icon;
}

enum TableStatus {
  available('Kosong'),
  occupied('Terisi'),
  reserved('Dipesan'),
  cleaning('Bersih-bersih');

  const TableStatus(this.label);
  final String label;
}

enum QueuePriority {
  regular('Reguler'),
  vip('Prioritas');

  const QueuePriority(this.label);
  final String label;
}

enum QueueSortMode {
  priority('Prioritas & Urutan'),
  shortestWait('Estimasi Tercepat'),
  largestParty('Rombongan Terbesar');

  const QueueSortMode(this.label);
  final String label;
}

@immutable
class CafeTable {
  const CafeTable({
    required this.id,
    required this.label,
    required this.seats,
    required this.zone,
    required this.status,
    this.guestName,
    this.guestSize = 0,
    this.seatedAtMinute,
    this.estimatedDuration = 45,
    this.reservedForTime,
    this.note = '',
    this.orderTotal = 0,
  });

  final String id;
  final String label;
  final int seats;
  final TableZone zone;
  final TableStatus status;
  final String? guestName;
  final int guestSize;
  final int? seatedAtMinute;
  final int estimatedDuration;
  final String? reservedForTime;
  final String note;
  final int orderTotal;

  int elapsedMinutes(int simMinutes) {
    if (status != TableStatus.occupied || seatedAtMinute == null) return 0;
    return math.max(0, simMinutes - seatedAtMinute!);
  }

  int remainingMinutes(int simMinutes) {
    if (status != TableStatus.occupied) return 0;
    return math.max(0, estimatedDuration - elapsedMinutes(simMinutes));
  }

  double progressRatio(int simMinutes) {
    if (status != TableStatus.occupied || estimatedDuration <= 0) return 0;
    return (elapsedMinutes(simMinutes) / estimatedDuration).clamp(0.0, 1.0);
  }

  bool isOvertime(int simMinutes) {
    return status == TableStatus.occupied &&
        elapsedMinutes(simMinutes) > estimatedDuration;
  }

  CafeTable copyWith({
    String? id,
    String? label,
    int? seats,
    TableZone? zone,
    TableStatus? status,
    String? guestName,
    bool clearGuestName = false,
    int? guestSize,
    int? seatedAtMinute,
    bool clearSeatedAtMinute = false,
    int? estimatedDuration,
    String? reservedForTime,
    bool clearReservedForTime = false,
    String? note,
    int? orderTotal,
  }) {
    return CafeTable(
      id: id ?? this.id,
      label: label ?? this.label,
      seats: seats ?? this.seats,
      zone: zone ?? this.zone,
      status: status ?? this.status,
      guestName: clearGuestName ? null : (guestName ?? this.guestName),
      guestSize: guestSize ?? this.guestSize,
      seatedAtMinute: clearSeatedAtMinute
          ? null
          : (seatedAtMinute ?? this.seatedAtMinute),
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      reservedForTime: clearReservedForTime
          ? null
          : (reservedForTime ?? this.reservedForTime),
      note: note ?? this.note,
      orderTotal: orderTotal ?? this.orderTotal,
    );
  }
}

@immutable
class QueueGuest {
  const QueueGuest({
    required this.id,
    required this.ticketNumber,
    required this.name,
    required this.partySize,
    required this.priority,
    required this.joinedAtMinute,
    this.preferredZone,
    this.note = '',
  });

  final String id;
  final String ticketNumber;
  final String name;
  final int partySize;
  final TableZone? preferredZone;
  final QueuePriority priority;
  final int joinedAtMinute;
  final String note;

  int waitingMinutes(int simMinutes) => math.max(0, simMinutes - joinedAtMinute);

  QueueGuest copyWith({
    QueuePriority? priority,
    TableZone? preferredZone,
    bool clearPreferredZone = false,
    String? note,
  }) {
    return QueueGuest(
      id: id,
      ticketNumber: ticketNumber,
      name: name,
      partySize: partySize,
      preferredZone: clearPreferredZone
          ? null
          : (preferredZone ?? this.preferredZone),
      priority: priority ?? this.priority,
      joinedAtMinute: joinedAtMinute,
      note: note ?? this.note,
    );
  }
}

@immutable
class CompletedVisit {
  const CompletedVisit({
    required this.id,
    required this.tableLabel,
    required this.zone,
    required this.guestName,
    required this.partySize,
    required this.durationMinutes,
    required this.billAmount,
    required this.completedAtMinute,
  });

  final String id;
  final String tableLabel;
  final TableZone zone;
  final String guestName;
  final int partySize;
  final int durationMinutes;
  final int billAmount;
  final int completedAtMinute;
}

@immutable
class TableMatch {
  const TableMatch({required this.table, required this.isPreferredZone});
  final CafeTable table;
  final bool isPreferredZone;
}

@immutable
class _CafeSnapshot {
  const _CafeSnapshot({
    required this.tables,
    required this.queue,
    required this.history,
    required this.simMinutes,
    required this.nextTicketNumber,
    required this.nextGuestSeq,
    required this.nextVisitSeq,
    required this.activeGuestIdToSeat,
    required this.selectedTableId,
  });

  final List<CafeTable> tables;
  final List<QueueGuest> queue;
  final List<CompletedVisit> history;
  final int simMinutes;
  final int nextTicketNumber;
  final int nextGuestSeq;
  final int nextVisitSeq;
  final String? activeGuestIdToSeat;
  final String? selectedTableId;
}

@immutable
class ZoneStat {
  const ZoneStat({
    required this.occupied,
    required this.total,
    required this.available,
    required this.reserved,
    required this.cleaning,
  });

  final int occupied;
  final int total;
  final int available;
  final int reserved;
  final int cleaning;

  double get rate => total == 0 ? 0 : occupied / total;
}

@immutable
class CafeMetrics {
  const CafeMetrics({
    required this.totalTables,
    required this.availableCount,
    required this.occupiedCount,
    required this.reservedCount,
    required this.cleaningCount,
    required this.totalSeats,
    required this.occupiedSeats,
    required this.waitingGroups,
    required this.waitingGuests,
    required this.vipWaitingCount,
    required this.averageWaitMinutes,
    required this.activeBillTotal,
    required this.completedRevenue,
    required this.totalGuestsServed,
    required this.averageDiningDuration,
    required this.zoneOccupancy,
  });

  final int totalTables;
  final int availableCount;
  final int occupiedCount;
  final int reservedCount;
  final int cleaningCount;
  final int totalSeats;
  final int occupiedSeats;
  final int waitingGroups;
  final int waitingGuests;
  final int vipWaitingCount;
  final int averageWaitMinutes;
  final int activeBillTotal;
  final int completedRevenue;
  final int totalGuestsServed;
  final int averageDiningDuration;
  final Map<TableZone, ZoneStat> zoneOccupancy;

  double get tableOccupancyRate =>
      totalTables == 0 ? 0 : occupiedCount / totalTables;

  double get seatOccupancyRate =>
      totalSeats == 0 ? 0 : occupiedSeats / totalSeats;

  int countFor(TableStatus status) {
    switch (status) {
      case TableStatus.available:
        return availableCount;
      case TableStatus.occupied:
        return occupiedCount;
      case TableStatus.reserved:
        return reservedCount;
      case TableStatus.cleaning:
        return cleaningCount;
    }
  }
}

/// Menghitung persentase bulat yang totalnya tepat 100% (largest-remainder).
Map<TableStatus, int> computeStatusPercentages(CafeMetrics metrics) {
  final total = metrics.totalTables;
  if (total == 0) {
    return {for (final s in TableStatus.values) s: 0};
  }
  final raw = <TableStatus, double>{};
  final floored = <TableStatus, int>{};
  var sum = 0;
  for (final s in TableStatus.values) {
    final exact = metrics.countFor(s) * 100 / total;
    raw[s] = exact;
    final f = exact.floor();
    floored[s] = f;
    sum += f;
  }
  final remainder = 100 - sum;
  final sorted = TableStatus.values.toList()
    ..sort((a, b) {
      final diff = (raw[b]! - floored[b]!) - (raw[a]! - floored[a]!);
      if (diff.abs() > 0.0001) return diff > 0 ? 1 : -1;
      return metrics.countFor(b).compareTo(metrics.countFor(a));
    });
  for (var i = 0; i < remainder; i++) {
    final key = sorted[i % sorted.length];
    floored[key] = floored[key]! + 1;
  }
  return floored;
}

// ============================================================================
// 4. GLOBAL STATE MANAGEMENT (ChangeNotifier + InheritedNotifier)
// ============================================================================

class CafeController extends ChangeNotifier {
  CafeController() {
    _loadInitialData();
  }

  static const int _maxUndoHistory = 20;

  List<CafeTable> _tables = const [];
  List<QueueGuest> _queue = const [];
  List<CompletedVisit> _history = const [];
  int _simMinutes = 14 * 60;
  int _nextTicketNumber = 6;
  int _nextGuestSeq = 6;
  int _nextVisitSeq = 5;

  int _selectedTab = 0;
  ThemeMode _themeMode = ThemeMode.light;
  String? _activeGuestIdToSeat;
  String? _selectedTableId; // Untuk panel inspektor sisi kanan di desktop

  TableZone? _zoneFilter;
  TableStatus? _statusFilter;
  int _minSeatsFilter = 0;

  String _queueSearch = '';
  TableZone? _queueZoneFilter;
  QueueSortMode _queueSortMode = QueueSortMode.priority;

  final List<_CafeSnapshot> _undoStack = [];
  final List<_CafeSnapshot> _redoStack = [];

  Timer? _autoTimer;
  bool _autoSimRunning = false;

  // --- Getters ---
  List<CafeTable> get tables => List.unmodifiable(_tables);
  List<QueueGuest> get queue => List.unmodifiable(_queue);
  List<CompletedVisit> get history => List.unmodifiable(_history);
  int get simMinutes => _simMinutes;
  int get selectedTab => _selectedTab;
  ThemeMode get themeMode => _themeMode;
  String? get activeGuestIdToSeat => _activeGuestIdToSeat;
  String? get selectedTableId => _selectedTableId;
  TableZone? get zoneFilter => _zoneFilter;
  TableStatus? get statusFilter => _statusFilter;
  int get minSeatsFilter => _minSeatsFilter;
  String get queueSearch => _queueSearch;
  TableZone? get queueZoneFilter => _queueZoneFilter;
  QueueSortMode get queueSortMode => _queueSortMode;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  bool get autoSimRunning => _autoSimRunning;
  int get nextTicketNumber => _nextTicketNumber;

  bool get hasDenahFilter =>
      _zoneFilter != null || _statusFilter != null || _minSeatsFilter > 0;

  CafeTable? get selectedTable {
    if (_selectedTableId == null) return null;
    for (final t in _tables) {
      if (t.id == _selectedTableId) return t;
    }
    return null;
  }

  QueueGuest? get activeGuestToSeat {
    if (_activeGuestIdToSeat == null) return null;
    for (final g in _queue) {
      if (g.id == _activeGuestIdToSeat) return g;
    }
    return null;
  }

  bool tableMatchesFilters(CafeTable t) {
    if (_zoneFilter != null && t.zone != _zoneFilter) return false;
    if (_statusFilter != null && t.status != _statusFilter) return false;
    if (_minSeatsFilter > 0 && t.seats < _minSeatsFilter) return false;
    return true;
  }

  List<CafeTable> get filteredTables =>
      _tables.where(tableMatchesFilters).toList();

  List<CafeTable> tablesInZone(TableZone zone) =>
      _tables.where((t) => t.zone == zone).toList();

  CafeMetrics get metrics {
    var available = 0;
    var occupied = 0;
    var reserved = 0;
    var cleaning = 0;
    var totalSeats = 0;
    var occupiedSeats = 0;
    var activeBill = 0;

    final zTotal = <TableZone, int>{for (final z in TableZone.values) z: 0};
    final zOcc = <TableZone, int>{for (final z in TableZone.values) z: 0};
    final zAvail = <TableZone, int>{for (final z in TableZone.values) z: 0};
    final zRes = <TableZone, int>{for (final z in TableZone.values) z: 0};
    final zClean = <TableZone, int>{for (final z in TableZone.values) z: 0};

    for (final t in _tables) {
      totalSeats += t.seats;
      zTotal[t.zone] = zTotal[t.zone]! + 1;
      switch (t.status) {
        case TableStatus.available:
          available++;
          zAvail[t.zone] = zAvail[t.zone]! + 1;
        case TableStatus.occupied:
          occupied++;
          occupiedSeats += t.guestSize > 0 ? t.guestSize : t.seats;
          activeBill += t.orderTotal;
          zOcc[t.zone] = zOcc[t.zone]! + 1;
        case TableStatus.reserved:
          reserved++;
          zRes[t.zone] = zRes[t.zone]! + 1;
        case TableStatus.cleaning:
          cleaning++;
          zClean[t.zone] = zClean[t.zone]! + 1;
      }
    }

    var waitingGuests = 0;
    var vipWaiting = 0;
    var waitSum = 0;
    for (final g in _queue) {
      waitingGuests += g.partySize;
      if (g.priority == QueuePriority.vip) vipWaiting++;
      waitSum += estimateWaitMinutesFor(g);
    }

    var revenue = 0;
    var guestsServed = 0;
    var durationSum = 0;
    for (final visit in _history) {
      revenue += visit.billAmount;
      guestsServed += visit.partySize;
      durationSum += visit.durationMinutes;
    }

    return CafeMetrics(
      totalTables: _tables.length,
      availableCount: available,
      occupiedCount: occupied,
      reservedCount: reserved,
      cleaningCount: cleaning,
      totalSeats: totalSeats,
      occupiedSeats: occupiedSeats,
      waitingGroups: _queue.length,
      waitingGuests: waitingGuests,
      vipWaitingCount: vipWaiting,
      averageWaitMinutes: _queue.isEmpty ? 0 : (waitSum / _queue.length).round(),
      activeBillTotal: activeBill,
      completedRevenue: revenue,
      totalGuestsServed: guestsServed,
      averageDiningDuration:
          _history.isEmpty ? 0 : (durationSum / _history.length).round(),
      zoneOccupancy: {
        for (final z in TableZone.values)
          z: ZoneStat(
            occupied: zOcc[z]!,
            total: zTotal[z]!,
            available: zAvail[z]!,
            reserved: zRes[z]!,
            cleaning: zClean[z]!,
          ),
      },
    );
  }

  /// Beban kunjungan per jam simulasi untuk grafik tren pada tab Statistik.
  List<({String label, int value, bool isCurrent})> get hourlyLoadData {
    final currentHour = (_simMinutes ~/ 60) % 24;
    final activeLoad = metrics.occupiedCount + metrics.waitingGroups;
    return [
      (label: '10', value: 3, isCurrent: currentHour == 10),
      (label: '11', value: 5, isCurrent: currentHour == 11),
      (label: '12', value: 9, isCurrent: currentHour == 12),
      (label: '13', value: 11, isCurrent: currentHour == 13),
      (label: '14', value: math.max(2, activeLoad), isCurrent: currentHour == 14),
      (label: '15', value: math.max(4, activeLoad - 2), isCurrent: currentHour >= 15),
    ];
  }

  List<QueueGuest> get filteredQueue {
    final query = _queueSearch.trim().toLowerCase();
    final filtered = _queue.where((g) {
      if (_queueZoneFilter != null && g.preferredZone != _queueZoneFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchName = g.name.toLowerCase().contains(query);
        final matchTicket = g.ticketNumber.toLowerCase().contains(query);
        final matchNote = g.note.toLowerCase().contains(query);
        if (!matchName && !matchTicket && !matchNote) return false;
      }
      return true;
    }).toList();

    switch (_queueSortMode) {
      case QueueSortMode.priority:
        filtered.sort((a, b) {
          final pCmp = b.priority.index.compareTo(a.priority.index);
          if (pCmp != 0) return pCmp;
          return _queue.indexOf(a).compareTo(_queue.indexOf(b));
        });
      case QueueSortMode.shortestWait:
        filtered.sort((a, b) {
          final wCmp =
              estimateWaitMinutesFor(a).compareTo(estimateWaitMinutesFor(b));
          if (wCmp != 0) return wCmp;
          return b.priority.index.compareTo(a.priority.index);
        });
      case QueueSortMode.largestParty:
        filtered.sort((a, b) {
          final sCmp = b.partySize.compareTo(a.partySize);
          if (sCmp != 0) return sCmp;
          return _queue.indexOf(a).compareTo(_queue.indexOf(b));
        });
    }
    return filtered;
  }

  List<QueueGuest> get prioritizedQueue {
    final list = List<QueueGuest>.from(_queue);
    list.sort((a, b) {
      final pCmp = b.priority.index.compareTo(a.priority.index);
      if (pCmp != 0) return pCmp;
      return _queue.indexOf(a).compareTo(_queue.indexOf(b));
    });
    return list;
  }

  bool isTableEligibleFor(CafeTable table, QueueGuest guest) {
    return table.status == TableStatus.available &&
        table.seats >= guest.partySize;
  }

  TableMatch? bestTableFor(QueueGuest guest) {
    final eligible = _tables.where((t) => isTableEligibleFor(t, guest)).toList();
    if (eligible.isEmpty) return null;
    eligible.sort((a, b) {
      final aPref = guest.preferredZone == null || a.zone == guest.preferredZone;
      final bPref = guest.preferredZone == null || b.zone == guest.preferredZone;
      if (aPref != bPref) return aPref ? -1 : 1;
      final seatCmp = a.seats.compareTo(b.seats);
      if (seatCmp != 0) return seatCmp;
      return a.label.compareTo(b.label);
    });
    final chosen = eligible.first;
    final preferred =
        guest.preferredZone == null || chosen.zone == guest.preferredZone;
    return TableMatch(table: chosen, isPreferredZone: preferred);
  }

  ({QueueGuest guest, TableMatch match})? nextAutoAssignCandidate() {
    for (final guest in prioritizedQueue) {
      final match = bestTableFor(guest);
      if (match != null) return (guest: guest, match: match);
    }
    return null;
  }

  int estimateWaitMinutesFor(QueueGuest guest) {
    return estimateWaitForCriteria(
      partySize: guest.partySize,
      preferredZone: guest.preferredZone,
      priority: guest.priority,
      excludeGuestId: guest.id,
    );
  }

  int estimateWaitForCriteria({
    required int partySize,
    required TableZone? preferredZone,
    required QueuePriority priority,
    String? excludeGuestId,
  }) {
    final hasInstant = _tables.any(
      (t) => t.status == TableStatus.available && t.seats >= partySize,
    );
    if (hasInstant) return 0;

    var aheadCount = 0;
    for (final other in _queue) {
      if (other.id == excludeGuestId) break;
      if (other.priority.index >= priority.index &&
          other.partySize <= partySize + 2) {
        aheadCount++;
      }
    }

    final etaPool = <int>[];
    for (final t in _tables) {
      if (t.seats < partySize) continue;
      final zoneBonus = (preferredZone != null && t.zone != preferredZone) ? 4 : 0;
      switch (t.status) {
        case TableStatus.cleaning:
          etaPool.add(5 + zoneBonus);
        case TableStatus.occupied:
          etaPool.add(math.max(6, t.remainingMinutes(_simMinutes)) + 4 + zoneBonus);
        case TableStatus.reserved:
          etaPool.add(35 + zoneBonus);
        case TableStatus.available:
          etaPool.add(0);
      }
    }
    if (etaPool.isEmpty) return 60;
    etaPool.sort();
    final idx = math.min(aheadCount, etaPool.length - 1);
    final overflow = aheadCount >= etaPool.length ? aheadCount - etaPool.length + 1 : 0;
    return (etaPool[idx] + overflow * 18).clamp(4, 90);
  }

  List<QueueGuest> matchingGuestsForTable(CafeTable table) {
    final matches = prioritizedQueue.where((g) => g.partySize <= table.seats).toList();
    matches.sort((a, b) {
      final aPref = a.preferredZone == null || a.preferredZone == table.zone;
      final bPref = b.preferredZone == null || b.preferredZone == table.zone;
      if (aPref != bPref) return aPref ? -1 : 1;
      final pCmp = b.priority.index.compareTo(a.priority.index);
      if (pCmp != 0) return pCmp;
      return _queue.indexOf(a).compareTo(_queue.indexOf(b));
    });
    return matches;
  }

  // --- Navigasi & Seleksi ---
  void setTab(int index) {
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  void selectTable(String? tableId) {
    if (_selectedTableId == tableId) return;
    _selectedTableId = tableId;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // --- Filter ---
  void setZoneFilter(TableZone? zone) {
    _zoneFilter = _zoneFilter == zone ? null : zone;
    notifyListeners();
  }

  void setStatusFilter(TableStatus? status) {
    _statusFilter = _statusFilter == status ? null : status;
    notifyListeners();
  }

  void setMinSeatsFilter(int seats) {
    _minSeatsFilter = _minSeatsFilter == seats ? 0 : seats;
    notifyListeners();
  }

  void clearDenahFilters() {
    _zoneFilter = null;
    _statusFilter = null;
    _minSeatsFilter = 0;
    notifyListeners();
  }

  void setQueueSearch(String query) {
    if (_queueSearch == query) return;
    _queueSearch = query;
    notifyListeners();
  }

  void setQueueZoneFilter(TableZone? zone) {
    _queueZoneFilter = _queueZoneFilter == zone ? null : zone;
    notifyListeners();
  }

  void setQueueSortMode(QueueSortMode mode) {
    if (_queueSortMode == mode) return;
    _queueSortMode = mode;
    notifyListeners();
  }

  // --- Seating Mode ---
  void startSeatingMode(String guestId) {
    _activeGuestIdToSeat = guestId;
    _selectedTableId = null;
    _zoneFilter = null;
    _statusFilter = null;
    _minSeatsFilter = 0;
    _selectedTab = 0;
    notifyListeners();
  }

  void cancelSeatingMode() {
    if (_activeGuestIdToSeat == null) return;
    _activeGuestIdToSeat = null;
    notifyListeners();
  }

  // --- Undo / Redo ---
  _CafeSnapshot _capture() => _CafeSnapshot(
        tables: List<CafeTable>.from(_tables),
        queue: List<QueueGuest>.from(_queue),
        history: List<CompletedVisit>.from(_history),
        simMinutes: _simMinutes,
        nextTicketNumber: _nextTicketNumber,
        nextGuestSeq: _nextGuestSeq,
        nextVisitSeq: _nextVisitSeq,
        activeGuestIdToSeat: _activeGuestIdToSeat,
        selectedTableId: _selectedTableId,
      );

  void _pushSnapshot() {
    _undoStack.add(_capture());
    if (_undoStack.length > _maxUndoHistory) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _restore(_CafeSnapshot snap) {
    _tables = List<CafeTable>.from(snap.tables);
    _queue = List<QueueGuest>.from(snap.queue);
    _history = List<CompletedVisit>.from(snap.history);
    _simMinutes = snap.simMinutes;
    _nextTicketNumber = snap.nextTicketNumber;
    _nextGuestSeq = snap.nextGuestSeq;
    _nextVisitSeq = snap.nextVisitSeq;
    _activeGuestIdToSeat = snap.activeGuestIdToSeat;
    _selectedTableId = snap.selectedTableId;
  }

  bool undo() {
    if (_undoStack.isEmpty) return false;
    _redoStack.add(_capture());
    _restore(_undoStack.removeLast());
    notifyListeners();
    return true;
  }

  bool redo() {
    if (_redoStack.isEmpty) return false;
    _undoStack.add(_capture());
    _restore(_redoStack.removeLast());
    notifyListeners();
    return true;
  }

  // --- Mutasi ---
  bool seatGuestAtTable(String guestId, String tableId) {
    final gIdx = _queue.indexWhere((g) => g.id == guestId);
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (gIdx == -1 || tIdx == -1) return false;
    final guest = _queue[gIdx];
    final table = _tables[tIdx];
    if (!isTableEligibleFor(table, guest)) return false;

    _pushSnapshot();
    final updatedQueue = List<QueueGuest>.from(_queue)..removeAt(gIdx);
    final updatedTables = List<CafeTable>.from(_tables);
    updatedTables[tIdx] = table.copyWith(
      status: TableStatus.occupied,
      guestName: guest.name,
      guestSize: guest.partySize,
      seatedAtMinute: _simMinutes,
      estimatedDuration: guest.partySize >= 5 ? 60 : 45,
      clearReservedForTime: true,
      note: guest.note,
      orderTotal: guest.partySize * 32000,
    );
    _queue = updatedQueue;
    _tables = updatedTables;
    if (_activeGuestIdToSeat == guestId) _activeGuestIdToSeat = null;
    notifyListeners();
    return true;
  }

  ({QueueGuest guest, CafeTable table})? autoAssignNextGuest() {
    final candidate = nextAutoAssignCandidate();
    if (candidate == null) return null;
    if (!seatGuestAtTable(candidate.guest.id, candidate.match.table.id)) {
      return null;
    }
    return (guest: candidate.guest, table: candidate.match.table);
  }

  bool seatWalkIn({
    required String tableId,
    required String guestName,
    required int partySize,
    String note = '',
    int initialOrder = 0,
    int estimatedDuration = 45,
  }) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.available) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(
      status: TableStatus.occupied,
      guestName: guestName.trim(),
      guestSize: partySize.clamp(1, table.seats),
      seatedAtMinute: _simMinutes,
      estimatedDuration: estimatedDuration,
      clearReservedForTime: true,
      note: note.trim(),
      orderTotal: initialOrder,
    );
    _tables = updated;
    notifyListeners();
    return true;
  }

  bool reserveTable({
    required String tableId,
    required String guestName,
    required int partySize,
    required String timeLabel,
    String note = '',
  }) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.available) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(
      status: TableStatus.reserved,
      guestName: guestName.trim(),
      guestSize: partySize.clamp(1, table.seats),
      clearSeatedAtMinute: true,
      reservedForTime: timeLabel.trim(),
      note: note.trim(),
      orderTotal: 0,
    );
    _tables = updated;
    notifyListeners();
    return true;
  }

  bool checkInReservation(String tableId) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.reserved) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(
      status: TableStatus.occupied,
      seatedAtMinute: _simMinutes,
      estimatedDuration: table.guestSize >= 5 ? 60 : 50,
      clearReservedForTime: true,
      orderTotal: math.max(1, table.guestSize) * 35000,
    );
    _tables = updated;
    notifyListeners();
    return true;
  }

  bool cancelReservation(String tableId) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.reserved) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(
      status: TableStatus.available,
      clearGuestName: true,
      guestSize: 0,
      clearSeatedAtMinute: true,
      clearReservedForTime: true,
      note: '',
      orderTotal: 0,
    );
    _tables = updated;
    notifyListeners();
    return true;
  }

  bool addOrderToTable(String tableId, int amount) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1 || amount <= 0) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.occupied) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(orderTotal: table.orderTotal + amount);
    _tables = updated;
    notifyListeners();
    return true;
  }

  CompletedVisit? finishDining(String tableId) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return null;
    final table = _tables[tIdx];
    if (table.status != TableStatus.occupied) return null;

    _pushSnapshot();
    final duration = math.max(5, table.elapsedMinutes(_simMinutes));
    final visit = CompletedVisit(
      id: 'V-${_nextVisitSeq++}',
      tableLabel: table.label,
      zone: table.zone,
      guestName: table.guestName ?? 'Tamu',
      partySize: math.max(1, table.guestSize),
      durationMinutes: duration,
      billAmount: table.orderTotal,
      completedAtMinute: _simMinutes,
    );
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(
      status: TableStatus.cleaning,
      clearGuestName: true,
      guestSize: 0,
      clearSeatedAtMinute: true,
      clearReservedForTime: true,
      note: '',
      orderTotal: 0,
    );
    _tables = updated;
    _history = [visit, ..._history];
    notifyListeners();
    return visit;
  }

  bool markTableClean(String tableId) {
    final tIdx = _tables.indexWhere((t) => t.id == tableId);
    if (tIdx == -1) return false;
    final table = _tables[tIdx];
    if (table.status != TableStatus.cleaning) return false;

    _pushSnapshot();
    final updated = List<CafeTable>.from(_tables);
    updated[tIdx] = table.copyWith(status: TableStatus.available);
    _tables = updated;
    notifyListeners();
    return true;
  }

  int cleanAllTables() {
    final count = _tables.where((t) => t.status == TableStatus.cleaning).length;
    if (count == 0) return 0;
    _pushSnapshot();
    _tables = _tables
        .map((t) => t.status == TableStatus.cleaning
            ? t.copyWith(status: TableStatus.available)
            : t)
        .toList();
    notifyListeners();
    return count;
  }

  QueueGuest addQueueGuest({
    required String name,
    required int partySize,
    required TableZone? preferredZone,
    required QueuePriority priority,
    String note = '',
  }) {
    _pushSnapshot();
    final ticket = 'Q-${_nextTicketNumber.toString().padLeft(2, '0')}';
    _nextTicketNumber++;
    final guest = QueueGuest(
      id: 'G-${_nextGuestSeq++}',
      ticketNumber: ticket,
      name: name.trim(),
      partySize: partySize.clamp(1, 10),
      preferredZone: preferredZone,
      priority: priority,
      joinedAtMinute: _simMinutes,
      note: note.trim(),
    );
    _queue = [..._queue, guest];
    notifyListeners();
    return guest;
  }

  bool removeQueueGuest(String guestId) {
    final idx = _queue.indexWhere((g) => g.id == guestId);
    if (idx == -1) return false;
    _pushSnapshot();
    _queue = List<QueueGuest>.from(_queue)..removeAt(idx);
    if (_activeGuestIdToSeat == guestId) _activeGuestIdToSeat = null;
    notifyListeners();
    return true;
  }

  bool toggleGuestPriority(String guestId) {
    final idx = _queue.indexWhere((g) => g.id == guestId);
    if (idx == -1) return false;
    _pushSnapshot();
    final current = _queue[idx];
    final updated = List<QueueGuest>.from(_queue);
    updated[idx] = current.copyWith(
      priority: current.priority == QueuePriority.vip
          ? QueuePriority.regular
          : QueuePriority.vip,
    );
    _queue = updated;
    notifyListeners();
    return true;
  }

  bool moveQueueGuest(String guestId, int delta) {
    final idx = _queue.indexWhere((g) => g.id == guestId);
    if (idx == -1) return false;
    final target = idx + delta;
    if (target < 0 || target >= _queue.length) return false;
    _pushSnapshot();
    final updated = List<QueueGuest>.from(_queue);
    final item = updated.removeAt(idx);
    updated.insert(target, item);
    _queue = updated;
    notifyListeners();
    return true;
  }

  void advanceSimulationMinutes(int minutes, {bool recordUndo = true}) {
    if (minutes <= 0) return;
    if (recordUndo) _pushSnapshot();
    _simMinutes += minutes;
    notifyListeners();
  }

  void toggleAutoSimulation() {
    if (_autoSimRunning) {
      _autoTimer?.cancel();
      _autoTimer = null;
      _autoSimRunning = false;
    } else {
      _autoSimRunning = true;
      _autoTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        _simMinutes += 1;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void resetDemoData() {
    _pushSnapshot();
    _autoTimer?.cancel();
    _autoTimer = null;
    _autoSimRunning = false;
    _activeGuestIdToSeat = null;
    _selectedTableId = null;
    _loadInitialData();
    notifyListeners();
  }

  void _loadInitialData() {
    _simMinutes = 14 * 60;
    _nextTicketNumber = 6;
    _nextGuestSeq = 6;
    _nextVisitSeq = 5;

    _tables = const [
      CafeTable(
        id: 'A1', label: 'A1', seats: 2, zone: TableZone.indoor,
        status: TableStatus.occupied, guestName: 'Dina & Bimo', guestSize: 2,
        seatedAtMinute: 13 * 60 + 35, estimatedDuration: 45,
        note: '2 Latte & Croissant', orderTotal: 85000,
      ),
      CafeTable(
        id: 'A2', label: 'A2', seats: 4, zone: TableZone.indoor,
        status: TableStatus.occupied, guestName: 'Kel. Hendra', guestSize: 4,
        seatedAtMinute: 13 * 60 + 15, estimatedDuration: 55,
        note: 'Dekat stopkontak', orderTotal: 168000,
      ),
      CafeTable(
        id: 'A3', label: 'A3', seats: 4, zone: TableZone.indoor,
        status: TableStatus.available,
      ),
      CafeTable(
        id: 'A4', label: 'A4', seats: 6, zone: TableZone.indoor,
        status: TableStatus.reserved, guestName: 'Tim Produk', guestSize: 5,
        reservedForTime: '14:30', note: 'Sudut diskusi tenang',
      ),
      CafeTable(
        id: 'A5', label: 'A5', seats: 2, zone: TableZone.indoor,
        status: TableStatus.cleaning,
      ),
      CafeTable(
        id: 'T1', label: 'T1', seats: 2, zone: TableZone.outdoor,
        status: TableStatus.available,
      ),
      CafeTable(
        id: 'T2', label: 'T2', seats: 4, zone: TableZone.outdoor,
        status: TableStatus.occupied, guestName: 'Nadia & Tim', guestSize: 3,
        seatedAtMinute: 13 * 60 + 45, estimatedDuration: 50,
        note: 'Non-smoking area', orderTotal: 112000,
      ),
      CafeTable(
        id: 'T3', label: 'T3', seats: 6, zone: TableZone.outdoor,
        status: TableStatus.occupied, guestName: 'Komunitas Buku', guestSize: 5,
        seatedAtMinute: 13 * 60 + 5, estimatedDuration: 50,
        note: 'Melewati estimasi durasi', orderTotal: 245000,
      ),
      CafeTable(
        id: 'T4', label: 'T4', seats: 4, zone: TableZone.outdoor,
        status: TableStatus.cleaning,
      ),
      CafeTable(
        id: 'B1', label: 'B1', seats: 1, zone: TableZone.bar,
        status: TableStatus.available,
      ),
      CafeTable(
        id: 'B2', label: 'B2', seats: 2, zone: TableZone.bar,
        status: TableStatus.occupied, guestName: 'Fajar', guestSize: 1,
        seatedAtMinute: 13 * 60 + 30, estimatedDuration: 40,
        note: 'Manual brew V60', orderTotal: 48000,
      ),
      CafeTable(
        id: 'B3', label: 'B3', seats: 2, zone: TableZone.bar,
        status: TableStatus.reserved, guestName: 'Salsa', guestSize: 2,
        reservedForTime: '14:15', note: 'Reservasi via WA',
      ),
    ];

    _queue = const [
      QueueGuest(
        id: 'G-1', ticketNumber: 'Q-01', name: 'Raka Pratama', partySize: 4,
        preferredZone: TableZone.indoor, priority: QueuePriority.vip,
        joinedAtMinute: 13 * 60 + 46, note: 'Bawa laptop, butuh colokan',
      ),
      QueueGuest(
        id: 'G-2', ticketNumber: 'Q-02', name: 'Mira & Andi', partySize: 2,
        preferredZone: TableZone.outdoor, priority: QueuePriority.regular,
        joinedAtMinute: 13 * 60 + 49, note: 'Area santai sore',
      ),
      QueueGuest(
        id: 'G-3', ticketNumber: 'Q-03', name: 'Bima Sakti', partySize: 1,
        preferredZone: TableZone.bar, priority: QueuePriority.regular,
        joinedAtMinute: 13 * 60 + 53, note: 'Ngopi cepat sebelum kelas',
      ),
      QueueGuest(
        id: 'G-4', ticketNumber: 'Q-04', name: 'Larasati Group', partySize: 5,
        preferredZone: null, priority: QueuePriority.vip,
        joinedAtMinute: 13 * 60 + 55, note: 'Kumpul tugas akhir',
      ),
      QueueGuest(
        id: 'G-5', ticketNumber: 'Q-05', name: 'Eko Wijaya', partySize: 3,
        preferredZone: TableZone.indoor, priority: QueuePriority.regular,
        joinedAtMinute: 13 * 60 + 57,
      ),
    ];

    _history = const [
      CompletedVisit(
        id: 'V-4', tableLabel: 'A3', zone: TableZone.indoor,
        guestName: 'Rina Putri', partySize: 3, durationMinutes: 48,
        billAmount: 134000, completedAtMinute: 13 * 60 + 50,
      ),
      CompletedVisit(
        id: 'V-3', tableLabel: 'T1', zone: TableZone.outdoor,
        guestName: 'Dimas & Ayu', partySize: 2, durationMinutes: 36,
        billAmount: 92000, completedAtMinute: 13 * 60 + 38,
      ),
      CompletedVisit(
        id: 'V-2', tableLabel: 'B1', zone: TableZone.bar,
        guestName: 'Bagus', partySize: 1, durationMinutes: 25,
        billAmount: 42000, completedAtMinute: 13 * 60 + 20,
      ),
      CompletedVisit(
        id: 'V-1', tableLabel: 'A4', zone: TableZone.indoor,
        guestName: 'Kel. Santoso', partySize: 5, durationMinutes: 64,
        billAmount: 256000, completedAtMinute: 13 * 60 + 5,
      ),
    ];
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }
}

class CafeScope extends InheritedNotifier<CafeController> {
  const CafeScope({
    super.key,
    required CafeController controller,
    required super.child,
  }) : super(notifier: controller);

  static CafeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CafeScope>();
    assert(scope != null, 'CafeScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }

  static CafeController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CafeScope>();
    assert(scope != null, 'CafeScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}

// ============================================================================
// 5. CUSTOM VECTOR ARTWORK (Brand Logo, Top-Down Furniture, Blueprint, Gauges)
// ============================================================================

/// Logo geometris MejaAntre: denah meja bundar + aksen uap kopi arsitektural.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size, required this.accent, required this.ink});

  final double size;
  final Color accent;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BrandMarkPainter(accent: accent, ink: ink),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.accent, required this.ink});
  final Color accent;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(bgRect, Paint()..color = accent);

    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round;

    // 2 kursi atas & bawah arsitektural
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.29), width: w * 0.28, height: h * 0.16),
      math.pi,
      math.pi,
      false,
      stroke,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.71), width: w * 0.28, height: h * 0.16),
      0,
      math.pi,
      false,
      stroke,
    );

    // Permukaan meja rounded-square + titik cangkir di tengah
    final tableRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: w * 0.52, height: h * 0.28),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(tableRect, Paint()..color = Colors.white.withValues(alpha: 0.96));
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.068,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter old) =>
      old.accent != accent || old.ink != ink;
}

/// Ilustrasi top-down meja kafe bergaya Skandinavia:
/// - Permukaan meja beraksen kayu hangat + bayangan lembut
/// - Kursi dengan sandaran melengkung asli (bukan sekadar titik bulat)
/// - Properti kontekstual (cangkir kopi saat Terisi, kartu reservasi, hatch bersih)
/// - Ring progres durasi makan melingkar di sekeliling meja
class _FurnitureTableGraphic extends StatelessWidget {
  const _FurnitureTableGraphic({
    required this.table,
    required this.simMinutes,
    required this.isHighlighted,
    required this.palette,
  });

  final CafeTable table;
  final int simMinutes;
  final bool isHighlighted;
  final CafePalette palette;

  @override
  Widget build(BuildContext context) {
    final style = palette.styleFor(table.status);
    final accentColor = isHighlighted ? palette.vipFg : style.fg;
    final tintColor = isHighlighted ? palette.vipSoft : style.soft;
    final progress = table.progressRatio(simMinutes);
    final overtime = table.isOvertime(simMinutes);

    return TweenAnimationBuilder<double>(
      duration: motionDuration(context, 420),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(end: progress),
      builder: (context, animatedProgress, _) {
        return SizedBox(
          height: 82,
          width: double.infinity,
          child: CustomPaint(
            painter: _TopDownTablePainter(
              seats: table.seats,
              occupiedSeats: table.guestSize,
              status: table.status,
              zone: table.zone,
              accent: accentColor,
              tint: tintColor,
              woodTop: palette.woodTop,
              woodEdge: palette.woodEdge,
              border: palette.borderStrong,
              progress: animatedProgress,
              overtime: overtime,
              isHighlighted: isHighlighted,
              isDark: palette.isDark,
            ),
          ),
        );
      },
    );
  }
}

class _TopDownTablePainter extends CustomPainter {
  const _TopDownTablePainter({
    required this.seats,
    required this.occupiedSeats,
    required this.status,
    required this.zone,
    required this.accent,
    required this.tint,
    required this.woodTop,
    required this.woodEdge,
    required this.border,
    required this.progress,
    required this.overtime,
    required this.isHighlighted,
    required this.isDark,
  });

  final int seats;
  final int occupiedSeats;
  final TableStatus status;
  final TableZone zone;
  final Color accent;
  final Color tint;
  final Color woodTop;
  final Color woodEdge;
  final Color border;
  final double progress;
  final bool overtime;
  final bool isHighlighted;
  final bool isDark;

  void _drawChair(
    Canvas canvas,
    Offset center,
    double angleRad,
    bool filled,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);

    final seatRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 15, height: 10),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(
      seatRect,
      Paint()..color = filled ? accent.withValues(alpha: 0.92) : tint,
    );
    canvas.drawRRect(
      seatRect,
      Paint()
        ..color = filled ? accent : accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Sandaran kursi melengkung di bagian belakang (top = -y)
    final backPaint = Paint()
      ..color = filled ? accent : accent.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -5.5), width: 16, height: 7),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      backPaint,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final isRound = seats <= 2;
    final isWide = seats >= 5;
    final tw = isWide ? 94.0 : (seats == 4 ? 66.0 : (seats == 2 ? 46.0 : 38.0));
    final th = isWide ? 36.0 : (seats == 4 ? 38.0 : (seats == 2 ? 42.0 : 38.0));

    final tableCenter = Offset(cx, cy);
    final tableRect = Rect.fromCenter(center: tableCenter, width: tw, height: th);
    final radius = isRound ? math.max(tw, th) : 11.0;
    final rrect = RRect.fromRectAndRadius(tableRect, Radius.circular(radius));

    // Gambar kursi sesuai layout arsitektural
    final chairPositions = <(Offset, double)>[];
    if (seats == 1) {
      chairPositions.add((Offset(cx, cy + th / 2 + 12), math.pi));
    } else if (seats == 2) {
      chairPositions.add((Offset(cx, cy - th / 2 - 12), 0));
      chairPositions.add((Offset(cx, cy + th / 2 + 12), math.pi));
    } else if (seats == 4) {
      chairPositions.add((Offset(cx - 17, cy - th / 2 - 11), 0));
      chairPositions.add((Offset(cx + 17, cy - th / 2 - 11), 0));
      chairPositions.add((Offset(cx - 17, cy + th / 2 + 11), math.pi));
      chairPositions.add((Offset(cx + 17, cy + th / 2 + 11), math.pi));
    } else {
      // 6 kursi
      for (final dx in const [-28.0, 0.0, 28.0]) {
        chairPositions.add((Offset(cx + dx, cy - th / 2 - 11), 0));
        chairPositions.add((Offset(cx + dx, cy + th / 2 + 11), math.pi));
      }
    }

    for (var i = 0; i < chairPositions.length; i++) {
      final (pos, angle) = chairPositions[i];
      _drawChair(canvas, pos, angle, i < occupiedSeats);
    }

    // Bayangan meja lembut
    canvas.drawRRect(
      rrect.shift(const Offset(0, 3)),
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Permukaan meja (hangat kayu untuk kosong/terisi, tinted untuk status lain)
    final surfaceFill = status == TableStatus.available
        ? woodTop
        : (status == TableStatus.occupied ? woodTop : tint);
    canvas.drawRRect(rrect, Paint()..color = surfaceFill);

    // Subtle sheen highlight di tepi atas meja
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      Rect.fromLTWH(tableRect.left, tableRect.top, tw, th * 0.28),
      Paint()..color = Colors.white.withValues(alpha: isDark ? 0.05 : 0.32),
    );

    // Hatch diagonal lembut untuk status Bersih-bersih
    if (status == TableStatus.cleaning) {
      final hatch = Paint()
        ..color = accent.withValues(alpha: 0.22)
        ..strokeWidth = 1.4;
      for (var x = tableRect.left - th; x < tableRect.right + th; x += 9) {
        canvas.drawLine(
          Offset(x, tableRect.bottom),
          Offset(x + th, tableRect.top),
          hatch,
        );
      }
    }
    canvas.restore();

    // Garis tepi meja
    final edgeColor = isHighlighted
        ? accent
        : (status == TableStatus.available ? woodEdge : accent.withValues(alpha: 0.72));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = edgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 2.2 : 1.5,
    );

    // Properti di atas meja sesuai status
    if (status == TableStatus.occupied) {
      final cupCount = occupiedSeats.clamp(1, isWide ? 4 : (seats == 4 ? 3 : 2));
      final startX = cx - (cupCount - 1) * 11.0 / 2;
      for (var i = 0; i < cupCount; i++) {
        final cupPos = Offset(startX + i * 11.0, cy - 1);
        canvas.drawCircle(cupPos, 4.2, Paint()..color = Colors.white.withValues(alpha: isDark ? 0.85 : 0.95));
        canvas.drawCircle(cupPos, 2.2, Paint()..color = const Color(0xFF5D341B));
      }
      // Bar progres tipis di tepi bawah permukaan meja
      final barW = (tw - 16).clamp(16.0, 90.0);
      final barRect = Rect.fromLTWH(cx - barW / 2, tableRect.bottom - 6, barW, 2.8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(2)),
        Paint()..color = accent.withValues(alpha: 0.2),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barRect.left, barRect.top, barW * progress.clamp(0.08, 1.0), 2.8),
          const Radius.circular(2),
        ),
        Paint()..color = overtime ? const Color(0xFFDC2626) : accent,
      );
    } else if (status == TableStatus.reserved) {
      // Kartu tenda "Reserved" kecil di tengah meja
      final cardPath = Path()
        ..moveTo(cx - 8, cy + 5)
        ..lineTo(cx, cy - 7)
        ..lineTo(cx + 8, cy + 5)
        ..close();
      canvas.drawPath(cardPath, Paint()..color = accent.withValues(alpha: 0.18));
      canvas.drawPath(
        cardPath,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else {
      // Angka kapasitas bersih di tengah meja kosong / cleaning
      final tp = TextPainter(
        text: TextSpan(
          text: '$seats',
          style: TextStyle(
            color: status == TableStatus.available
                ? (isDark ? const Color(0xFFE7DACB) : const Color(0xFF5C3E25))
                : accent,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFeatures: tabularNums,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
    }

    // Jika zona Bar Kopi & 1 kursi, tambahkan garis counter lengkung di atas
    if (zone == TableZone.bar && seats == 1) {
      final counterPaint = Paint()
        ..color = woodEdge.withValues(alpha: 0.7)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(cx - 32, tableRect.top - 7),
        Offset(cx + 32, tableRect.top - 7),
        counterPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TopDownTablePainter old) =>
      old.seats != seats ||
      old.occupiedSeats != occupiedSeats ||
      old.status != status ||
      old.progress != progress ||
      old.overtime != overtime ||
      old.isHighlighted != isHighlighted ||
      old.accent != accent ||
      old.isDark != isDark;
}

/// Latar belakang blueprint arsitektural halus untuk ruang zona denah kafe.
class _ZoneBlueprintPainter extends CustomPainter {
  const _ZoneBlueprintPainter({
    required this.zone,
    required this.dotColor,
    required this.accentColor,
  });

  final TableZone zone;
  final Color dotColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = dotColor;
    for (var y = 16.0; y < size.height; y += 22) {
      for (var x = 16.0; x < size.width; x += 22) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    final decorPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    if (zone == TableZone.outdoor) {
      // Aksen daun tanaman sudut di area Teras
      canvas.save();
      canvas.translate(size.width - 24, 18);
      for (var i = 0; i < 4; i++) {
        canvas.save();
        canvas.rotate(i * math.pi / 2 + 0.4);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(7, 0), width: 12, height: 5.5),
          decorPaint,
        );
        canvas.restore();
      }
      canvas.restore();
    } else if (zone == TableZone.bar) {
      // Garis counter melengkung di sisi atas Bar Kopi
      final path = Path()
        ..moveTo(20, 6)
        ..quadraticBezierTo(size.width / 2, 16, size.width - 20, 6);
      canvas.drawPath(path, decorPaint);
    } else {
      // Garis jendela kaca arsitektural di sisi atas Indoor AC
      for (var x = 24.0; x < size.width - 40; x += 48) {
        canvas.drawLine(Offset(x, 3), Offset(x + 28, 3), decorPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ZoneBlueprintPainter old) =>
      old.zone != zone || old.dotColor != dotColor || old.accentColor != accentColor;
}

/// Donut gauge animasi untuk persentase okupansi utama & distribusi status.
class _RadialGaugePainter extends CustomPainter {
  const _RadialGaugePainter({
    required this.value,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, track);
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value.clamp(0.0, 1.0),
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter old) =>
      old.value != value || old.color != color || old.trackColor != trackColor;
}

/// Donut chart multi-segmen untuk Distribusi Status Meja di tab Statistik.
class _MultiSegmentDonutPainter extends CustomPainter {
  const _MultiSegmentDonutPainter({
    required this.segments,
    required this.trackColor,
    required this.strokeWidth,
  });

  final List<({double ratio, Color color})> segments;
  final Color trackColor;
  static const double _gap = 0.045;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final activeCount = segments.where((s) => s.ratio > 0).length;
    var startAngle = -math.pi / 2;
    for (final seg in segments) {
      if (seg.ratio <= 0) continue;
      final fullSweep = 2 * math.pi * seg.ratio;
      final gap = activeCount > 1 ? math.min(_gap, fullSweep * 0.2) : 0.0;
      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        math.max(0.02, fullSweep - gap),
        false,
        Paint()
          ..color = seg.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _MultiSegmentDonutPainter old) =>
      old.segments != segments || old.trackColor != trackColor;
}

// ============================================================================
// 6. KOMPONEN ANIMASI HALUS (Reduced-Motion Safe + RepaintBoundary)
// ============================================================================

/// Titik status berdenyut halus (untuk indikator Auto-Simulasi / Siap Duduk).
class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color, this.size = 8, this.active = true});

  final Color color;
  final double size;
  final bool active;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _PulsingDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shouldRun = widget.active && !disabled;
    if (shouldRun && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!shouldRun && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size * 2.2,
        height: widget.size * 2.2,
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.active && !disabled)
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final scale = 1.0 + _ctrl.value * 1.15;
                    final alpha = (1.0 - _ctrl.value) * 0.45;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: widget.size,
                        height: widget.size,
                        decoration: BoxDecoration(
                          color: widget.color.withValues(alpha: alpha),
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Efek masuk halus (fade + slide naik ringan) dengan stagger opsional.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.child, this.delayMs = 0});

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    final total = motionDuration(context, 360 + delayMs);
    if (total == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      duration: total,
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, t, c) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}

/// Angka KPI yang bergerak mulus (tabular figures, zero layout jitter).
class _AnimatedNumberText extends StatelessWidget {
  const _AnimatedNumberText({
    required this.value,
    required this.formatter,
    required this.style,
  });

  final num value;
  final String Function(num v) formatter;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: motionDuration(context, 380),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(end: value.toDouble()),
      builder: (context, v, _) {
        return Text(
          formatter(v),
          style: style.copyWith(fontFeatures: tabularNums),
        );
      },
    );
  }
}

// ============================================================================
// 7. ROOT APP & RESPONSIVE 3-PANE HOSPITALITY SHELL
// ============================================================================

class MejaAntreApp extends StatefulWidget {
  const MejaAntreApp({super.key});

  @override
  State<MejaAntreApp> createState() => _MejaAntreAppState();
}

class _MejaAntreAppState extends State<MejaAntreApp> {
  late final CafeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CafeController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CafeScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'MejaAntre',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.themeMode,
            theme: buildCafeTheme(Brightness.light),
            darkTheme: buildCafeTheme(Brightness.dark),
            home: const CafeAdaptiveShell(),
          );
        },
      ),
    );
  }
}

void showActionSnackBar(
  BuildContext context,
  String message, {
  bool offerUndo = true,
}) {
  final controller = CafeScope.read(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 3),
      action: offerUndo && controller.canUndo
          ? SnackBarAction(
              label: 'Urungkan',
              onPressed: controller.undo,
            )
          : null,
    ),
  );
}

class CafeAdaptiveShell extends StatelessWidget {
  const CafeAdaptiveShell({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final palette = CafePalette.of(context);
    final metrics = controller.metrics;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 1060;
        final isTablet = width >= 720 && width < 1060;

        if (isDesktop) {
          // 3-Pane Hospitality Command Center (mengisi seluruh layar tanpa ruang kosong!)
          final showInspector = controller.selectedTab != 2;
          return Scaffold(
            backgroundColor: palette.canvasBg,
            body: Row(
              children: [
                _DesktopSidebar(
                  controller: controller,
                  palette: palette,
                  metrics: metrics,
                ),
                VerticalDivider(width: 1, color: palette.border),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: motionDuration(context, 240),
                    switchInCurve: Curves.easeOutCubic,
                    child: KeyedSubtree(
                      key: ValueKey('desk-tab-${controller.selectedTab}'),
                      child: controller.selectedTab == 0
                          ? const _DenahWorkspace(isDesktop: true)
                          : (controller.selectedTab == 1
                              ? const _AntreanWorkspace(isDesktop: true)
                              : const _StatistikWorkspace(isDesktop: true)),
                    ),
                  ),
                ),
                if (showInspector) ...[
                  VerticalDivider(width: 1, color: palette.border),
                  SizedBox(
                    width: width >= 1360 ? 356 : 320,
                    child: const _DesktopInspectorPanel(),
                  ),
                ],
              ],
            ),
          );
        }

        if (isTablet) {
          return Scaffold(
            backgroundColor: palette.canvasBg,
            body: Row(
              children: [
                _TabletRail(
                  controller: controller,
                  palette: palette,
                  metrics: metrics,
                ),
                VerticalDivider(width: 1, color: palette.border),
                Expanded(
                  child: SafeArea(
                    child: AnimatedSwitcher(
                      duration: motionDuration(context, 220),
                      child: KeyedSubtree(
                        key: ValueKey('tab-tab-${controller.selectedTab}'),
                        child: controller.selectedTab == 0
                            ? const _DenahWorkspace(isDesktop: false)
                            : (controller.selectedTab == 1
                                ? const _AntreanWorkspace(isDesktop: false)
                                : const _StatistikWorkspace(isDesktop: false)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: _buildMobileFab(context, controller, palette),
          );
        }

        // Mobile (< 720px): native mobile ergonomics + crisp bottom NavigationBar
        return Scaffold(
          backgroundColor: palette.canvasBg,
          appBar: _buildMobileAppBar(context, controller, palette),
          body: SafeArea(
            top: false,
            child: AnimatedSwitcher(
              duration: motionDuration(context, 220),
              child: KeyedSubtree(
                key: ValueKey('mob-tab-${controller.selectedTab}'),
                child: controller.selectedTab == 0
                    ? const _DenahWorkspace(isDesktop: false)
                    : (controller.selectedTab == 1
                        ? const _AntreanWorkspace(isDesktop: false)
                        : const _StatistikWorkspace(isDesktop: false)),
              ),
            ),
          ),
          floatingActionButton: _buildMobileFab(context, controller, palette),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: NavigationBar(
              selectedIndex: controller.selectedTab,
              onDestinationSelected: controller.setTab,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'Denah',
                ),
                NavigationDestination(
                  icon: Badge.count(
                    count: metrics.waitingGroups,
                    isLabelVisible: metrics.waitingGroups > 0,
                    backgroundColor: palette.occupiedFg,
                    textColor: Colors.white,
                    child: const Icon(Icons.people_outline_rounded),
                  ),
                  selectedIcon: Badge.count(
                    count: metrics.waitingGroups,
                    isLabelVisible: metrics.waitingGroups > 0,
                    backgroundColor: palette.occupiedFg,
                    textColor: Colors.white,
                    child: const Icon(Icons.people_rounded),
                  ),
                  label: 'Antrean',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Statistik',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildMobileAppBar(
    BuildContext context,
    CafeController controller,
    CafePalette palette,
  ) {
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: palette.border),
      ),
      title: Row(
        children: [
          _BrandMark(size: 36, accent: palette.accent, ink: palette.ink),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'MejaAntre',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: palette.ink,
                  ),
                ),
                Row(
                  children: [
                    _PulsingDot(
                      color: controller.autoSimRunning
                          ? palette.availableFg
                          : palette.inkFaint,
                      size: 6,
                      active: controller.autoSimRunning,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        'Kopi & Ruang · ${formatSimClock(controller.simMinutes)}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: palette.inkMuted,
                          fontFeatures: tabularNums,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Urungkan (Undo)',
          onPressed: controller.canUndo
              ? () {
                  if (controller.undo()) {
                    showActionSnackBar(
                      context,
                      'Aksi terakhir diurungkan.',
                      offerUndo: false,
                    );
                  }
                }
              : null,
          icon: const Icon(Icons.undo_rounded, size: 21),
        ),
        IconButton(
          tooltip: 'Ulangi (Redo)',
          onPressed: controller.canRedo
              ? () {
                  if (controller.redo()) {
                    showActionSnackBar(
                      context,
                      'Aksi diulangi kembali.',
                      offerUndo: false,
                    );
                  }
                }
              : null,
          icon: const Icon(Icons.redo_rounded, size: 21),
        ),
        IconButton(
          tooltip: palette.isDark
              ? 'Ganti ke Tema Terang'
              : 'Ganti ke Tema Gelap',
          onPressed: controller.toggleThemeMode,
          icon: Icon(
            palette.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            size: 21,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget? _buildMobileFab(
    BuildContext context,
    CafeController controller,
    CafePalette palette,
  ) {
    final autoCandidate = controller.nextAutoAssignCandidate();
    if (controller.selectedTab == 0) {
      if (controller.activeGuestToSeat != null) {
        return FloatingActionButton.extended(
          onPressed: controller.cancelSeatingMode,
          backgroundColor: palette.surface,
          foregroundColor: palette.ink,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.borderStrong),
          ),
          icon: const Icon(Icons.close_rounded, size: 19),
          label: const Text('Batal Pilih'),
        );
      }
      if (autoCandidate != null) {
        return FloatingActionButton.extended(
          onPressed: () {
            final res = controller.autoAssignNextGuest();
            if (res != null) {
              showActionSnackBar(
                context,
                '${res.guest.name} ditempatkan di Meja ${res.table.label}.',
              );
            }
          },
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          icon: const Icon(Icons.bolt_rounded, size: 19),
          label: Text('Duduk Otomatis · ${autoCandidate.match.table.label}'),
        );
      }
      return FloatingActionButton.extended(
        onPressed: () => showAddQueueSheet(context),
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
        label: const Text('Tambah Antrean'),
      );
    }

    if (controller.selectedTab == 1) {
      return FloatingActionButton.extended(
        onPressed: () => showAddQueueSheet(context),
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
        label: const Text('Tambah Antrean'),
      );
    }
    return null;
  }
}

// ============================================================================
// 8. DESKTOP SIDEBAR & TABLET RAIL
// ============================================================================

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.controller,
    required this.palette,
    required this.metrics,
  });

  final CafeController controller;
  final CafePalette palette;
  final CafeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 232,
      color: palette.railBg,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand header
          Row(
            children: [
              _BrandMark(size: 38, accent: palette.accent, ink: palette.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MejaAntre',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: palette.ink,
                      ),
                    ),
                    Text(
                      'Kopi & Ruang POS',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Live Clock & Shift Status Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _PulsingDot(
                      color: controller.autoSimRunning
                          ? palette.availableFg
                          : palette.accent,
                      size: 7,
                      active: controller.autoSimRunning,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        controller.autoSimRunning
                            ? 'SIMULASI AKTIF'
                            : 'JAM SIMULASI',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: palette.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  formatSimClock(controller.simMinutes),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: palette.ink,
                    fontFeatures: tabularNums,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _CompactToolBtn(
                        label: controller.autoSimRunning ? 'Pause' : 'Play',
                        icon: controller.autoSimRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        highlighted: controller.autoSimRunning,
                        onTap: controller.toggleAutoSimulation,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _CompactToolBtn(
                        label: '+10m',
                        icon: Icons.fast_forward_rounded,
                        onTap: () {
                          controller.advanceSimulationMinutes(10);
                          showActionSnackBar(
                            context,
                            'Waktu maju +10 menit (${formatSimClock(controller.simMinutes)}).',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 8),
            child: Text(
              'RUANG KERJA',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: palette.inkFaint,
              ),
            ),
          ),
          _SidebarNavItem(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            label: 'Denah Ruang',
            selected: controller.selectedTab == 0,
            trailingText: '${metrics.availableCount} ksg',
            onTap: () => controller.setTab(0),
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            icon: Icons.people_outline_rounded,
            selectedIcon: Icons.people_rounded,
            label: 'Antrean Tamu',
            selected: controller.selectedTab == 1,
            badgeCount: metrics.waitingGroups,
            onTap: () => controller.setTab(1),
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            label: 'Statistik',
            selected: controller.selectedTab == 2,
            onTap: () => controller.setTab(2),
          ),

          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 8),
            child: Text(
              'ZONA (MEJA TERISI)',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.9,
                color: palette.inkFaint,
              ),
            ),
          ),
          for (final zone in TableZone.values) ...[
            Builder(
              builder: (context) {
                final st = metrics.zoneOccupancy[zone]!;
                final selected = controller.zoneFilter == zone &&
                    controller.selectedTab == 0;
                return _ZoneQuickRow(
                  label: zone.label,
                  detail: '${st.occupied}/${st.total}',
                  rate: st.rate,
                  selected: selected,
                  onTap: () {
                    controller.setTab(0);
                    controller.setZoneFilter(zone);
                  },
                );
              },
            ),
            const SizedBox(height: 4),
          ],

          const Spacer(),
          Divider(color: palette.border),
          const SizedBox(height: 10),

          // Riwayat Undo/Redo + Theme toggle
          Row(
            children: [
              Expanded(
                child: _CompactToolBtn(
                  label: 'Undo',
                  icon: Icons.undo_rounded,
                  enabled: controller.canUndo,
                  onTap: () {
                    if (controller.undo()) {
                      showActionSnackBar(
                        context,
                        'Aksi terakhir diurungkan.',
                        offerUndo: false,
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _CompactToolBtn(
                  label: 'Redo',
                  icon: Icons.redo_rounded,
                  enabled: controller.canRedo,
                  onTap: () {
                    if (controller.redo()) {
                      showActionSnackBar(
                        context,
                        'Aksi diulangi.',
                        offerUndo: false,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: _CompactToolBtn(
              label: palette.isDark ? 'Mode Terang' : 'Mode Gelap',
              icon: palette.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              onTap: controller.toggleThemeMode,
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatefulWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.trailingText,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final String? trailingText;

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: motionDuration(context, 160),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: widget.selected
                ? p.surface
                : (_hovered ? p.surface.withValues(alpha: 0.55) : Colors.transparent),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: widget.selected ? p.border : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                widget.selected ? widget.selectedIcon : widget.icon,
                size: 19,
                color: widget.selected ? p.accent : p.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
                    color: widget.selected ? p.ink : p.inkMuted,
                  ),
                ),
              ),
              if (widget.badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: p.occupiedFg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${widget.badgeCount}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFeatures: tabularNums,
                    ),
                  ),
                )
              else if (widget.trailingText != null)
                Text(
                  widget.trailingText!,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: p.inkFaint,
                    fontFeatures: tabularNums,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneQuickRow extends StatelessWidget {
  const _ZoneQuickRow({
    required this.label,
    required this.detail,
    required this.rate,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final double rate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Material(
      color: selected ? p.accentSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? p.accent : p.inkMuted,
                      ),
                    ),
                  ),
                  Text(
                    detail,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: p.inkMuted,
                      fontFeatures: tabularNums,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 4,
                  child: LinearProgressIndicator(
                    value: rate,
                    backgroundColor: p.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      rate >= 0.8 ? p.occupiedFg : p.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactToolBtn extends StatelessWidget {
  const _CompactToolBtn({
    required this.label,
    required this.icon,
    required this.onTap,
    this.enabled = true,
    this.highlighted = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final bg = highlighted ? p.availableSoft : p.surface;
    final fg = !enabled
        ? p.inkFaint.withValues(alpha: 0.45)
        : (highlighted ? p.availableFg : p.ink);
    final bd = highlighted ? p.availableLine : p.border;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: bd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabletRail extends StatelessWidget {
  const _TabletRail({
    required this.controller,
    required this.palette,
    required this.metrics,
  });

  final CafeController controller;
  final CafePalette palette;
  final CafeMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      color: palette.railBg,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          _BrandMark(size: 38, accent: palette.accent, ink: palette.ink),
          const SizedBox(height: 20),
          Expanded(
            child: NavigationRail(
              backgroundColor: Colors.transparent,
              selectedIndex: controller.selectedTab,
              onDestinationSelected: controller.setTab,
              labelType: NavigationRailLabelType.all,
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: Text('Denah'),
                ),
                NavigationRailDestination(
                  icon: Badge.count(
                    count: metrics.waitingGroups,
                    isLabelVisible: metrics.waitingGroups > 0,
                    backgroundColor: palette.occupiedFg,
                    textColor: Colors.white,
                    child: const Icon(Icons.people_outline_rounded),
                  ),
                  selectedIcon: Badge.count(
                    count: metrics.waitingGroups,
                    isLabelVisible: metrics.waitingGroups > 0,
                    backgroundColor: palette.occupiedFg,
                    textColor: Colors.white,
                    child: const Icon(Icons.people_rounded),
                  ),
                  label: const Text('Antrean'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: Text('Statistik'),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Urungkan',
            onPressed: controller.canUndo ? controller.undo : null,
            icon: const Icon(Icons.undo_rounded, size: 20),
          ),
          IconButton(
            tooltip: 'Ubah Tema',
            onPressed: controller.toggleThemeMode,
            icon: Icon(
              palette.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. DESKTOP RIGHT INSPECTOR PANEL (Detail Meja / Live Antrean)
// ============================================================================

class _DesktopInspectorPanel extends StatelessWidget {
  const _DesktopInspectorPanel();

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final palette = CafePalette.of(context);
    final selectedTable = controller.selectedTable;

    return Container(
      color: palette.surface,
      child: AnimatedSwitcher(
        duration: motionDuration(context, 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ColoredBox(color: palette.surface, child: child),
          );
        },
        child: selectedTable != null && controller.selectedTab == 0
            ? _InspectorTableDetail(
                key: ValueKey('insp-${selectedTable.id}-${selectedTable.status.name}'),
                tableId: selectedTable.id,
              )
            : const _InspectorLiveQueue(key: ValueKey('insp-queue')),
      ),
    );
  }
}

class _InspectorLiveQueue extends StatelessWidget {
  const _InspectorLiveQueue({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final palette = CafePalette.of(context);
    final queue = controller.prioritizedQueue;
    final candidate = controller.nextAutoAssignCandidate();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrean Langsung',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${queue.length} grup menunggu · est. ~${controller.metrics.averageWaitMinutes} mnt',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.inkMuted,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showAddQueueSheet(context),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Tamu', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
        ),
        Divider(color: palette.border),

        // Rekomendasi Pintar
        if (candidate != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.availableSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.availableLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _PulsingDot(color: palette.availableFg, size: 7),
                      const SizedBox(width: 4),
                      Text(
                        'REKOMENDASI TERBAIK',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: palette.availableFg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${candidate.guest.name} (${candidate.guest.partySize} org) → Meja ${candidate.match.table.label}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final res = controller.autoAssignNextGuest();
                        if (res != null) {
                          showActionSnackBar(
                            context,
                            '${res.guest.name} ditempatkan di Meja ${res.table.label}.',
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.availableFg,
                        foregroundColor:
                            palette.isDark ? palette.canvasBg : Colors.white,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text('Dudukkan di ${candidate.match.table.label}'),
                    ),
                  ),
                ],
              ),
            ),
          ),

        Expanded(
          child: queue.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Tidak ada antrean aktif saat ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.inkMuted, fontSize: 13),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                  itemCount: queue.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final guest = queue[i];
                    final match = controller.bestTableFor(guest);
                    final wait = controller.estimateWaitMinutesFor(guest);
                    final isVip = guest.priority == QueuePriority.vip;
                    final activePick = controller.activeGuestIdToSeat == guest.id;

                    return Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: activePick ? palette.vipSoft : palette.surfaceSubtle,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: activePick
                              ? palette.vipFg
                              : (isVip ? palette.vipLine : palette.border),
                          width: activePick ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                guest.ticketNumber,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: isVip ? palette.vipFg : pInkMuted(palette),
                                  fontFeatures: tabularNums,
                                ),
                              ),
                              if (isVip) ...[
                                const SizedBox(width: 6),
                                Icon(Icons.star_rounded, size: 13, color: palette.vipFg),
                              ],
                              const Spacer(),
                              Text(
                                match != null ? 'Siap · ${match.table.label}' : '~$wait mnt',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: match != null
                                      ? palette.availableFg
                                      : palette.cleaningFg,
                                  fontFeatures: tabularNums,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            guest.name,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${guest.partySize} org · ${guest.preferredZone?.label ?? 'Bebas'} · Tunggu ${guest.waitingMinutes(controller.simMinutes)} mnt',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: palette.inkMuted,
                              fontFeatures: tabularNums,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (match != null) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      if (controller.seatGuestAtTable(
                                        guest.id,
                                        match.table.id,
                                      )) {
                                        showActionSnackBar(
                                          context,
                                          '${guest.name} duduk di Meja ${match.table.label}.',
                                        );
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 34),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      foregroundColor: palette.availableFg,
                                      side: BorderSide(color: palette.availableLine),
                                    ),
                                    child: Text(
                                      'Duduk ${match.table.label}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => activePick
                                      ? controller.cancelSeatingMode()
                                      : controller.startSeatingMode(guest.id),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 34),
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                  ),
                                  child: Text(
                                    activePick ? 'Batal' : 'Pilih Meja',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Divider(color: palette.border),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            'Tip: Klik meja mana pun di denah untuk membuka inspektor & aksi cepat di panel ini.',
            style: TextStyle(fontSize: 11.5, color: palette.inkFaint, height: 1.4),
          ),
        ),
      ],
    );
  }

  Color pInkMuted(CafePalette palette) => palette.inkMuted;
}

class _InspectorTableDetail extends StatelessWidget {
  const _InspectorTableDetail({super.key, required this.tableId});

  final String tableId;

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final palette = CafePalette.of(context);
    final table = controller.tables.firstWhere(
      (t) => t.id == tableId,
      orElse: () => controller.tables.first,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inspektor Meja ${table.label}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${table.zone.label} · ${table.seats} kursi',
                      style: TextStyle(fontSize: 12, color: palette.inkMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Kembali ke Antrean',
                onPressed: () => controller.selectTable(null),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
        ),
        Divider(color: palette.border),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _TableActionContent(
              tableId: table.id,
              closeOnDone: false,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 10. TAB DENAH (Workspace + Architectural Floorplan Rooms)
// ============================================================================

class _DenahWorkspace extends StatelessWidget {
  const _DenahWorkspace({required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final palette = CafePalette.of(context);
    final metrics = controller.metrics;
    final activeGuest = controller.activeGuestToSeat;
    final autoCandidate = controller.nextAutoAssignCandidate();
    final pad = isDesktop ? 28.0 : 16.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, isDesktop ? 24 : 16, pad, isDesktop ? 32 : 96),
      children: [
        // Header Desktop dengan 1 Primary CTA jelas
        if (isDesktop) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Denah Meja',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Tata letak ruang langsung · ${metrics.totalTables} meja di 3 zona · ${metrics.totalSeats} kursi',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: palette.inkMuted,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              if (metrics.cleaningCount > 0) ...[
                OutlinedButton.icon(
                  onPressed: () {
                    final n = controller.cleanAllTables();
                    if (n > 0) {
                      showActionSnackBar(
                        context,
                        '$n meja selesai dibersihkan dan kembali kosong.',
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome_outlined, size: 17),
                  label: Text('Bersihkan (${metrics.cleaningCount})'),
                ),
                const SizedBox(width: 10),
              ],
              if (autoCandidate != null)
                FilledButton.icon(
                  onPressed: () {
                    final res = controller.autoAssignNextGuest();
                    if (res != null) {
                      showActionSnackBar(
                        context,
                        '${res.guest.name} ditempatkan di Meja ${res.table.label}.',
                      );
                    }
                  },
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text('Duduk Otomatis · ${autoCandidate.match.table.label}'),
                )
              else
                FilledButton.icon(
                  onPressed: () => showAddQueueSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah Antrean'),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        // Editorial Unified KPI Strip (tanpa kotak-kotak pelangi!)
        _FadeSlideIn(
          child: _EditorialKpiStrip(
            metrics: metrics,
            simMinutes: controller.simMinutes,
            autoSimRunning: controller.autoSimRunning,
            showClockControls: !isDesktop,
            onAdvance10: () {
              controller.advanceSimulationMinutes(10);
              showActionSnackBar(
                context,
                'Waktu maju +10 menit (${formatSimClock(controller.simMinutes)}).',
              );
            },
            onToggleAuto: controller.toggleAutoSimulation,
          ),
        ),
        const SizedBox(height: 18),

        // Banner Mode Pilih Meja (animated reveal)
        AnimatedSize(
          duration: motionDuration(context, 240),
          curve: Curves.easeOutCubic,
          child: activeGuest == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _SeatingBanner(
                    guest: activeGuest,
                    eligibleCount: controller.tables
                        .where((t) => controller.isTableEligibleFor(t, activeGuest))
                        .length,
                    onCancel: controller.cancelSeatingMode,
                  ),
                ),
        ),

        // Toolbar Filter (rapi, Wrap agar tidak terpotong di pinggir!)
        _FilterToolbar(
          controller: controller,
          metrics: metrics,
          showMobileCleanBtn: !isDesktop && metrics.cleaningCount > 0,
        ),
        const SizedBox(height: 20),

        // Ruang Zona Arsitektural (SEMUA zona tetap tampil; filter menyoroti meja yang cocok!)
        for (var i = 0; i < TableZone.values.length; i++) ...[
          Builder(
            builder: (context) {
              final zone = TableZone.values[i];
              // Jika filter zona aktif, sembunyikan hanya zona lain agar tetap fokus
              if (controller.zoneFilter != null && controller.zoneFilter != zone) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _FadeSlideIn(
                  delayMs: i * 65,
                  child: _ArchitecturalZoneRoom(
                    zone: zone,
                    tables: controller.tablesInZone(zone),
                    controller: controller,
                    isDesktop: isDesktop,
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _EditorialKpiStrip extends StatelessWidget {
  const _EditorialKpiStrip({
    required this.metrics,
    required this.simMinutes,
    required this.autoSimRunning,
    required this.showClockControls,
    required this.onAdvance10,
    required this.onToggleAuto,
  });

  final CafeMetrics metrics;
  final int simMinutes;
  final bool autoSimRunning;
  final bool showClockControls;
  final VoidCallback onAdvance10;
  final VoidCallback onToggleAuto;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final occPct = metrics.tableOccupancyRate;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 560;
          final gaugeBlock = Row(
            mainAxisSize: wide ? MainAxisSize.min : MainAxisSize.max,
            children: [
              TweenAnimationBuilder<double>(
                duration: motionDuration(context, 480),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(end: occPct),
                builder: (context, v, _) {
                  return SizedBox(
                    width: 58,
                    height: 58,
                    child: CustomPaint(
                      painter: _RadialGaugePainter(
                        value: v,
                        color: v >= 0.8 ? p.occupiedFg : p.accent,
                        trackColor: p.surfaceSubtle,
                        strokeWidth: 6.5,
                      ),
                      child: Center(
                        child: Text(
                          '${(v * 100).round()}%',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                            fontFeatures: tabularNums,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Okupansi Meja',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${metrics.occupiedSeats}/${metrics.totalSeats} kursi · est. ~${metrics.averageWaitMinutes} mnt',
                      style: TextStyle(
                        fontSize: 12,
                        color: p.inkMuted,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              if (!wide && showClockControls) ...[
                const SizedBox(width: 6),
                IconButton.outlined(
                  tooltip: autoSimRunning ? 'Pause' : 'Auto Simulasi',
                  onPressed: onToggleAuto,
                  style: IconButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                    side: BorderSide(
                      color: autoSimRunning ? p.availableLine : p.borderStrong,
                    ),
                    backgroundColor:
                        autoSimRunning ? p.availableSoft : Colors.transparent,
                  ),
                  icon: Icon(
                    autoSimRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                    color: autoSimRunning ? p.availableFg : p.ink,
                  ),
                ),
                const SizedBox(width: 4),
                FilledButton.tonal(
                  onPressed: onAdvance10,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                  ),
                  child: const Text('+10m', style: TextStyle(fontSize: 11.5)),
                ),
              ],
            ],
          );

          final statsRow = Row(
            children: [
              _HairlineKpiCell(
                label: 'Kosong',
                value: metrics.availableCount,
                dotColor: p.availableFg,
              ),
              _verticalSep(p),
              _HairlineKpiCell(
                label: 'Terisi',
                value: metrics.occupiedCount,
                dotColor: p.occupiedFg,
              ),
              _verticalSep(p),
              _HairlineKpiCell(
                label: 'Dipesan',
                value: metrics.reservedCount,
                dotColor: p.reservedFg,
              ),
              _verticalSep(p),
              _HairlineKpiCell(
                label: 'Antrean',
                value: metrics.waitingGroups,
                dotColor: p.vipFg,
                caption: '${metrics.waitingGuests} org',
              ),
            ],
          );

          if (wide) {
            return Row(
              children: [
                gaugeBlock,
                const SizedBox(width: 24),
                Container(width: 1, height: 44, color: p.border),
                const SizedBox(width: 20),
                Expanded(child: statsRow),
              ],
            );
          }

          return Column(
            children: [
              gaugeBlock,
              const SizedBox(height: 16),
              Divider(color: p.border),
              const SizedBox(height: 14),
              statsRow,
            ],
          );
        },
      ),
    );
  }

  Widget _verticalSep(CafePalette p) {
    return Container(width: 1, height: 34, color: p.border);
  }
}

class _HairlineKpiCell extends StatelessWidget {
  const _HairlineKpiCell({
    required this.label,
    required this.value,
    required this.dotColor,
    this.caption,
  });

  final String label;
  final int value;
  final Color dotColor;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 6.5,
                  height: 6.5,
                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _AnimatedNumberText(
              value: value,
              formatter: (v) => '${v.round()}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: p.ink,
              ),
            ),
            if (caption != null)
              Text(
                caption!,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: p.inkFaint,
                  fontFeatures: tabularNums,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SeatingBanner extends StatelessWidget {
  const _SeatingBanner({
    required this.guest,
    required this.eligibleCount,
    required this.onCancel,
  });

  final QueueGuest guest;
  final int eligibleCount;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: p.vipSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.vipFg, width: 1.4),
      ),
      child: Row(
        children: [
          _PulsingDot(color: p.vipFg, size: 8),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih meja untuk ${guest.name} (${guest.ticketNumber})',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: p.vipFg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${guest.partySize} orang · Preferensi ${guest.preferredZone?.label ?? 'Bebas'} · $eligibleCount meja tersedia cocok',
                  style: TextStyle(fontSize: 12, color: p.ink),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onCancel,
            child: Text('Batal', style: TextStyle(color: p.vipFg, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _FilterToolbar extends StatelessWidget {
  const _FilterToolbar({
    required this.controller,
    required this.metrics,
    required this.showMobileCleanBtn,
  });

  final CafeController controller;
  final CafeMetrics metrics;
  final bool showMobileCleanBtn;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final chips = <Widget>[
      _CleanFilterChip(
        label: 'Semua Zona',
        selected: controller.zoneFilter == null,
        onTap: () {
          if (controller.zoneFilter != null) {
            controller.setZoneFilter(controller.zoneFilter);
          }
        },
      ),
      for (final zone in TableZone.values)
        _CleanFilterChip(
          label: zone.label,
          selected: controller.zoneFilter == zone,
          onTap: () => controller.setZoneFilter(zone),
        ),
      for (final status in TableStatus.values)
        _CleanFilterChip(
          label: '${status.label} (${metrics.countFor(status)})',
          dotColor: p.styleFor(status).fg,
          selected: controller.statusFilter == status,
          selectedBg: p.styleFor(status).soft,
          selectedFg: p.styleFor(status).fg,
          selectedBorder: p.styleFor(status).line,
          onTap: () => controller.setStatusFilter(status),
        ),
      for (final minSeats in const [2, 4, 6])
        _CleanFilterChip(
          label: '$minSeats+ kursi',
          selected: controller.minSeatsFilter == minSeats,
          onTap: () => controller.setMinSeatsFilter(minSeats),
        ),
      if (controller.hasDenahFilter)
        TextButton.icon(
          onPressed: controller.clearDenahFilters,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: p.accent,
          ),
          icon: const Icon(Icons.close_rounded, size: 16),
          label: const Text(
            'Reset',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      if (showMobileCleanBtn)
        FilledButton.tonalIcon(
          onPressed: () {
            final n = controller.cleanAllTables();
            if (n > 0) {
              showActionSnackBar(context, '$n meja selesai dibersihkan.');
            }
          },
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          icon: const Icon(Icons.auto_awesome_outlined, size: 15),
          label: Text(
            'Bersihkan (${metrics.cleaningCount})',
            style: const TextStyle(fontSize: 12),
          ),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          // Di mobile gunakan 1 baris scroll ramping agar grid meja langsung terlihat!
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      chips[i],
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 4; i < chips.length; i++) ...[
                      chips[i],
                      if (i != chips.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: chips,
        );
      },
    );
  }
}

class _CleanFilterChip extends StatefulWidget {
  const _CleanFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.selectedBg,
    this.selectedFg,
    this.selectedBorder,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final Color? selectedBg;
  final Color? selectedFg;
  final Color? selectedBorder;

  @override
  State<_CleanFilterChip> createState() => _CleanFilterChipState();
}

class _CleanFilterChipState extends State<_CleanFilterChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final bg = widget.selected
        ? (widget.selectedBg ?? p.ink)
        : (_hovered ? p.surfaceSubtle : p.surface);
    final fg = widget.selected
        ? (widget.selectedFg ?? (p.isDark ? p.canvasBg : Colors.white))
        : p.ink;
    final bd = widget.selected
        ? (widget.selectedBorder ?? p.ink)
        : (_hovered ? p.borderStrong : p.border);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: motionDuration(context, 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7.5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: bd),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: widget.dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: widget.selected ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                  fontFeatures: tabularNums,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ruang arsitektural satu zona kafe (Indoor AC / Teras / Bar Kopi) lengkap
/// dengan backdrop dot-grid blueprint & aksen interior.
class _ArchitecturalZoneRoom extends StatelessWidget {
  const _ArchitecturalZoneRoom({
    required this.zone,
    required this.tables,
    required this.controller,
    required this.isDesktop,
  });

  final TableZone zone;
  final List<CafeTable> tables;
  final CafeController controller;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final stat = controller.metrics.zoneOccupancy[zone]!;
    final activeGuest = controller.activeGuestToSeat;
    final matchingCount = tables.where(controller.tableMatchesFilters).length;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _ZoneBlueprintPainter(
          zone: zone,
          dotColor: p.floorDot,
          accentColor: p.accent,
        ),
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 22 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Zona
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border),
                    ),
                    child: Icon(zone.icon, size: 17, color: p.accent),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.label,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          zone.subtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: p.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.hasDenahFilter || !isDesktop) ...[
                    Container(
                      constraints: const BoxConstraints(maxWidth: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.border),
                      ),
                      child: Text(
                        controller.hasDenahFilter
                            ? '$matchingCount cocok · ${stat.available} kosong'
                            : '${stat.occupied}/${stat.total} terisi',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: p.inkMuted,
                          fontFeatures: tabularNums,
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.border),
                      ),
                      child: Text(
                        '${stat.occupied}/${stat.total} terisi · ${stat.available} kosong',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: p.inkMuted,
                          fontFeatures: tabularNums,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: isDesktop ? 20 : 16),

              // Grid Meja Spasial (leluasa, tidak dempet!)
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final cols = w >= 860
                      ? 4
                      : (w >= 540 ? 3 : 2);
                  final spacing = isDesktop ? 16.0 : 12.0;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tables.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: spacing,
                      crossAxisSpacing: spacing,
                      mainAxisExtent: 196,
                    ),
                    itemBuilder: (context, i) {
                      final table = tables[i];
                      final matchesFilter = controller.tableMatchesFilters(table);
                      final isEligibleForGuest = activeGuest != null &&
                          controller.isTableEligibleFor(table, activeGuest);
                      final isPreferred = activeGuest != null &&
                          (activeGuest.preferredZone == null ||
                              activeGuest.preferredZone == table.zone);
                      final isDimmed = activeGuest != null
                          ? !isEligibleForGuest
                          : !matchesFilter;
                      final isSelected = isDesktop &&
                          controller.selectedTableId == table.id &&
                          activeGuest == null;

                      return _InteractiveTableTile(
                        table: table,
                        simMinutes: controller.simMinutes,
                        isHighlighted: isEligibleForGuest,
                        isPreferredMatch: isEligibleForGuest && isPreferred,
                        isSelected: isSelected,
                        isDimmed: isDimmed,
                        palette: p,
                        onTap: () {
                          if (activeGuest != null) {
                            if (isEligibleForGuest) {
                              if (controller.seatGuestAtTable(
                                activeGuest.id,
                                table.id,
                              )) {
                                showActionSnackBar(
                                  context,
                                  '${activeGuest.name} berhasil duduk di Meja ${table.label}.',
                                );
                              }
                            } else {
                              showActionSnackBar(
                                context,
                                table.status != TableStatus.available
                                    ? 'Meja ${table.label} sedang ${table.status.label.toLowerCase()}.'
                                    : 'Meja ${table.label} (${table.seats} kursi) terlalu kecil untuk ${activeGuest.partySize} orang.',
                                offerUndo: false,
                              );
                            }
                          } else if (isDesktop) {
                            controller.selectTable(
                              isSelected ? null : table.id,
                            );
                          } else {
                            showTableActionSheet(context, table.id);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu meja interaktif dengan hover lift, tactile press scale, glow saat
/// mode pilih meja, dan ilustrasi furniture top-down.
class _InteractiveTableTile extends StatefulWidget {
  const _InteractiveTableTile({
    required this.table,
    required this.simMinutes,
    required this.isHighlighted,
    required this.isPreferredMatch,
    required this.isSelected,
    required this.isDimmed,
    required this.palette,
    required this.onTap,
  });

  final CafeTable table;
  final int simMinutes;
  final bool isHighlighted;
  final bool isPreferredMatch;
  final bool isSelected;
  final bool isDimmed;
  final CafePalette palette;
  final VoidCallback onTap;

  @override
  State<_InteractiveTableTile> createState() => _InteractiveTableTileState();
}

class _InteractiveTableTileState extends State<_InteractiveTableTile> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final table = widget.table;
    final style = p.styleFor(table.status);
    final elapsed = table.elapsedMinutes(widget.simMinutes);
    final overtime = table.isOvertime(widget.simMinutes);

    final borderColor = widget.isHighlighted
        ? p.vipFg
        : (widget.isSelected
            ? p.accent
            : (overtime
                ? p.occupiedFg
                : (_hovered ? style.fg.withValues(alpha: 0.7) : p.border)));

    final scale = _pressed ? 0.97 : 1.0;
    final translateY = (_hovered && !widget.isDimmed && !_pressed) ? -3.0 : 0.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: motionDuration(context, 240),
          opacity: widget.isDimmed ? 0.28 : 1.0,
          child: AnimatedScale(
            duration: motionDuration(context, 130),
            scale: scale,
            child: AnimatedContainer(
              duration: motionDuration(context, 200),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, translateY, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: borderColor,
                  width: (widget.isHighlighted || widget.isSelected) ? 2.0 : 1.15,
                ),
                boxShadow: [
                  if (widget.isHighlighted)
                    BoxShadow(
                      color: p.vipFg.withValues(alpha: 0.22),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    )
                  else if (widget.isSelected)
                    BoxShadow(
                      color: p.accent.withValues(alpha: 0.16),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    )
                  else if (_hovered && !widget.isDimmed)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: p.isDark ? 0.3 : 0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Meja + Badge
                  Row(
                    children: [
                      Text(
                        table.label,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: p.ink,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isHighlighted ? p.vipSoft : style.soft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: widget.isHighlighted ? p.vipFg : style.fg,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  widget.isHighlighted
                                      ? (widget.isPreferredMatch ? 'Cocok' : 'Alt')
                                      : table.status.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: widget.isHighlighted ? p.vipFg : style.fg,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Ilustrasi Meja & Kursi Top-Down
                  Expanded(
                    child: Center(
                      child: Semantics(
                        label:
                            'Meja ${table.label}, ${table.seats} kursi, zona ${table.zone.label}, status ${table.status.label}',
                        child: _FurnitureTableGraphic(
                          table: table,
                          simMinutes: widget.simMinutes,
                          isHighlighted: widget.isHighlighted,
                          palette: p,
                        ),
                      ),
                    ),
                  ),

                  // Info Baris Bawah
                  _buildFooter(p, style, elapsed, overtime),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(
    CafePalette p,
    StatusStyle style,
    int elapsed,
    bool overtime,
  ) {
    switch (widget.table.status) {
      case TableStatus.available:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.table.seats} kursi tersedia',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            Text(
              widget.isHighlighted ? 'Ketuk untuk tempatkan' : 'Siap menerima tamu',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: widget.isHighlighted ? p.vipFg : style.fg,
              ),
            ),
          ],
        );
      case TableStatus.occupied:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.table.guestName ?? 'Tamu'} · ${widget.table.guestSize} org',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            Text(
              '${overtime ? 'Lewat · ' : ''}$elapsed mnt · ${formatRupiah(widget.table.orderTotal)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: overtime ? FontWeight.w700 : FontWeight.w500,
                color: overtime ? p.occupiedFg : p.inkMuted,
                fontFeatures: tabularNums,
              ),
            ),
          ],
        );
      case TableStatus.reserved:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.table.guestName ?? 'Reservasi'} · ${widget.table.guestSize} org',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            Text(
              'Jadwal ${widget.table.reservedForTime ?? '-'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: style.fg,
                fontFeatures: tabularNums,
              ),
            ),
          ],
        );
      case TableStatus.cleaning:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Menunggu dibersihkan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
            Text(
              'Ketuk bila sudah siap',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: style.fg,
              ),
            ),
          ],
        );
    }
  }
}

// ============================================================================
// 11. TAB ANTREAN (Manajemen Antrean Lengkap)
// ============================================================================

class _AntreanWorkspace extends StatefulWidget {
  const _AntreanWorkspace({required this.isDesktop});

  final bool isDesktop;

  @override
  State<_AntreanWorkspace> createState() => _AntreanWorkspaceState();
}

class _AntreanWorkspaceState extends State<_AntreanWorkspace> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final p = CafePalette.of(context);
    final list = controller.filteredQueue;
    final candidate = controller.nextAutoAssignCandidate();
    final pad = widget.isDesktop ? 28.0 : 16.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        pad,
        widget.isDesktop ? 24 : 16,
        pad,
        widget.isDesktop ? 32 : 96,
      ),
      children: [
        if (widget.isDesktop) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrean Tamu',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${controller.queue.length} grup aktif · ${controller.metrics.waitingGuests} total tamu · ${controller.metrics.vipWaitingCount} prioritas',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: p.inkMuted,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => showAddQueueSheet(context),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Tambah Antrean'),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],

        // Smart Auto-Assign Card
        _FadeSlideIn(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: candidate != null ? p.availableSoft : p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: candidate != null ? p.availableLine : p.border,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inline = constraints.maxWidth >= 500;
                final info = Row(
                  children: [
                    _PulsingDot(
                      color: candidate != null ? p.availableFg : p.inkFaint,
                      size: 8,
                      active: candidate != null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            candidate != null
                                ? 'Rekomendasi Duduk Otomatis'
                                : (controller.queue.isEmpty
                                    ? 'Antrean Sedang Kosong'
                                    : 'Semua Meja Cocok Sedang Terpakai'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: candidate != null ? p.availableFg : p.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            candidate != null
                                ? '${candidate.guest.name} (${candidate.guest.partySize} org) paling pas di Meja ${candidate.match.table.label} (${candidate.match.table.zone.label}).'
                                : 'Selesaikan atau bersihkan meja di tab Denah untuk membuka slot baru.',
                            style: TextStyle(fontSize: 12.5, color: p.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                if (candidate == null) return info;
                final btn = FilledButton.icon(
                  onPressed: () {
                    final res = controller.autoAssignNextGuest();
                    if (res != null) {
                      showActionSnackBar(
                        context,
                        '${res.guest.name} ditempatkan di Meja ${res.table.label}.',
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: p.availableFg,
                    foregroundColor: p.isDark ? p.canvasBg : Colors.white,
                  ),
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: Text('Tempatkan · ${candidate.match.table.label}'),
                );
                if (inline) {
                  return Row(
                    children: [
                      Expanded(child: info),
                      const SizedBox(width: 14),
                      btn,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [info, const SizedBox(height: 12), btn],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Search & Sort Controls
        TextField(
          controller: _searchController,
          onChanged: controller.setQueueSearch,
          decoration: InputDecoration(
            hintText: 'Cari nama, nomor tiket, atau catatan...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: controller.queueSearch.isNotEmpty
                ? IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(Icons.close_rounded, size: 19),
                    onPressed: () {
                      _searchController.clear();
                      controller.setQueueSearch('');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _CleanFilterChip(
              label: 'Semua Zona',
              selected: controller.queueZoneFilter == null,
              onTap: () {
                if (controller.queueZoneFilter != null) {
                  controller.setQueueZoneFilter(controller.queueZoneFilter);
                }
              },
            ),
            for (final zone in TableZone.values)
              _CleanFilterChip(
                label: zone.label,
                selected: controller.queueZoneFilter == zone,
                onTap: () => controller.setQueueZoneFilter(zone),
              ),
            const SizedBox(width: 6),
            PopupMenuButton<QueueSortMode>(
              tooltip: 'Urutkan Antrean',
              initialValue: controller.queueSortMode,
              onSelected: controller.setQueueSortMode,
              itemBuilder: (context) => [
                for (final mode in QueueSortMode.values)
                  PopupMenuItem(
                    value: mode,
                    child: Row(
                      children: [
                        Icon(
                          controller.queueSortMode == mode
                              ? Icons.check_rounded
                              : Icons.swap_vert_rounded,
                          size: 18,
                          color: controller.queueSortMode == mode
                              ? p.accent
                              : p.inkMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(mode.label),
                      ],
                    ),
                  ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7.5),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_vert_rounded, size: 16, color: p.inkMuted),
                    const SizedBox(width: 5),
                    Text(
                      controller.queueSortMode.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        if (list.isEmpty)
          _EmptyCard(
            icon: Icons.people_outline_rounded,
            title: controller.queue.isEmpty
                ? 'Antrean sedang kosong'
                : 'Tamu tidak ditemukan',
            subtitle: controller.queue.isEmpty
                ? 'Tambahkan tamu baru untuk memulai simulasi penempatan meja.'
                : 'Coba ubah kata kunci pencarian atau filter zona.',
            actionLabel:
                controller.queue.isEmpty ? 'Tambah Antrean' : 'Reset Filter',
            onAction: () {
              if (controller.queue.isEmpty) {
                showAddQueueSheet(context);
              } else {
                _searchController.clear();
                controller.setQueueSearch('');
                if (controller.queueZoneFilter != null) {
                  controller.setQueueZoneFilter(controller.queueZoneFilter);
                }
              }
            },
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final guest = list[index];
              final rawIdx = controller.queue.indexOf(guest);
              final match = controller.bestTableFor(guest);
              final waitEta = controller.estimateWaitMinutesFor(guest);
              final canMove = controller.queueSortMode == QueueSortMode.priority &&
                  controller.queueSearch.isEmpty &&
                  controller.queueZoneFilter == null;

              return _FadeSlideIn(
                delayMs: math.min(index, 5) * 45,
                child: _QueueGuestCard(
                  guest: guest,
                  waitingMinutes: guest.waitingMinutes(controller.simMinutes),
                  estimatedWait: waitEta,
                  bestMatch: match,
                  canMoveUp: canMove && rawIdx > 0,
                  canMoveDown:
                      canMove && rawIdx >= 0 && rawIdx < controller.queue.length - 1,
                  onPickTable: () => controller.startSeatingMode(guest.id),
                  onQuickSeat: match == null
                      ? null
                      : () {
                          if (controller.seatGuestAtTable(
                            guest.id,
                            match.table.id,
                          )) {
                            showActionSnackBar(
                              context,
                              '${guest.name} ditempatkan di Meja ${match.table.label}${match.isPreferredZone ? '' : ' (zona alternatif)'}.',
                            );
                          }
                        },
                  onTogglePriority: () {
                    controller.toggleGuestPriority(guest.id);
                    showActionSnackBar(
                      context,
                      guest.priority == QueuePriority.regular
                          ? '${guest.name} dinaikkan ke Prioritas.'
                          : '${guest.name} dikembalikan ke Reguler.',
                    );
                  },
                  onMoveUp: () => controller.moveQueueGuest(guest.id, -1),
                  onMoveDown: () => controller.moveQueueGuest(guest.id, 1),
                  onRemove: () {
                    controller.removeQueueGuest(guest.id);
                    showActionSnackBar(
                      context,
                      '${guest.name} (${guest.ticketNumber}) dihapus dari antrean.',
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }
}

class _QueueGuestCard extends StatelessWidget {
  const _QueueGuestCard({
    required this.guest,
    required this.waitingMinutes,
    required this.estimatedWait,
    required this.bestMatch,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onPickTable,
    required this.onQuickSeat,
    required this.onTogglePriority,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final QueueGuest guest;
  final int waitingMinutes;
  final int estimatedWait;
  final TableMatch? bestMatch;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onPickTable;
  final VoidCallback? onQuickSeat;
  final VoidCallback onTogglePriority;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final isVip = guest.priority == QueuePriority.vip;
    final ready = bestMatch != null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isVip ? p.vipLine : p.border,
          width: isVip ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isVip ? p.vipSoft : p.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  guest.ticketNumber,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isVip ? p.vipFg : p.ink,
                    fontFeatures: tabularNums,
                  ),
                ),
              ),
              if (isVip) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.vipSoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, size: 12, color: p.vipFg),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            'Prioritas',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: p.vipFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: ready ? p.availableSoft : p.cleaningSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  ready ? 'Siap Duduk' : '~$estimatedWait mnt',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ready ? p.availableFg : p.cleaningFg,
                    fontFeatures: tabularNums,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            guest.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${guest.partySize} orang · ${guest.preferredZone?.label ?? 'Bebas zona'} · Tunggu $waitingMinutes mnt',
            style: TextStyle(
              fontSize: 12.5,
              color: p.inkMuted,
              fontFeatures: tabularNums,
            ),
          ),
          if (guest.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '“${guest.note}”',
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: p.inkMuted,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (onQuickSeat != null) ...[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onQuickSeat,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.event_seat_outlined, size: 17),
                    label: Text(
                      'Duduk ${bestMatch!.table.label}${bestMatch!.isPreferredZone ? '' : '*'}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPickTable,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.map_outlined, size: 17),
                  label: const Text('Pilih Meja', overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: p.border),
          const SizedBox(height: 4),
          Row(
            children: [
              TextButton.icon(
                onPressed: onTogglePriority,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: isVip ? p.vipFg : p.inkMuted,
                ),
                icon: Icon(
                  isVip ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 17,
                ),
                label: Text(
                  isVip ? 'Prioritas' : 'Reguler',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              if (canMoveUp)
                IconButton(
                  tooltip: 'Geser naik',
                  visualDensity: VisualDensity.compact,
                  onPressed: onMoveUp,
                  icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                ),
              if (canMoveDown)
                IconButton(
                  tooltip: 'Geser turun',
                  visualDensity: VisualDensity.compact,
                  onPressed: onMoveDown,
                  icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                ),
              const Spacer(),
              IconButton(
                tooltip: 'Hapus antrean',
                visualDensity: VisualDensity.compact,
                onPressed: onRemove,
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: p.occupiedFg),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 12. TAB STATISTIK & RIWAYAT (Analytics Studio dengan Custom Charts)
// ============================================================================

class _StatistikWorkspace extends StatelessWidget {
  const _StatistikWorkspace({required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final p = CafePalette.of(context);
    final metrics = controller.metrics;
    final pcts = computeStatusPercentages(metrics);
    final pad = isDesktop ? 28.0 : 16.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, isDesktop ? 24 : 16, pad, 40),
      children: [
        if (isDesktop) ...[
          Text(
            'Statistik & Riwayat',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Performa okupansi meja, arus kunjungan per jam, dan log transaksi selesai.',
            style: TextStyle(fontSize: 13.5, color: p.inkMuted),
          ),
          const SizedBox(height: 20),
        ],

        // 4 KPI Cards dengan tabular figures & animasi angka
        _FadeSlideIn(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 720 ? 4 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: cols,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: cols == 4 ? 1.5 : 1.5,
                children: [
                  _StatMetricCard(
                    label: 'Okupansi Meja',
                    value: metrics.tableOccupancyRate * 100,
                    formatter: (v) => '${v.round()}%',
                    caption: '${metrics.occupiedCount} dari ${metrics.totalTables} meja',
                    dotColor: p.accent,
                  ),
                  _StatMetricCard(
                    label: 'Tamu Dilayani',
                    value: metrics.totalGuestsServed,
                    formatter: (v) => '${v.round()}',
                    caption: '${controller.history.length} kunjungan selesai',
                    dotColor: p.availableFg,
                  ),
                  _StatMetricCard(
                    label: 'Rata-rata Durasi',
                    value: metrics.averageDiningDuration,
                    formatter: (v) => '${v.round()} mnt',
                    caption: 'Tunggu rata-rata ~${metrics.averageWaitMinutes} mnt',
                    dotColor: p.reservedFg,
                  ),
                  _StatMetricCard(
                    label: 'Omzet Selesai',
                    value: metrics.completedRevenue,
                    formatter: (v) => formatRupiah(v.round()),
                    caption: 'Aktif: ${formatRupiah(metrics.activeBillTotal)}',
                    dotColor: p.vipFg,
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Charts Row (Side-by-side di desktop, bertumpuk di mobile)
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 720;
            final donutCard = _FadeSlideIn(
              delayMs: 80,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Distribusi Status Meja',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        SizedBox(
                          width: 112,
                          height: 112,
                          child: CustomPaint(
                            painter: _MultiSegmentDonutPainter(
                              segments: [
                                for (final s in TableStatus.values)
                                  (
                                    ratio: metrics.totalTables == 0
                                        ? 0
                                        : metrics.countFor(s) / metrics.totalTables,
                                    color: p.styleFor(s).fg,
                                  ),
                              ],
                              trackColor: p.surfaceSubtle,
                              strokeWidth: 15,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${metrics.totalTables}',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: p.ink,
                                      fontFeatures: tabularNums,
                                    ),
                                  ),
                                  Text(
                                    'meja',
                                    style: TextStyle(fontSize: 11, color: p.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final s in TableStatus.values) ...[
                                Row(
                                  children: [
                                    Container(
                                      width: 8.5,
                                      height: 8.5,
                                      decoration: BoxDecoration(
                                        color: p.styleFor(s).fg,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s.label,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: p.ink,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${metrics.countFor(s)} (${pcts[s]}%)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: p.inkMuted,
                                        fontFeatures: tabularNums,
                                      ),
                                    ),
                                  ],
                                ),
                                if (s != TableStatus.values.last)
                                  const SizedBox(height: 10),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );

            final trendCard = _FadeSlideIn(
              delayMs: 140,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arus Kunjungan per Jam',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 112,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final bar in controller.hourlyLoadData)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${bar.value}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: bar.isCurrent ? p.accent : p.inkFaint,
                                        fontFeatures: tabularNums,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Flexible(
                                      child: TweenAnimationBuilder<double>(
                                        duration: motionDuration(context, 420),
                                        curve: Curves.easeOutCubic,
                                        tween: Tween<double>(
                                          end: (bar.value / 13.0).clamp(0.12, 1.0),
                                        ),
                                        builder: (context, h, _) {
                                          return FractionallySizedBox(
                                            heightFactor: h,
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: bar.isCurrent
                                                    ? p.accent
                                                    : p.accent.withValues(alpha: 0.25),
                                                borderRadius: const BorderRadius.vertical(
                                                  top: Radius.circular(6),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${bar.label}:00',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: bar.isCurrent
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: bar.isCurrent ? p.ink : p.inkFaint,
                                        fontFeatures: tabularNums,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );

            if (twoCol) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: donutCard),
                  const SizedBox(width: 16),
                  Expanded(child: trendCard),
                ],
              );
            }
            return Column(
              children: [donutCard, const SizedBox(height: 16), trendCard],
            );
          },
        ),
        const SizedBox(height: 18),

        // Okupansi per Zona + Kontrol Simulator
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 720;
            final zoneCard = Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Okupansi per Zona',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final zone in TableZone.values) ...[
                    _ZoneBarItem(
                      zone: zone,
                      stat: metrics.zoneOccupancy[zone]!,
                    ),
                    if (zone != TableZone.values.last) const SizedBox(height: 14),
                  ],
                ],
              ),
            );

            final simCard = Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Kontrol Simulator Waktu',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: p.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formatSimClock(controller.simMinutes),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                            fontFeatures: tabularNums,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Majukan jam untuk menguji durasi makan, peringatan lewat batas, dan perubahan estimasi antrean.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: p.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          controller.advanceSimulationMinutes(10);
                          showActionSnackBar(
                            context,
                            'Waktu maju +10 menit.',
                          );
                        },
                        icon: const Icon(Icons.fast_forward_rounded, size: 17),
                        label: const Text('+10 Menit'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          controller.advanceSimulationMinutes(30);
                          showActionSnackBar(
                            context,
                            'Waktu maju +30 menit.',
                          );
                        },
                        icon: const Icon(Icons.double_arrow_rounded, size: 17),
                        label: const Text('+30 Menit'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: controller.toggleAutoSimulation,
                        style: controller.autoSimRunning
                            ? FilledButton.styleFrom(
                                backgroundColor: p.availableSoft,
                                foregroundColor: p.availableFg,
                              )
                            : null,
                        icon: Icon(
                          controller.autoSimRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 17,
                        ),
                        label: Text(
                          controller.autoSimRunning ? 'Hentikan Auto' : 'Auto Jalan',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _confirmReset(context, controller),
                        icon: const Icon(Icons.restart_alt_rounded, size: 17),
                        label: const Text('Reset Data Demo'),
                      ),
                    ],
                  ),
                ],
              ),
            );

            if (twoCol) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: zoneCard),
                  const SizedBox(width: 16),
                  Expanded(child: simCard),
                ],
              );
            }
            return Column(
              children: [zoneCard, const SizedBox(height: 16), simCard],
            );
          },
        ),
        const SizedBox(height: 22),

        Text(
          'Riwayat Kunjungan Selesai (${controller.history.length})',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 12),
        if (controller.history.isEmpty)
          const _EmptyCard(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada riwayat selesai',
            subtitle: 'Selesaikan kunjungan meja untuk mencatatnya di sini.',
          )
        else
          Container(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.history.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: p.border),
              itemBuilder: (context, i) {
                final v = controller.history[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          v.tableLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${v.guestName} · ${v.partySize} org',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${v.zone.label} · ${v.durationMinutes} mnt · Selesai ${formatSimClock(v.completedAtMinute)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: p.inkMuted,
                                fontFeatures: tabularNums,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(v.billAmount),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: p.availableFg,
                          fontFeatures: tabularNums,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    CafeController controller,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data Demo?'),
        content: const Text(
          'Semua perubahan meja, antrean, dan riwayat akan dikembalikan ke data awal simulasi (masih bisa diurungkan dengan Undo).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      controller.resetDemoData();
      showActionSnackBar(context, 'Data demo dikembalikan ke kondisi awal.');
    }
  }
}

class _StatMetricCard extends StatelessWidget {
  const _StatMetricCard({
    required this.label,
    required this.value,
    required this.formatter,
    required this.caption,
    required this.dotColor,
  });

  final String label;
  final num value;
  final String Function(num v) formatter;
  final String caption;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: _AnimatedNumberText(
              value: value,
              formatter: formatter,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: p.ink,
              ),
            ),
          ),
          Text(
            caption,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: p.inkFaint,
              fontFeatures: tabularNums,
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneBarItem extends StatelessWidget {
  const _ZoneBarItem({required this.zone, required this.stat});

  final TableZone zone;
  final ZoneStat stat;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    final pct = (stat.rate * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(zone.icon, size: 15, color: p.accent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                zone.label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
            ),
            Text(
              '$pct%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: pct >= 80 ? p.occupiedFg : p.accent,
                fontFeatures: tabularNums,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${stat.occupied}/${stat.total} meja terisi · ${stat.available} kosong',
          style: TextStyle(
            fontSize: 11.5,
            color: p.inkMuted,
            fontFeatures: tabularNums,
          ),
        ),
        const SizedBox(height: 7),
        LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              height: 8,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: BorderRadius.circular(99),
              ),
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: motionDuration(context, 360),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * stat.rate,
                height: 8,
                decoration: BoxDecoration(
                  color: pct >= 80 ? p.occupiedFg : p.accent,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: p.inkFaint),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: p.ink),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: p.inkMuted),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// 13. SHARED TABLE ACTION CONTENT (Digunakan di Bottom Sheet & Desktop Inspector)
// ============================================================================

Future<void> showTableActionSheet(BuildContext context, String tableId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: _TableActionContent(tableId: tableId, closeOnDone: true),
        ),
      ),
    ),
  );
}

class _TableActionContent extends StatefulWidget {
  const _TableActionContent({
    required this.tableId,
    required this.closeOnDone,
  });

  final String tableId;
  final bool closeOnDone;

  @override
  State<_TableActionContent> createState() => _TableActionContentState();
}

class _TableActionContentState extends State<_TableActionContent> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _timeController = TextEditingController(text: '15:00');
  int _partySize = 2;
  int _mode = 0;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _done() {
    if (widget.closeOnDone) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final p = CafePalette.of(context);
    final table = controller.tables.firstWhere(
      (t) => t.id == widget.tableId,
      orElse: () => controller.tables.first,
    );
    final style = p.styleFor(table.status);
    final effectiveParty = math.min(_partySize, table.seats);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.closeOnDone) ...[
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.soft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: style.line),
                ),
                child: Text(
                  table.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: style.fg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Meja ${table.label} · ${table.zone.label}',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    Text(
                      '${table.seats} kursi · Status: ${table.status.label}',
                      style: TextStyle(fontSize: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ] else ...[
          // Mini preview furniture di panel kanan desktop
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            decoration: BoxDecoration(
              color: p.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                _FurnitureTableGraphic(
                  table: table,
                  simMinutes: controller.simMinutes,
                  isHighlighted: false,
                  palette: p,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: style.soft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    table.status.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: style.fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (table.status == TableStatus.available)
          _availableView(context, controller, p, table, effectiveParty)
        else if (table.status == TableStatus.occupied)
          _occupiedView(context, controller, p, table)
        else if (table.status == TableStatus.reserved)
          _reservedView(context, controller, p, table)
        else
          _cleaningView(context, controller, p, table),
      ],
    );
  }

  Widget _availableView(
    BuildContext context,
    CafeController controller,
    CafePalette p,
    CafeTable table,
    int effectiveParty,
  ) {
    final matches = controller.matchingGuestsForTable(table);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Antrean')),
              ButtonSegment(value: 1, label: Text('Walk-In')),
              ButtonSegment(value: 2, label: Text('Reservasi')),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() {
              _mode = set.first;
              _errorText = null;
            }),
          ),
        ),
        const SizedBox(height: 16),
        if (_mode == 0) ...[
          if (matches.isEmpty)
            _EmptyCard(
              icon: Icons.people_outline_rounded,
              title: 'Tidak ada antrean cocok',
              subtitle: 'Belum ada grup <= ${table.seats} orang.',
              actionLabel: 'Input Walk-In',
              onAction: () => setState(() => _mode = 1),
            )
          else
            for (final guest in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${guest.ticketNumber} · ${guest.name}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                            Text(
                              '${guest.partySize} org · Pref: ${guest.preferredZone?.label ?? 'Bebas'}',
                              style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          if (controller.seatGuestAtTable(guest.id, table.id)) {
                            _done();
                            showActionSnackBar(
                              context,
                              '${guest.name} duduk di Meja ${table.label}.',
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: const Text('Duduk'),
                      ),
                    ],
                  ),
                ),
              ),
        ] else ...[
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: _mode == 1 ? 'Nama Tamu Walk-In *' : 'Nama Pemesan *',
              hintText: 'Contoh: Budi Santoso',
              errorText: _errorText,
            ),
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Jumlah Tamu (maks ${table.seats})',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.ink),
              ),
              const Spacer(),
              IconButton.outlined(
                onPressed: effectiveParty > 1
                    ? () => setState(() => _partySize = effectiveParty - 1)
                    : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '$effectiveParty',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    fontFeatures: tabularNums,
                  ),
                ),
              ),
              IconButton.outlined(
                onPressed: effectiveParty < table.seats
                    ? () => setState(() => _partySize = effectiveParty + 1)
                    : null,
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
          if (_mode == 2) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _timeController,
              decoration: const InputDecoration(
                labelText: 'Jam Reservasi',
                hintText: 'Contoh: 15:30',
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Butuh stopkontak / pesanan awal',
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.length < 2) {
                  setState(() => _errorText = 'Nama minimal 2 huruf.');
                  return;
                }
                if (_mode == 1) {
                  controller.seatWalkIn(
                    tableId: table.id,
                    guestName: name,
                    partySize: effectiveParty,
                    note: _noteController.text,
                    initialOrder: effectiveParty * 30000,
                  );
                  _done();
                  showActionSnackBar(context, '$name menempati Meja ${table.label}.');
                } else {
                  final time = _timeController.text.trim().isEmpty
                      ? formatSimClock(controller.simMinutes + 30)
                      : _timeController.text.trim();
                  controller.reserveTable(
                    tableId: table.id,
                    guestName: name,
                    partySize: effectiveParty,
                    timeLabel: time,
                    note: _noteController.text,
                  );
                  _done();
                  showActionSnackBar(
                    context,
                    'Meja ${table.label} direservasi untuk $name.',
                  );
                }
              },
              child: Text(_mode == 1 ? 'Dudukkan Tamu' : 'Simpan Reservasi'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _occupiedView(
    BuildContext context,
    CafeController controller,
    CafePalette p,
    CafeTable table,
  ) {
    final elapsed = table.elapsedMinutes(controller.simMinutes);
    final overtime = table.isOvertime(controller.simMinutes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              _DetailRow('Tamu', '${table.guestName ?? '-'} (${table.guestSize} org)'),
              const SizedBox(height: 8),
              _DetailRow(
                'Durasi',
                '$elapsed / ${table.estimatedDuration} mnt${overtime ? ' (Lewat)' : ''}',
                valueColor: overtime ? p.occupiedFg : null,
              ),
              const SizedBox(height: 8),
              _DetailRow(
                'Tagihan',
                formatRupiah(table.orderTotal),
                valueColor: p.accent,
              ),
              if (table.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                _DetailRow('Catatan', table.note),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Simulasi Tambah Pesanan',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.inkMuted),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final amount in const [25000, 50000, 75000])
              OutlinedButton.icon(
                onPressed: () {
                  controller.addOrderToTable(table.id, amount);
                  showActionSnackBar(
                    context,
                    '+${formatRupiah(amount)} ditambahkan ke Meja ${table.label}.',
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(formatRupiah(amount)),
              ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton.icon(
            onPressed: () {
              final visit = controller.finishDining(table.id);
              _done();
              if (visit != null) {
                showActionSnackBar(
                  context,
                  'Kunjungan ${visit.guestName} selesai (${formatRupiah(visit.billAmount)}).',
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: p.occupiedFg,
              foregroundColor: p.isDark ? p.canvasBg : Colors.white,
            ),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: const Text('Selesaikan & Bayar'),
          ),
        ),
      ],
    );
  }

  Widget _reservedView(
    BuildContext context,
    CafeController controller,
    CafePalette p,
    CafeTable table,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.reservedSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.reservedLine),
          ),
          child: Column(
            children: [
              _DetailRow('Atas Nama', '${table.guestName ?? '-'} (${table.guestSize} org)'),
              const SizedBox(height: 8),
              _DetailRow('Jam Kedatangan', table.reservedForTime ?? '-', valueColor: p.reservedFg),
              if (table.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                _DetailRow('Catatan', table.note),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  controller.cancelReservation(table.id);
                  _done();
                  showActionSnackBar(context, 'Reservasi Meja ${table.label} dibatalkan.');
                },
                child: const Text('Batalkan'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  controller.checkInReservation(table.id);
                  _done();
                  showActionSnackBar(context, 'Tamu Meja ${table.label} sudah check-in.');
                },
                child: const Text('Check-In'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cleaningView(
    BuildContext context,
    CafeController controller,
    CafePalette p,
    CafeTable table,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cleaningSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cleaningLine),
          ),
          child: Text(
            'Meja baru selesai dipakai dan menunggu dibersihkan sebelum menerima tamu berikutnya.',
            style: TextStyle(fontSize: 13, height: 1.45, color: p.ink),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: FilledButton.icon(
            onPressed: () {
              controller.markTableClean(table.id);
              _done();
              showActionSnackBar(context, 'Meja ${table.label} bersih dan siap pakai.');
            },
            style: FilledButton.styleFrom(
              backgroundColor: p.availableFg,
              foregroundColor: p.isDark ? p.canvasBg : Colors.white,
            ),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Tandai Sudah Bersih'),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final p = CafePalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: TextStyle(fontSize: 12.5, color: p.inkMuted)),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? p.ink,
              fontFeatures: tabularNums,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 14. MODAL FORM TAMBAH ANTREAN
// ============================================================================

Future<void> showAddQueueSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _AddQueueSheet(),
  );
}

class _AddQueueSheet extends StatefulWidget {
  const _AddQueueSheet();

  @override
  State<_AddQueueSheet> createState() => _AddQueueSheetState();
}

class _AddQueueSheetState extends State<_AddQueueSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int _partySize = 2;
  TableZone? _preferredZone;
  QueuePriority _priority = QueuePriority.regular;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = CafeScope.of(context);
    final p = CafePalette.of(context);
    final ticketPreview =
        'Q-${controller.nextTicketNumber.toString().padLeft(2, '0')}';
    final previewWait = controller.estimateWaitForCriteria(
      partySize: _partySize,
      preferredZone: _preferredZone,
      priority: _priority,
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tambah Tamu Antrean',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: p.ink,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ticketPreview,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: p.accent,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nama Tamu / Rombongan *',
                  hintText: 'Contoh: Reza & Teman',
                  errorText: _nameError,
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Jumlah Orang',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink),
                  ),
                  const Spacer(),
                  IconButton.outlined(
                    onPressed: _partySize > 1
                        ? () => setState(() => _partySize--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '$_partySize',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: tabularNums,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: _partySize < 6
                        ? () => setState(() => _partySize++)
                        : null,
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Preferensi Zona',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.ink),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _CleanFilterChip(
                    label: 'Bebas',
                    selected: _preferredZone == null,
                    onTap: () => setState(() => _preferredZone = null),
                  ),
                  for (final z in TableZone.values)
                    _CleanFilterChip(
                      label: z.label,
                      selected: _preferredZone == z,
                      onTap: () => setState(() => _preferredZone = z),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Member / Prioritas',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.ink),
                ),
                subtitle: Text(
                  'Mendahulukan posisi di atas antrean reguler.',
                  style: TextStyle(fontSize: 12, color: p.inkMuted),
                ),
                value: _priority == QueuePriority.vip,
                onChanged: (v) => setState(
                  () => _priority = v ? QueuePriority.vip : QueuePriority.regular,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: 'Contoh: Area tenang / butuh stopkontak',
                  prefixIcon: Icon(Icons.notes_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: previewWait == 0 ? p.availableSoft : p.cleaningSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: previewWait == 0 ? p.availableLine : p.cleaningLine,
                  ),
                ),
                child: Text(
                  previewWait == 0
                      ? 'Tersedia meja kosong yang langsung muat sekarang.'
                      : 'Estimasi waktu tunggu saat ini: ~$previewWait menit.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: previewWait == 0 ? p.availableFg : p.cleaningFg,
                    fontFeatures: tabularNums,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    if (name.length < 2) {
                      setState(() => _nameError = 'Nama tamu minimal 2 huruf.');
                      return;
                    }
                    final added = controller.addQueueGuest(
                      name: name,
                      partySize: _partySize,
                      preferredZone: _preferredZone,
                      priority: _priority,
                      note: _noteController.text,
                    );
                    Navigator.pop(context);
                    controller.setTab(1);
                    showActionSnackBar(
                      context,
                      '${added.name} masuk antrean (${added.ticketNumber}).',
                    );
                  },
                  child: const Text('Masukkan ke Antrean'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
