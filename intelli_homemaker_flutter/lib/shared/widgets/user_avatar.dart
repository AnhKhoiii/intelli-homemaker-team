import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import '../utils/app_image_cache.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.appUserId,
    this.isCurrentUser = false,
    this.avatarBytes,
    this.radius = 28,
    this.fallbackText,
    this.fallbackIcon,
    this.backgroundColor,
    this.foregroundColor,
  });

  final int? appUserId;
  final bool isCurrentUser;
  final Uint8List? avatarBytes;
  final double radius;
  final String? fallbackText;
  final IconData? fallbackIcon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  Widget _buildFallback() {
    final bg = backgroundColor ?? AppColors.primaryContainer;
    final fg = foregroundColor ?? AppColors.primary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: fallbackText != null && fallbackText!.isNotEmpty
          ? Text(
              fallbackText!,
              style: TextStyle(
                fontSize: radius * 0.75,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            )
          : Icon(
              fallbackIcon ?? Icons.person_outline_rounded,
              color: fg,
              size: radius * 1.1,
            ),
    );
  }

  Widget _buildWithImage(Uint8List bytes) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? AppColors.primaryContainer,
      backgroundImage: MemoryImage(bytes),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (avatarBytes != null) {
      return _buildWithImage(avatarBytes!);
    }

    if (isCurrentUser) {
      return ValueListenableBuilder<Uint8List?>(
        valueListenable: AppImageCache.myAvatarNotifier,
        builder: (context, cached, _) {
          if (cached != null) {
            return _buildWithImage(cached);
          }
          return FutureBuilder<Uint8List?>(
            future: AppImageCache.getMyAvatar(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return _buildWithImage(snapshot.data!);
              }
              return _buildFallback();
            },
          );
        },
      );
    }

    if (appUserId != null) {
      return FutureBuilder<Uint8List?>(
        future: AppImageCache.getUserAvatar(appUserId),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            return _buildWithImage(snapshot.data!);
          }
          return _buildFallback();
        },
      );
    }

    return _buildFallback();
  }
}
