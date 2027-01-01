import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Shows whether the data is synchronized, and lets the user do it now.
class SyncStatusCard extends StatefulWidget {
  const SyncStatusCard({super.key, required this.authService});

  final AuthService authService;

  @override
  State<SyncStatusCard> createState() => _SyncStatusCardState();
}

class _SyncStatusCardState extends State<SyncStatusCard>
    implements AuthChangedListener {
  @override
  void initState() {
    super.initState();
    widget.authService.subscribe(this);
  }

  @override
  void dispose() {
    widget.authService.unsubscribe(this);
    super.dispose();
  }

  @override
  void onAuthChanged() => setState(() {});

  @override
  void onSyncCompleted(SyncResult result) {}

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSignedIn = widget.authService.isAuthenticated();
    final status = widget.authService.getSyncStatus();
    final conflictCount = status.conflictNotices.length;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Sync status',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: _IconText(
                      icon: isSignedIn
                          ? _iconOf(status.state)
                          : Icons.cloud_off_outlined,
                      text: isSignedIn
                          ? _describe(status)
                          : 'Offline mode: your data stays on this device',
                    ),
                  ),
                  if (isSignedIn)
                    FilledButton.tonalIcon(
                      onPressed: status.state == SyncState.syncing
                          ? null
                          : () => runAction(
                              context,
                              widget.authService.requestSync,
                            ),
                      icon: const Icon(Icons.sync),
                      label: const Text('Sync now'),
                    ),
                ],
              ),
              if (isSignedIn &&
                  status.state == SyncState.error &&
                  status.lastError != null)
                Text(status.lastError!, style: TextStyle(color: colors.error)),
              if (conflictCount > 0) _buildConflicts(status.conflictNotices),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConflicts(List<SyncConflictNotice> notices) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    children: [
      _IconText(
        icon: Icons.info_outline,
        text: notices.length == 1
            ? '1 change was replaced by a newer one from another device'
            : '${notices.length} changes were replaced by newer ones from '
                  'another device',
      ),
      Wrap(
        children: [
          TextButton(
            onPressed: () => _showConflicts(notices),
            child: const Text('Show details'),
          ),
          TextButton(
            onPressed: widget.authService.dismissConflictNotices,
            child: const Text('Dismiss'),
          ),
        ],
      ),
    ],
  );

  Future<void> _showConflicts(List<SyncConflictNotice> notices) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replaced changes'),
          content: SizedBox(
            width: 400,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final notice in notices)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(notice.label ?? _nameOf(notice.tableName)),
                    subtitle: Text(
                      '${_nameOf(notice.tableName)} · changed here '
                      '${formatDateTime(notice.localUpdatedAt)}, on another '
                      'device ${formatDateTime(notice.remoteUpdatedAt)}',
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );

  static String _nameOf(String tableName) => switch (tableName) {
    'user_account' => 'Weekly Review settings',
    'focus_area' => 'Focus Area',
    'task' => 'Task',
    'subtask' => 'Subtask',
    'checklist_item' => 'Checklist item',
    'context' => 'Context',
    'task_context' => 'Context of a task',
    'inbox_item' => 'Inbox item',
    'time_spent_entry' => 'Logged time',
    _ => 'Entry',
  };

  static IconData _iconOf(SyncState state) => switch (state) {
    SyncState.idle => Icons.cloud_done_outlined,
    SyncState.syncing => Icons.cloud_sync_outlined,
    SyncState.offline => Icons.cloud_off_outlined,
    SyncState.error || SyncState.sessionExpired => Icons.error_outline,
  };

  static String _describe(SyncStatus status) {
    final lastSyncAt = status.lastSyncAt;
    final pending = status.pendingCount;
    return switch (status.state) {
      SyncState.syncing => 'Syncing...',
      SyncState.offline => 'Offline ($pending pending)',
      SyncState.error => 'Sync failed ($pending pending)',
      SyncState.sessionExpired => 'Signed out',
      SyncState.idle when lastSyncAt == null => 'Not synced yet',
      SyncState.idle when pending > 0 =>
        'Synced ${formatDateTime(lastSyncAt!)} ($pending pending)',
      SyncState.idle => 'Synced ${formatDateTime(lastSyncAt!)}',
    };
  }
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Icon(icon, size: 20),
      Flexible(child: Text(text)),
    ],
  );
}
