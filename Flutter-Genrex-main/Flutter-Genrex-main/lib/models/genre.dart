import 'package:flutter/material.dart';

class Genre {
  final String id;
  final String name;
  final String icon;
  final List<Color> colors;

  Genre({
    required this.id,
    required this.name,
    required this.icon,
    required this.colors,
  });

  factory Genre.fromJson(Map<String, dynamic> json) {
    // Handle both API response and custom genre creation
    final genreName = json['name'] ?? json['id'] ?? 'Unknown';
    final genreId = json['id']?.toString() ?? genreName;

    return Genre(
      id: genreId,
      name: genreName,
      icon: _getIconForGenre(genreName),
      colors: _getColorsForGenre(genreName),
    );
  }

  static String _getIconForGenre(String genreName) {
    final name = genreName.toLowerCase();
    
    // Indian & Asian genres
    if (name.contains('bollywood')) return '🎬';
    if (name.contains('indian')) return '🇮🇳';
    if (name.contains('asian')) return '🌏';
    if (name.contains('oriental')) return '🏮';
    if (name.contains('ethnic')) return '🪘';
    if (name.contains('classical') || name.contains('carnatic') || name.contains('hindustani')) return '🎶';
    if (name.contains('bhangra')) return '🥁';
    if (name.contains('devotional') || name.contains('sufi') || name.contains('qawwali')) return '🙏';
    if (name.contains('punjabi')) return '🎵';
    if (name.contains('tamil') || name.contains('kollywood')) return '🎬';
    if (name.contains('telugu') || name.contains('tollywood')) return '🎥';
    if (name.contains('ghazal')) return '🎤';
    if (name.contains('malayalam')) return '🎭';
    if (name.contains('bengali')) return '🎨';
    if (name.contains('marathi')) return '🎪';
    
    // International genres
    if (name.contains('world')) return '🌍';
    if (name.contains('electronic')) return '🎹';
    if (name.contains('rock')) return '🎸';
    if (name.contains('jazz')) return '🎺';
    if (name.contains('pop')) return '✨';
    if (name.contains('classical')) return '🎻';
    if (name.contains('hip hop') || name.contains('hiphop') || name.contains('rap')) return '🎤';
    if (name.contains('metal')) return '⚡';
    if (name.contains('folk')) return '🪕';
    if (name.contains('ambient') || name.contains('chillout') || name.contains('lounge')) return '🌙';
    if (name.contains('blues')) return '🎷';
    if (name.contains('country')) return '🤠';
    if (name.contains('reggae')) return '🌴';
    if (name.contains('soul') || name.contains('funk')) return '🎵';
    if (name.contains('dance') || name.contains('techno') || name.contains('house') || name.contains('trance')) return '💿';
    if (name.contains('acoustic')) return '🎸';
    
    return '🎵'; // Default icon
  }

  static List<Color> _getColorsForGenre(String genreName) {
    final name = genreName.toLowerCase();
    
    // Indian genres - vibrant colors
    if (name.contains('bollywood')) {
      return [const Color(0xFFFF6B6B), const Color(0xFFFFA500)];
    }
    if (name.contains('classical') || name.contains('carnatic') || name.contains('hindustani')) {
      return [const Color(0xFF6366F1), const Color(0xFF9333EA)];
    }
    if (name.contains('bhangra') || name.contains('punjabi')) {
      return [const Color(0xFFFBBF24), const Color(0xFFEF4444)];
    }
    if (name.contains('devotional') || name.contains('sufi')) {
      return [const Color(0xFFFBBF24), const Color(0xFFFF9933)];
    }
    if (name.contains('tamil') || name.contains('kollywood')) {
      return [const Color(0xFFDC2626), const Color(0xFFFBBF24)];
    }
    if (name.contains('telugu') || name.contains('tollywood')) {
      return [const Color(0xFF059669), const Color(0xFFFBBF24)];
    }
    if (name.contains('indian')) {
      return [const Color(0xFFFF9933), const Color(0xFF138808), const Color(0xFF000080)];
    }
    
    // International genres
    if (name.contains('electronic')) {
      return [const Color(0xFF8B5CF6), const Color(0xFFEC4899)];
    }
    if (name.contains('rock')) {
      return [const Color(0xFFEF4444), const Color(0xFFF97316)];
    }
    if (name.contains('jazz')) {
      return [const Color(0xFF3B82F6), const Color(0xFF06B6D4)];
    }
    if (name.contains('pop')) {
      return [const Color(0xFFEC4899), const Color(0xFFF43F5E)];
    }
    if (name.contains('classical')) {
      return [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
    }
    if (name.contains('hip hop') || name.contains('rap')) {
      return [const Color(0xFF8B5CF6), const Color(0xFF6366F1)];
    }
    if (name.contains('metal')) {
      return [const Color(0xFFDC2626), const Color(0xFF991B1B)];
    }
    if (name.contains('folk')) {
      return [const Color(0xFF10B981), const Color(0xFF059669)];
    }
    if (name.contains('ambient')) {
      return [const Color(0xFF64748B), const Color(0xFF3B82F6)];
    }
    
    // Default gradient
    return [const Color(0xFF8B5CF6), const Color(0xFFEC4899)];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}