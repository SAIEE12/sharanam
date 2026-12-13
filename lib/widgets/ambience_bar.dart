import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/colors.dart';
import '../core/strings.dart';
import '../state/audio_controller.dart';
import '../state/settings_provider.dart';

class AmbienceBar extends ConsumerWidget {
  const AmbienceBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final musicEnabled = ref.watch(settingsProvider.select((s) => s.musicEnabled));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(
            musicEnabled ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            color: colors.icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.ambience,
                  style: TextStyle(
                    fontFamily: 'NotoSansTelugu',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: colors.text,
                  ),
                ),
                Text(
                  AppStrings.ambienceNote,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'NotoSansTelugu',
                    fontSize: 12,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: musicEnabled,
            activeColor: colors.onAccent,
            activeTrackColor: colors.accent,
            onChanged: (val) =>
                ref.read(audioControllerProvider).setEnabled(val),
          ),
        ],
      ),
    );
  }
}
