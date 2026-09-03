import 'package:flutter/material.dart';

enum TemplateLayout { classic, modern, sidebar }

class CvTemplate {
  const CvTemplate(
    this.id,
    this.name,
    this.accent,
    this.layout, {
    this.serif = false,
  });
  final String id;
  final String name;
  final Color accent;
  final TemplateLayout layout;
  final bool serif;
}

const cvTemplates = <CvTemplate>[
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
];
