
import 'package:flutter/material.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';
import 'package:fluxer_app/shared/external_links/external_url_launcher.dart';
import 'package:fluxer_app/shared/utils/clipboard_utils.dart';

enum CommunityButtonAction {
  openUrl,
  copyText,
  showInfo,
}

class CommunityButton {
  const CommunityButton({
    required this.label,
    required this.action,
    this.value,
    this.description,
  });

  final String label;
  final CommunityButtonAction action;
  final String? value;
  final String? description;
}

class CommunityButtonsPanel extends StatelessWidget {
  const CommunityButtonsPanel({
    required this.buttons,
    super.key,
  });

  final List<CommunityButton> buttons;

  Future<void> _executeAction(
    BuildContext context,
    CommunityButton button,
  ) async {
    switch (button.action) {
      case CommunityButtonAction.openUrl:
        final String value = button.value ?? '';
        final Uri? uri = parseExternalLinkUri(value);

        if (uri == null ||
            (uri.scheme != 'https' && uri.scheme != 'http') ||
            uri.host.isEmpty) {
          return;
        }

        await openExternalUrl(uri);
        break;

      case CommunityButtonAction.copyText:
        final String value = button.value ?? '';

        if (value.isEmpty) return;

        await copyToClipboard(
          context: context,
          value: value,
        );
        break;

      case CommunityButtonAction.showInfo:
        if (!context.mounted) return;

        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(button.label),
            content: Text(
              button.description ?? 'No hay información disponible.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.layout;
    final colors = context.colors;

    return ColoredBox(
      color: colors.backgroundSecondaryAlt,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(layout.s3),
          child: buttons.isEmpty
              ? Center(
                  child: Text(
                    'No hay Community Buttons disponibles.',
                    style: context.textStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: buttons.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(height: layout.s2),
                  itemBuilder: (context, index) {
                    final button = buttons[index];

                    return SizedBox(
                      width: double.infinity,
                      child: FluxerButton.secondary(
                        label: button.label,
                        size: FluxerButtonSize.large,
                        onPressed: () {
                          _executeAction(context, button);
                        },
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
