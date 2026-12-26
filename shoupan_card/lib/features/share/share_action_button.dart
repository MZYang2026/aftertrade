import 'package:flutter/material.dart';

import '../../theme/tokens.dart';

/// 分享页底部的胶囊按钮：「存到相册」（描边）/「分享给朋友」（墨黑填充）。
///
/// 盘后卡分享页与周月报出图共用同一套样式与 key 约定：
/// [buttonKey] 挂在可点区域上（测试 / 走查按它找按钮），
/// [anchorKey] 挂在按钮容器上（iPad 分享气泡的锚点矩形）。
class ShareActionButton extends StatelessWidget {
  const ShareActionButton({
    super.key,
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.filled,
    required this.busy,
    required this.onTap,
    this.anchorKey,
  });

  final Key buttonKey;

  /// iPad 分享气泡的锚点（只挂在「分享给朋友」上）
  final Key? anchorKey;
  final String label;
  final IconData icon;
  final bool filled;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = filled
        ? Paper.paper.withValues(alpha: enabled ? 1 : .6)
        : (enabled ? Paper.ink : Paper.ink3);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: anchorKey,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled
                ? (enabled ? Paper.dark : const Color(0xFF6B645B))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            border: filled
                ? null
                : Border.all(
                    color: enabled ? Paper.outlineStrong : Paper.hairline,
                    width: 1.2,
                  ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.8, color: fg),
                )
              else
                Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
