import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/features/notices/domain/api_debug_controls.dart';
import 'package:notice_board/l10n/locale_keys.g.dart';

/// Opens the debug panel (D-03). Only debug builds have [controls].
Future<void> showDebugPanel(BuildContext context, ApiDebugControls controls) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _DebugPanel(controls: controls),
  );
}

class _DebugPanel extends StatefulWidget {
  const _DebugPanel({required this.controls});

  final ApiDebugControls controls;

  @override
  State<_DebugPanel> createState() => _DebugPanelState();
}

class _DebugPanelState extends State<_DebugPanel> {
  @override
  Widget build(BuildContext context) {
    final controls = widget.controls;
    final spacing = context.spacing;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: Semantics(
                header: true,
                child: Text(
                  LocaleKeys.debug_title.tr(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SwitchListTile(
              title: Text(LocaleKeys.debug_fail_next_load.tr()),
              value: controls.failNextLoad,
              onChanged: (on) => setState(() => controls.failNextLoad = on),
            ),
            SwitchListTile(
              title: Text(LocaleKeys.debug_fail_next_save.tr()),
              value: controls.failNextSave,
              onChanged: (on) => setState(() => controls.failNextSave = on),
            ),
            SwitchListTile(
              title: Text(LocaleKeys.debug_empty_next_load.tr()),
              value: controls.emptyNextLoad,
              onChanged: (on) => setState(() => controls.emptyNextLoad = on),
            ),
          ],
        ),
      ),
    );
  }
}
