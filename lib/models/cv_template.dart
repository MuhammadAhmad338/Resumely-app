import 'package:flutter/material.dart';

enum TemplateLayout { classic, modern, sidebar, minimal, executive, creative }

class CvTemplate {
  const CvTemplate(
    this.id,
    this.name,
    this.accent,
    this.layout, {
    this.serif = false,
    this.isPremium = false,
    this.tag,
  });

  final String id;
  final String name;
  final Color accent;
  final TemplateLayout layout;
  final bool serif;
  final bool isPremium;
  final String? tag;

  /// Font used on the CV itself (preview + exported PDF), kept separate
  /// from the app UI font. Serif templates use EB Garamond (a free Garamond
  /// revival); all others use Roboto.
  String get fontFamily => serif ? 'EBGaramond' : 'Roboto';
}

const cvTemplates = <CvTemplate>[
  // ---- CLASSIC (FREE & PREMIUM) ----
  CvTemplate(
    'classic-navy',
    'Classic Navy',
    Color(0xFF173B57),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-slate',
    'Classic Slate',
    Color(0xFF3E4C59),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-wine',
    'Classic Wine',
    Color(0xFF7B2942),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-forest',
    'Classic Forest',
    Color(0xFF285943),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-ink',
    'Classic Ink',
    Color(0xFF202124),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-bronze',
    'Classic Bronze',
    Color(0xFF8A5A2B),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-indigo',
    'Classic Indigo',
    Color(0xFF3949AB),
    TemplateLayout.classic,
    serif: true,
  ),
  CvTemplate(
    'classic-gold-elite',
    'Imperial Gold',
    Color(0xFF9E782F),
    TemplateLayout.classic,
    serif: true,
    isPremium: true,
    tag: 'Elite',
  ),
  CvTemplate(
    'classic-oxford',
    'Oxford Academic',
    Color(0xFF0C2340),
    TemplateLayout.classic,
    serif: true,
    isPremium: true,
    tag: 'Ivy League',
  ),

  // ---- MODERN (FREE & PREMIUM) ----
  CvTemplate(
    'modern-blue',
    'Modern Blue',
    Color(0xFF2563EB),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-teal',
    'Modern Teal',
    Color(0xFF0F766E),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-coral',
    'Modern Coral',
    Color(0xFFE35D6A),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-violet',
    'Modern Violet',
    Color(0xFF7C3AED),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-amber',
    'Modern Amber',
    Color(0xFFD97706),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-rose',
    'Modern Rose',
    Color(0xFFBE185D),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-mint',
    'Modern Mint',
    Color(0xFF059669),
    TemplateLayout.modern,
  ),
  CvTemplate(
    'modern-cyber-neon',
    'Cybertech Pro',
    Color(0xFF0EA5E9),
    TemplateLayout.modern,
    isPremium: true,
    tag: 'Tech',
  ),
  CvTemplate(
    'modern-aurora',
    'Aurora Gradient',
    Color(0xFF6366F1),
    TemplateLayout.modern,
    isPremium: true,
    tag: 'Popular',
  ),
  CvTemplate(
    'modern-sunset',
    'Silicon Sunset',
    Color(0xFFEA580C),
    TemplateLayout.modern,
    isPremium: true,
    tag: 'Design',
  ),

  // ---- SIDEBAR (FREE & PREMIUM) ----
  CvTemplate(
    'sidebar-ocean',
    'Ocean Sidebar',
    Color(0xFF075985),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-charcoal',
    'Charcoal Sidebar',
    Color(0xFF374151),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-plum',
    'Plum Sidebar',
    Color(0xFF6B365F),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-sage',
    'Sage Sidebar',
    Color(0xFF52796F),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-ruby',
    'Ruby Sidebar',
    Color(0xFF9F1239),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-cobalt',
    'Cobalt Sidebar',
    Color(0xFF1D4ED8),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-graphite',
    'Graphite Sidebar',
    Color(0xFF27272A),
    TemplateLayout.sidebar,
  ),
  CvTemplate(
    'sidebar-nordic-frost',
    'Nordic Frost',
    Color(0xFF0284C7),
    TemplateLayout.sidebar,
    isPremium: true,
    tag: 'Clean',
  ),
  CvTemplate(
    'sidebar-emerald-luxe',
    'Emerald Royale',
    Color(0xFF047857),
    TemplateLayout.sidebar,
    isPremium: true,
    tag: 'VIP',
  ),

  // ---- NEW LAYOUT: MINIMAL (PREMIUM) ----
  CvTemplate(
    'minimal-swiss-mono',
    'Swiss Monochrome',
    Color(0xFF111827),
    TemplateLayout.minimal,
    isPremium: true,
    tag: 'Minimal',
  ),
  CvTemplate(
    'minimal-scandi-sand',
    'Scandi Studio',
    Color(0xFF78716C),
    TemplateLayout.minimal,
    isPremium: true,
    tag: 'Artistic',
  ),

  // ---- NEW LAYOUT: EXECUTIVE (PREMIUM) ----
  CvTemplate(
    'executive-c-suite',
    'C-Suite Executive',
    Color(0xFF1E293B),
    TemplateLayout.executive,
    serif: true,
    isPremium: true,
    tag: 'Executive',
  ),
  CvTemplate(
    'executive-wallstreet',
    'Wall Street Premier',
    Color(0xFF15294A),
    TemplateLayout.executive,
    serif: true,
    isPremium: true,
    tag: 'Finance',
  ),

  // ---- NEW LAYOUT: CREATIVE (PREMIUM) ----
  CvTemplate(
    'creative-studio-magenta',
    'Creative Director',
    Color(0xFFDB2777),
    TemplateLayout.creative,
    isPremium: true,
    tag: 'Creative',
  ),
  CvTemplate(
    'creative-tokyo-night',
    'Tokyo Night',
    Color(0xFF4F46E5),
    TemplateLayout.creative,
    isPremium: true,
    tag: 'Modern',
  ),
];
