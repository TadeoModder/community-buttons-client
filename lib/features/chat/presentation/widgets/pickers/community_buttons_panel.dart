
import 'dart:async';

import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';
import 'package:fluxer_app/material_ui.dart';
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
        final Uri? uri = parseExternalLinkUri(button.value ?? '');

        if (uri == null ||
            (uri.scheme != 'https' && uri.scheme != 'http') ||
            uri.host.isEmpty ||
            uri.userInfo.isNotEmpty) {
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
          builder: (dialogContext) {
            return AlertDialog(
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
            );
          },
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.layout;
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.55,
        decoration: BoxDecoration(
          color: colors.backgroundSecondaryAlt,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(layout.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.textTertiary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: layout.s3),
              Text(
                'Community Buttons',
                style: context.textStyles.channelName.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: layout.s2),
              Expanded(
                child: buttons.isEmpty
                    ? Center(
                        child: Text(
                          'No hay botones disponibles.',
                          style: context.textStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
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
                                unawaited(
                                  _executeAction(context, button),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
