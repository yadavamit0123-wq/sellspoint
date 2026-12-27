import 'package:eClassify/data/model/user/user_presence.dart';
import 'package:eClassify/ui/theme/theme_colors.dart';
import 'package:eClassify/ui/theme/theme_extensions.dart';
import 'package:eClassify/utils/extensions/lib/translate.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

class SellerStatusBadge extends StatelessWidget {
  const SellerStatusBadge({
    required this.presence,
    this.compact = false,
    super.key,
  });

  final UserPresence presence;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (!presence.hasStatus) return const SizedBox.shrink();

    if (presence.showOnline) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 8 : 10,
            height: compact ? 8 : 10,
            decoration: const BoxDecoration(
              color: Color(0xFF22C55E),
              shape: BoxShape.circle,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(
              'online'.translate(context),
              style: context.labelMedium.withColor(const Color(0xFF22C55E)),
            ),
          ],
        ],
      );
    }

    final label = presence.lastSeenLabel;
    if (label == null) return const SizedBox.shrink();

    return Text(
      '${'lastSeen'.translate(context)} ${_formatLastSeen(label)}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.labelMedium.withColor(context.mutedColor),
    );
  }

  String _formatLastSeen(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return value;
    return timeago.format(parsed.toLocal());
  }
}

class SellerOnlineDot extends StatelessWidget {
  const SellerOnlineDot({required this.presence, super.key});

  final UserPresence presence;

  @override
  Widget build(BuildContext context) {
    if (!presence.showOnline) return const SizedBox.shrink();
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: const Color(0xFF22C55E),
        shape: BoxShape.circle,
        border: Border.all(color: context.colorScheme.surface, width: 2),
      ),
    );
  }
}
