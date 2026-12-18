import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/dates.dart';
import '../../core/theme.dart';
import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import '../widgets/common.dart';
import '../widgets/loader.dart';

const _lastBackupKey = 'last_backup_at';

/// Save all data to a file the owner keeps in a phone folder, or on
/// WhatsApp, Drive or email,
/// and restore it on this or another phone.
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  Future<void> _backedUp() async {
    final store = context.read<AppStore>();
    await store.settings.set(_lastBackupKey, Dates.today());
    store.changed();
    if (mounted) showMessage(context, context.l10n.backupSaved);
  }

  /// Saves the file into a folder the owner picks (Downloads or any other),
  /// through Android's own "save to" screen, so no storage permission is needed.
  Future<void> _saveToPhone() async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final saved = await FilePicker.saveFile(
        dialogTitle: l.chooseBackupFolder,
        fileName: backupFileName(),
        bytes: utf8.encode(await store.backup.export()),
        mimeType: 'application/json',
      );
      if (saved != null) await _backedUp();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Sends the file to WhatsApp, Google Drive, email and so on.
  Future<void> _share() async {
    final store = context.read<AppStore>();
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final file = await writeBackupFile(store, await getTemporaryDirectory());
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: l.backupShareSubject(store.shop?.oneLineName ?? l.appTitle),
      ));
      if (result.status == ShareResultStatus.success) await _backedUp();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    try {
      await restoreFromFile(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.backupRestore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.saveBackup, style: text.titleMedium),
                  const SizedBox(height: 6),
                  Text(l.saveBackupHint, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Loader<String?>(
                    load: () => store.settings.get(_lastBackupKey),
                    builder: (context, last) => Text(
                      last == null ? l.noBackupYet : l.lastBackup(Dates.friendly(last, l)),
                      style: text.bodySmall?.copyWith(
                        color: last == null ? StockColors.low(scheme) : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _busy ? null : _saveToPhone,
                    icon: const Icon(Icons.save_alt),
                    label: Text(l.saveBackupButton),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _share,
                    icon: const Icon(Icons.share_outlined),
                    label: Text(l.shareBackupButton),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.restoreBackup, style: text.titleMedium),
                  const SizedBox(height: 6),
                  Text(l.restoreBackupHint, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restore,
                    icon: const Icon(Icons.settings_backup_restore),
                    label: Text(l.restoreBackupButton),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Stockora-backup-2026-12-18-1430.json".
String backupFileName({String prefix = 'Stockora-backup'}) {
  final stamp = DateTime.now();
  return '$prefix-${Dates.toStore(stamp)}-'
      '${stamp.hour.toString().padLeft(2, '0')}${stamp.minute.toString().padLeft(2, '0')}.json';
}

/// Writes the backup JSON into [dir] and returns the file.
Future<File> writeBackupFile(AppStore store, Directory dir, {String prefix = 'Stockora-backup'}) async {
  final file = File(p.join(dir.path, backupFileName(prefix: prefix)));
  await file.writeAsString(await store.backup.export());
  return file;
}

/// Lets the user pick a backup file, shows what is in it, and replaces all
/// data after they confirm. A copy of the current data is kept in the app's
/// own folder first, in case the wrong file was chosen.
Future<void> restoreFromFile(BuildContext context) async {
  final store = context.read<AppStore>();
  final l = context.l10n;
  try {
    final files = await FilePicker.pickFiles(dialogTitle: l.chooseBackupFile);
    if (files.isEmpty || !context.mounted) return;
    final backup = await store.backup.parse(await files.first.xFile.readAsString());
    if (!context.mounted) return;
    final info = backup.info;
    final hasData = store.shop != null;
    final ok = await confirm(
      context,
      title: l.restoreQ,
      message: [
        l.backupFrom(Dates.display(Dates.toStore(info.createdAt), l), info.shopName ?? '—'),
        l.backupContents(info.products, info.purchases, info.sales),
        if (hasData) l.restoreReplaces,
      ].join('\n\n'),
      confirmLabel: l.restoreButton,
      destructive: hasData,
    );
    if (!ok || !context.mounted) return;
    if (hasData) {
      await writeBackupFile(store, await getApplicationDocumentsDirectory(), prefix: 'before-restore');
    }
    await store.restoreBackup(backup);
    if (!context.mounted) return;
    showMessage(context, l.restoreDone);
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}
