import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_store.dart';
import 'common.dart';

/// Loads data with [load] and rebuilds with [builder]. Reloads whenever the
/// store's revision changes (any data write) or [deps] change, and keeps
/// showing the previous data while reloading, so lists don't flicker.
class Loader<T> extends StatefulWidget {
  const Loader({
    super.key,
    required this.load,
    required this.builder,
    this.deps = const [],
  });

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final List<Object?> deps;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  T? _data;
  bool _hasData = false;
  Object? _error;
  int _token = 0;
  int? _revision;
  List<Object?> _deps = const [];

  void _fetch() {
    final token = ++_token;
    widget.load().then(
      (value) {
        if (!mounted || token != _token) return;
        setState(() {
          _data = value;
          _hasData = true;
          _error = null;
        });
      },
      onError: (Object e) {
        if (!mounted || token != _token) return;
        setState(() => _error = e);
      },
    );
  }

  bool _depsChanged() {
    if (_deps.length != widget.deps.length) return true;
    for (var i = 0; i < _deps.length; i++) {
      if (_deps[i] != widget.deps[i]) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final revision = context.select<AppStore, int>((s) => s.revision);
    if (revision != _revision || _depsChanged()) {
      _revision = revision;
      _deps = List.of(widget.deps);
      _fetch();
    }
    if (_error != null && !_hasData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '${context.l10n.somethingWrongShort}\n${errorText(context.l10n, _error!)}',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (!_hasData) {
      return const Center(child: CircularProgressIndicator());
    }
    return widget.builder(context, _data as T);
  }
}
