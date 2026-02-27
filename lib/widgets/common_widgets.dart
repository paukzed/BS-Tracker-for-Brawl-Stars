import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

Widget statCol(String l, String v) => Column(
      children: [
        Text(
          v,
          style: const TextStyle(
            color: C.gold,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(l, style: const TextStyle(color: C.grey, fontSize: 10)),
      ],
    );

Widget brawlerImg(int id, {double s = 50}) => CachedNetworkImage(
      imageUrl: 'https://cdn.brawlify.com/brawlers/borderless/$id.png',
      height: s,
      width: s,
      placeholder: (_, __) => SizedBox(width: s, height: s),
      errorWidget: (_, __, ___) =>
          Icon(Icons.person, color: C.grey, size: s * 0.8),
    );

Widget profileIcon(int id, {double s = 50}) => CachedNetworkImage(
      imageUrl: 'https://cdn.brawlify.com/profile-icons/regular/$id.png',
      height: s,
      width: s,
      fit: BoxFit.contain,
      placeholder: (_, __) => SizedBox(width: s, height: s),
      errorWidget: (_, __, ___) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: C.gold.withOpacity(0.2),
          borderRadius: BorderRadius.circular(s / 4),
          border: Border.all(color: C.gold.withOpacity(0.5)),
        ),
        child: Icon(Icons.person, color: C.gold, size: s * 0.6),
      ),
    );

Widget styledCard({
  required Widget child,
  EdgeInsets? padding,
  EdgeInsets? margin,
}) =>
    Container(
      margin: margin ?? EdgeInsets.zero,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.cardBorder, width: 1),
      ),
      child: child,
    );

Widget modeIconNet(String? url, {double s = 32}) {
  if (url == null || url.isEmpty) {
    return Icon(Icons.sports_esports, color: C.gold, size: s);
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: CachedNetworkImage(
      imageUrl: url,
      width: s,
      height: s,
      placeholder: (_, __) => SizedBox(width: s, height: s),
      errorWidget: (_, __, ___) =>
          Icon(Icons.sports_esports, color: C.gold, size: s),
    ),
  );
}

