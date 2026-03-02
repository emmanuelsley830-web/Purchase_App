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
        foregroundColor: const Color.fromARGB(255, 255, 255, 255),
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
        color: const Color.fromARGB(255, 44, 45, 46),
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
                  ? const Color.fromARGB(255, 255, 255, 255)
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
