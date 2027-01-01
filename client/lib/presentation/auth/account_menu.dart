import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sptm_client/application/account_management/account_management.dart';
import 'package:sptm_client/presentation/widgets/widgets.dart';

/// Shows who is signed in and lets them sign out, or offers to sign in while
/// working offline.
class AccountMenu extends StatefulWidget {
  const AccountMenu({super.key, required this.authService});

  final AuthService authService;

  @override
  State<AccountMenu> createState() => _AccountMenuState();
}

class _AccountMenuState extends State<AccountMenu> {
  User? _user;

  @override
  void initState() {
    super.initState();
    unawaited(_loadUser());
  }

  Future<void> _loadUser() async {
    final user = await widget.authService.getCurrentUser();
    if (mounted) {
      setState(() => _user = user);
    }
  }

  Future<void> _signOut() async {
    final deleteLocalData = await showDialog<bool>(
      context: context,
      builder: (_) => _SignOutDialog(
        pendingCount: widget.authService.getSyncStatus().pendingCount,
      ),
    );
    if (deleteLocalData != null && mounted) {
      await runAction(
        context,
        () => widget.authService.logOut(deleteLocalData: deleteLocalData),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isSignedIn = widget.authService.isAuthenticated();
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Account',
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text(
            isSignedIn && user != null
                ? '${user.name}\n${user.email}'
                : 'Working offline',
          ),
        ),
        if (isSignedIn)
          PopupMenuItem(value: _signOut, child: const Text('Sign out'))
        else
          PopupMenuItem(
            // Leads back to the login, which keeps the data.
            value: () => runAction(context, widget.authService.logOut),
            child: const Text('Sign in'),
          ),
      ],
    );
  }
}

/// Returns whether to delete the local data, or null if the user cancels.
class _SignOutDialog extends StatefulWidget {
  const _SignOutDialog({required this.pendingCount});

  final int pendingCount;

  @override
  State<_SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends State<_SignOutDialog> {
  var _deleteLocalData = false;

  @override
  Widget build(BuildContext context) {
    final count = widget.pendingCount;
    return AlertDialog(
      title: const Text('Sign out?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const Text('Your data stays on this device for the next sign-in.'),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _deleteLocalData,
              onChanged: (value) => setState(() => _deleteLocalData = value!),
              title: const Text('Also delete local data from this device'),
            ),
            if (_deleteLocalData)
              Text(
                count == 0
                    ? 'Appointments exist only on this device and will be lost.'
                    : 'Appointments and $count '
                          '${count == 1 ? 'change' : 'changes'} that the '
                          'server has not received yet will be lost.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_deleteLocalData),
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}
