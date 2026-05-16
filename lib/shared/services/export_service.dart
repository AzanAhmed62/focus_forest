
import 'dart:io';
import 'package:digital_wellness_challenger/shared/models/focus_session_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';

final exportServiceProvider = Provider<ExportService>((ref) =>
    ExportService(ref.read(storageServiceProvider)));

class ExportService {
  final StorageService _storage;
  ExportService(this._storage);

  Future<void> exportSessionsCSV() async {
    final sessions = _storage.loadSessions().where((s) => s.isCompleted).toList();
    final rows = <List<dynamic>>[
      ['Date','Time','Type','Duration (min)','Points'],
      ...sessions.map((s) => [
        DateFormat('yyyy-MM-dd').format(s.startedAt),
        DateFormat('HH:mm').format(s.startedAt),
        s.type.label, s.durationMinutes, s.pointsEarned,
      ]),
    ];
    await _writeAndShare(const ListToCsvConverter().convert(rows), 'focus_sessions.csv');
  }

  Future<void> exportDailyStatsCSV() async {
    final stats = _storage.loadAllStatsMap(days: 365);
    final sorted = stats.entries.toList()..sort((a,b) => a.key.compareTo(b.key));
    final rows = <List<dynamic>>[
      ['Date','Focus Minutes','Sessions','Challenges','Points','Streak'],
      ...sorted.map((e) => [e.key, e.value.focusMinutes, e.value.sessionsCompleted,
        e.value.challengesCompleted, e.value.pointsEarned, e.value.streakAtEndOfDay]),
    ];
    await _writeAndShare(const ListToCsvConverter().convert(rows), 'daily_stats.csv');
  }

  Future<void> _writeAndShare(String content, String filename) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path)], subject: 'Focus Forest – $filename');
  }
}
