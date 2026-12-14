// Hairline Icons · MIT License
// Copyright (c) 2026 Hairline UI · https://hairlineui.com/icons
// Flutter port of `@hairline/icons` with 16 px & 20 px drawings and
// outline <-> solid active state transitions.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Holds the four SVG body definitions (`o20`, `s20`, `o16`, `s16`)
/// for a Hairline UI icon.
class HairlineIconData {
  const HairlineIconData({
    required this.o20,
    required this.s20,
    required this.o16,
    required this.s16,
  });

  final String o20;
  final String s20;
  final String o16;
  final String s16;
}

/// Selected professional icons from `@hairline/icons`.
abstract final class HairlineIcons {
  static const home = HairlineIconData(
    o20: r'<path d="M3.63 7.57 L6.82 4.91 C9.54 2.64 10.45 2.64 13.17 4.91 L16.36 7.57 C17.76 8.74 18 9.23 18 11.06 L18 13.33 C18 16.49 17.37 17 13.6 17 L6.4 17 C2.62 17 2 16.49 2 13.33 L2 11.06 C2 9.23 2.23 8.74 3.63 7.57 Z"/><path d="M7.86 14 L12.13 14"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M7.86 14 L12.13 14" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M3.63 7.57 L6.82 4.91 C9.54 2.64 10.45 2.64 13.17 4.91 L16.36 7.57 C17.76 8.74 18 9.23 18 11.06 L18 13.33 C18 16.49 17.37 17 13.6 17 L6.4 17 C2.62 17 2 16.49 2 13.33 L2 11.06 C2 9.23 2.23 8.74 3.63 7.57 Z" fill="currentColor"/></g>',
    o16: r'<path d="M3.02 5.60 L5.51 3.48 C7.64 1.66 8.35 1.66 10.48 3.48 L12.97 5.60 C14.06 6.54 14.25 6.93 14.25 8.4 L14.25 10.21 C14.25 13.24 13.76 13.75 10.81 13.75 L5.18 13.75 C2.23 13.75 1.75 13.24 1.75 10.21 L1.75 8.4 C1.75 6.93 1.93 6.54 3.02 5.60 Z"/><path d="M6.33 10.75 L9.66 10.75"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M6.33 10.75 L9.66 10.75" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M3.02 5.60 L5.51 3.48 C7.64 1.66 8.35 1.66 10.48 3.48 L12.97 5.60 C14.06 6.54 14.25 6.93 14.25 8.4 L14.25 10.21 C14.25 13.24 13.76 13.75 10.81 13.75 L5.18 13.75 C2.23 13.75 1.75 13.24 1.75 10.21 L1.75 8.4 C1.75 6.93 1.93 6.54 3.02 5.60 Z" fill="currentColor"/></g>',
  );

  static const utensils = HairlineIconData(
    o20: r'<path d="M5 2.16 L5 6.58 A2.08 2.08 0 0 0 9 6.58 L9 2.16 M7 2.16 L7 17.24 M15 17.24 L15 2.16 C12.6 3.2 12 6.32 12 9.44 C12 10.32 12.72 11 13.8 11 L15 11"/>',
    s20: r'<path d="M5 2.16 L5 6.58 A2.08 2.08 0 0 0 9 6.58 L9 2.16 M7 2.16 L7 17.24 M15 17.24 L15 2.16"/><path d="M5 5.4 L9 5.4 L9 6.58 A2.08 2.08 0 0 1 5 6.58 Z" fill="currentColor"/><path d="M15 2.16 C12.6 3.2 12 6.32 12 9.44 C12 10.32 12.72 11 13.8 11 L15 11 Z" fill="currentColor"/>',
    o16: r'<path d="M4.25 2.17 L4.25 5.71 A1.66 1.66 0 0 0 7.75 5.71 L7.75 2.17 M5.75 2.17 L5.75 14.24 M11.75 14.24 L11.75 2.17 C10.15 3.01 9.75 5.50 9.75 8.00 C9.75 8.70 10.23 9.25 10.95 9.25 L11.75 9.25"/>',
    s16: r'<path d="M4.25 2.17 L4.25 5.71 A1.66 1.66 0 0 0 7.75 5.71 L7.75 2.17 M5.75 2.17 L5.75 14.24 M11.75 14.24 L11.75 2.17"/><path d="M4.25 4.75 L7.75 4.75 L7.75 5.71 A1.66 1.66 0 0 1 4.25 5.71 Z" fill="currentColor"/><path d="M11.75 2.17 C10.15 3.01 9.75 5.50 9.75 8.00 C9.75 8.70 10.23 9.25 10.95 9.25 L11.75 9.25 Z" fill="currentColor"/>',
  );

  static const washingMachine = HairlineIconData(
    o20: r'<path d="M6.48 2 L13.51 2 C16.50 2 17 2.49 17 5.50 L17 14.37 C17 17.48 16.50 18 13.51 18 L6.48 18 C3.49 18 3 17.48 3 14.37 L3 5.50 C3 2.49 3.49 2 6.48 2 Z"/><path d="M5.5 5 L7.75 5"/><circle cx="14.25" cy="5" r="0.98" fill="currentColor" stroke="none"/><circle cx="10" cy="11.76" r="4.12"/><path d="M10 15.92 A2.06 2.06 0 0 0 10 11.76 A2.06 2.06 0 0 1 10 7.6"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M5.5 5 L7.75 5" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="14.25" cy="5" r="1.08" fill="#000"/><circle cx="10" cy="11.76" r="4.28" fill="#000"/></mask><g mask="url(#__ID__0)"><path d="M6.48 2 L13.51 2 C16.50 2 17 2.49 17 5.50 L17 14.37 C17 17.48 16.50 18 13.51 18 L6.48 18 C3.49 18 3 17.48 3 14.37 L3 5.50 C3 2.49 3.49 2 6.48 2 Z" fill="currentColor"/></g><path d="M10 15.92 A2.06 2.06 0 0 0 10 11.76 A2.06 2.06 0 0 1 10 7.6"/>',
    o16: r'<path d="M5.11 1.75 L10.88 1.75 C13.34 1.75 13.75 2.16 13.75 4.64 L13.75 11.46 C13.75 13.85 13.34 14.25 10.88 14.25 L5.11 14.25 C2.65 14.25 2.25 13.85 2.25 11.46 L2.25 4.64 C2.25 2.16 2.65 1.75 5.11 1.75 Z"/><path d="M4.30 4.25 L6.15 4.25"/><circle cx="11.49" cy="4.25" r="1" fill="currentColor" stroke="none"/><circle cx="8" cy="9.45" r="3.30"/><path d="M8 12.65 A1.65 1.65 0 0 0 8 9.45 A1.65 1.65 0 0 1 8 6.25"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M4.30 4.25 L6.15 4.25" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/><circle cx="11.49" cy="4.25" r="1" fill="#000"/><circle cx="8" cy="9.45" r="3.42" fill="#000"/></mask><g mask="url(#__ID__0)"><path d="M5.11 1.75 L10.88 1.75 C13.34 1.75 13.75 2.16 13.75 4.64 L13.75 11.46 C13.75 13.85 13.34 14.25 10.88 14.25 L5.11 14.25 C2.65 14.25 2.25 13.85 2.25 11.46 L2.25 4.64 C2.25 2.16 2.65 1.75 5.11 1.75 Z" fill="currentColor"/></g><path d="M8 12.65 A1.65 1.65 0 0 0 8 9.45 A1.65 1.65 0 0 1 8 6.25"/>',
  );

  static const idCard = HairlineIconData(
    o20: r'<path d="M6.65 4 L13.35 4 C17.34 4 18 4.66 18 8.65 L18 12.10 C18 16.30 17.34 17 13.35 17 L6.65 17 C2.66 17 2 16.30 2 12.10 L2 8.65 C2 4.66 2.66 4 6.65 4 Z"/><circle cx="7" cy="8.75" r="1.75"/><path d="M4.5 13.57 C4.9 12.31 5.85 11.76 7 11.76 C8.15 11.76 9.1 12.31 9.5 13.57"/><path d="M12 9 L15 9 M12 12 L14 12"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M5.25 8.75 A1.75 1.75 0 1 0 8.75 8.75 A1.75 1.75 0 1 0 5.25 8.75 Z" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M4.5 13.57 C4.9 12.31 5.85 11.76 7 11.76 C8.15 11.76 9.1 12.31 9.5 13.57" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 9 L15 9 M12 12 L14 12" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M6.65 4 L13.35 4 C17.34 4 18 4.66 18 8.65 L18 12.10 C18 16.30 17.34 17 13.35 17 L6.65 17 C2.66 17 2 16.30 2 12.10 L2 8.65 C2 4.66 2.66 4 6.65 4 Z" fill="currentColor"/></g>',
    o16: r'<path d="M5.38 2.75 L10.61 2.75 C13.73 2.75 14.25 3.27 14.25 6.47 L14.25 9.33 C14.25 12.69 13.73 13.25 10.61 13.25 L5.38 13.25 C2.26 13.25 1.75 12.69 1.75 9.33 L1.75 6.47 C1.75 3.27 2.26 2.75 5.38 2.75 Z"/><circle cx="5.65" cy="6.55" r="1.4"/><path d="M3.70 10.51 C4.01 9.50 4.75 9.05 5.65 9.05 C6.55 9.05 7.29 9.50 7.60 10.51"/><path d="M9.56 6.75 L11.90 6.75 M9.56 9.25 L11.12 9.25"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M4.28 6.55 A1.4 1.4 0 1 0 7.02 6.55 A1.4 1.4 0 1 0 4.28 6.55 Z" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M3.70 10.51 C4.01 9.50 4.75 9.05 5.65 9.05 C6.55 9.05 7.29 9.50 7.60 10.51" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M9.56 6.75 L11.90 6.75 M9.56 9.25 L11.12 9.25" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M5.38 2.75 L10.61 2.75 C13.73 2.75 14.25 3.27 14.25 6.47 L14.25 9.33 C14.25 12.69 13.73 13.25 10.61 13.25 L5.38 13.25 C2.26 13.25 1.75 12.69 1.75 9.33 L1.75 6.47 C1.75 3.27 2.26 2.75 5.38 2.75 Z" fill="currentColor"/></g>',
  );

  static const shieldCheck = HairlineIconData(
    o20: r'<path d="M8.76 2.69 C9.49 2.21 10.50 2.21 11.23 2.69 C12.52 3.54 13.75 4.08 14.92 4.24 A2.13 2.13 0 0 1 17 6.37 L17 10 C17 13.84 14.36 16.4 11.23 17.84 C10.44 18.21 9.55 18.21 8.76 17.84 C5.63 16.4 3 13.84 3 10 L3 6.37 A2.13 2.13 0 0 1 5.07 4.24 C6.24 4.08 7.48 3.54 8.76 2.69 Z"/><path d="M7.2 10 L8.27 11.02 C8.76 11.49 9.55 11.49 10.04 11.02 L12.8 8.4"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M7.2 10 L8.27 11.02 C8.76 11.49 9.55 11.49 10.04 11.02 L12.8 8.4" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M8.76 2.69 C9.49 2.21 10.50 2.21 11.23 2.69 C12.52 3.54 13.75 4.08 14.92 4.24 A2.13 2.13 0 0 1 17 6.37 L17 10 C17 13.84 14.36 16.4 11.23 17.84 C10.44 18.21 9.55 18.21 8.76 17.84 C5.63 16.4 3 13.84 3 10 L3 6.37 A2.13 2.13 0 0 1 5.07 4.24 C6.24 4.08 7.48 3.54 8.76 2.69 Z" fill="currentColor"/></g>',
    o16: r'<path d="M7.07 2.15 C7.62 1.77 8.37 1.77 8.92 2.15 C9.89 2.83 10.81 3.26 11.69 3.39 A1.70 1.70 0 0 1 13.25 5.09 L13.25 8 C13.25 11.07 11.27 13.12 8.92 14.27 C8.33 14.57 7.66 14.57 7.07 14.27 C4.72 13.12 2.75 11.07 2.75 8 L2.75 5.09 A1.70 1.70 0 0 1 4.30 3.39 C5.18 3.26 6.11 2.83 7.07 2.15 Z"/><path d="M5.9 8 L6.70 8.82 C7.07 9.19 7.66 9.19 8.03 8.82 L10.1 6.72"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M5.9 8 L6.70 8.82 C7.07 9.19 7.66 9.19 8.03 8.82 L10.1 6.72" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M7.07 2.15 C7.62 1.77 8.37 1.77 8.92 2.15 C9.89 2.83 10.81 3.26 11.69 3.39 A1.70 1.70 0 0 1 13.25 5.09 L13.25 8 C13.25 11.07 11.27 13.12 8.92 14.27 C8.33 14.57 7.66 14.57 7.07 14.27 C4.72 13.12 2.75 11.07 2.75 8 L2.75 5.09 A1.70 1.70 0 0 1 4.30 3.39 C5.18 3.26 6.11 2.83 7.07 2.15 Z" fill="currentColor"/></g>',
  );

  static const qrCode = HairlineIconData(
    o20: r'<path d="M4.96 2.05 L4.96 2.05 C7.46 2.05 7.88 2.46 7.88 4.96 L7.88 4.96 C7.88 7.46 7.46 7.88 4.96 7.88 L4.96 7.88 C2.46 7.88 2.05 7.46 2.05 4.96 L2.05 4.96 C2.05 2.46 2.46 2.05 4.96 2.05 Z"/><path d="M15.03 2.05 L15.03 2.05 C17.53 2.05 17.94 2.46 17.94 4.96 L17.94 4.96 C17.94 7.46 17.53 7.88 15.03 7.88 L15.03 7.88 C12.53 7.88 12.11 7.46 12.11 4.96 L12.11 4.96 C12.11 2.46 12.53 2.05 15.03 2.05 Z"/><path d="M4.96 12.11 L4.96 12.11 C7.46 12.11 7.88 12.53 7.88 15.03 L7.88 15.03 C7.88 17.53 7.46 17.94 4.96 17.94 L4.96 17.94 C2.46 17.94 2.05 17.53 2.05 15.03 L2.05 15.03 C2.05 12.53 2.46 12.11 4.96 12.11 Z"/><circle cx="13.17" cy="13.17" r="1.16" fill="currentColor" stroke="none"/><circle cx="16.88" cy="13.17" r="1.16" fill="currentColor" stroke="none"/><circle cx="13.17" cy="16.88" r="1.16" fill="currentColor" stroke="none"/><circle cx="16.88" cy="16.88" r="1.16" fill="currentColor" stroke="none"/>',
    s20: r'<path d="M4.96 2.05 L4.96 2.05 C7.46 2.05 7.88 2.46 7.88 4.96 L7.88 4.96 C7.88 7.46 7.46 7.88 4.96 7.88 L4.96 7.88 C2.46 7.88 2.05 7.46 2.05 4.96 L2.05 4.96 C2.05 2.46 2.46 2.05 4.96 2.05 Z" fill="currentColor"/><path d="M15.03 2.05 L15.03 2.05 C17.53 2.05 17.94 2.46 17.94 4.96 L17.94 4.96 C17.94 7.46 17.53 7.88 15.03 7.88 L15.03 7.88 C12.53 7.88 12.11 7.46 12.11 4.96 L12.11 4.96 C12.11 2.46 12.53 2.05 15.03 2.05 Z" fill="currentColor"/><path d="M4.96 12.11 L4.96 12.11 C7.46 12.11 7.88 12.53 7.88 15.03 L7.88 15.03 C7.88 17.53 7.46 17.94 4.96 17.94 L4.96 17.94 C2.46 17.94 2.05 17.53 2.05 15.03 L2.05 15.03 C2.05 12.53 2.46 12.11 4.96 12.11 Z" fill="currentColor"/><circle cx="13.17" cy="13.17" r="1.16" fill="currentColor" stroke="none"/><circle cx="16.88" cy="13.17" r="1.16" fill="currentColor" stroke="none"/><circle cx="13.17" cy="16.88" r="1.16" fill="currentColor" stroke="none"/><circle cx="16.88" cy="16.88" r="1.16" fill="currentColor" stroke="none"/>',
    o16: r'<path d="M3.97 1.64 L3.97 1.64 C5.97 1.64 6.30 1.97 6.30 3.97 L6.30 3.97 C6.30 5.97 5.97 6.30 3.97 6.30 L3.97 6.30 C1.97 6.30 1.64 5.97 1.64 3.97 L1.64 3.97 C1.64 1.97 1.97 1.64 3.97 1.64 Z"/><path d="M12.02 1.64 L12.02 1.64 C14.02 1.64 14.35 1.97 14.35 3.97 L14.35 3.97 C14.35 5.97 14.02 6.30 12.02 6.30 L12.02 6.30 C10.02 6.30 9.69 5.97 9.69 3.97 L9.69 3.97 C9.69 1.97 10.02 1.64 12.02 1.64 Z"/><path d="M3.97 9.69 L3.97 9.69 C5.97 9.69 6.30 10.02 6.30 12.02 L6.30 12.02 C6.30 14.02 5.97 14.35 3.97 14.35 L3.97 14.35 C1.97 14.35 1.64 14.02 1.64 12.02 L1.64 12.02 C1.64 10.02 1.97 9.69 3.97 9.69 Z"/><circle cx="10.54" cy="10.54" r="1" fill="currentColor" stroke="none"/><circle cx="13.51" cy="10.54" r="1" fill="currentColor" stroke="none"/><circle cx="10.54" cy="13.51" r="1" fill="currentColor" stroke="none"/><circle cx="13.51" cy="13.51" r="1" fill="currentColor" stroke="none"/>',
    s16: r'<path d="M3.97 1.64 L3.97 1.64 C5.97 1.64 6.30 1.97 6.30 3.97 L6.30 3.97 C6.30 5.97 5.97 6.30 3.97 6.30 L3.97 6.30 C1.97 6.30 1.64 5.97 1.64 3.97 L1.64 3.97 C1.64 1.97 1.97 1.64 3.97 1.64 Z" fill="currentColor"/><path d="M12.02 1.64 L12.02 1.64 C14.02 1.64 14.35 1.97 14.35 3.97 L14.35 3.97 C14.35 5.97 14.02 6.30 12.02 6.30 L12.02 6.30 C10.02 6.30 9.69 5.97 9.69 3.97 L9.69 3.97 C9.69 1.97 10.02 1.64 12.02 1.64 Z" fill="currentColor"/><path d="M3.97 9.69 L3.97 9.69 C5.97 9.69 6.30 10.02 6.30 12.02 L6.30 12.02 C6.30 14.02 5.97 14.35 3.97 14.35 L3.97 14.35 C1.97 14.35 1.64 14.02 1.64 12.02 L1.64 12.02 C1.64 10.02 1.97 9.69 3.97 9.69 Z" fill="currentColor"/><circle cx="10.54" cy="10.54" r="1" fill="currentColor" stroke="none"/><circle cx="13.51" cy="10.54" r="1" fill="currentColor" stroke="none"/><circle cx="10.54" cy="13.51" r="1" fill="currentColor" stroke="none"/><circle cx="13.51" cy="13.51" r="1" fill="currentColor" stroke="none"/>',
  );

  static const calendar = HairlineIconData(
    o20: r'<path d="M8.42 4 L11.57 4 C17.05 4 18 4.77 18 9.63 L18 12.08 C18 17.16 17.05 18 11.57 18 L8.42 18 C2.96 18 2 17.16 2 12.08 L2 9.63 C2 4.77 2.96 4 8.42 4 Z"/><path d="M7 1.79 L7 5.5 M13 1.79 L13 5.5 M2 9 L18 9"/><path d="M12 12 L12.75 12 A1.10 1.10 0 0 1 14 13.09 L14 13.90 A1.10 1.10 0 0 1 12.75 15 L12 15 A1.10 1.10 0 0 1 11 13.90 L11 13.09 A1.10 1.10 0 0 1 12 12 Z" fill="currentColor" stroke="none"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M-0.20 9 L20.20 9" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M12 12 L12.75 12 A1.10 1.10 0 0 1 14 13.09 L14 13.90 A1.10 1.10 0 0 1 12.75 15 L12 15 A1.10 1.10 0 0 1 11 13.90 L11 13.09 A1.10 1.10 0 0 1 12 12 Z" fill="#000" stroke="none"/></mask><g mask="url(#__ID__0)"><path d="M8.42 4 L11.57 4 C17.05 4 18 4.77 18 9.63 L18 12.08 C18 17.16 17.05 18 11.57 18 L8.42 18 C2.96 18 2 17.16 2 12.08 L2 9.63 C2 4.77 2.96 4 8.42 4 Z" fill="currentColor"/></g><path d="M7 1.79 L7 5.5 M13 1.79 L13 5.5"/>',
    o16: r'<path d="M6.49 3.25 L9.32 3.25 C13.53 3.25 14.25 3.94 14.25 8.06 L14.25 9.31 C14.25 13.55 13.53 14.25 9.32 14.25 L6.49 14.25 C2.42 14.25 1.75 13.55 1.75 9.31 L1.75 8.06 C1.75 3.94 2.42 3.25 6.49 3.25 Z"/><path d="M5.25 1.48 L5.25 4.6 M10.75 1.48 L10.75 4.6 M1.75 7.75 L14.25 7.75"/><path d="M9.75 9.25 L10.5 9.25 A0.88 0.88 0 0 1 11.25 10.15 L11.25 10.84 A0.88 0.88 0 0 1 10.5 11.75 L9.75 11.75 A0.88 0.88 0 0 1 8.75 10.84 L8.75 10.15 A0.88 0.88 0 0 1 9.75 9.25 Z" fill="currentColor" stroke="none"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M-0.01 7.75 L16.01 7.75" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M9.75 9.25 L10.5 9.25 A0.88 0.88 0 0 1 11.25 10.15 L11.25 10.84 A0.88 0.88 0 0 1 10.5 11.75 L9.75 11.75 A0.88 0.88 0 0 1 8.75 10.84 L8.75 10.15 A0.88 0.88 0 0 1 9.75 9.25 Z" fill="#000" stroke="none"/></mask><g mask="url(#__ID__0)"><path d="M6.49 3.25 L9.32 3.25 C13.53 3.25 14.25 3.94 14.25 8.06 L14.25 9.31 C14.25 13.55 13.53 14.25 9.32 14.25 L6.49 14.25 C2.42 14.25 1.75 13.55 1.75 9.31 L1.75 8.06 C1.75 3.94 2.42 3.25 6.49 3.25 Z" fill="currentColor"/></g><path d="M5.25 1.48 L5.25 4.6 M10.75 1.48 L10.75 4.6"/>',
  );

  static const calendarPlus = HairlineIconData(
    o20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M15 12.6 L15 18 M12.5 15 L17.52 15" stroke="#000" stroke-width="4.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M8.42 4 L11.57 4 C16.23 4 17 4.81 17 9.64 L17 12.19 C17 17.07 16.23 18 11.57 18 L8.42 18 C3.77 18 3 17.07 3 12.19 L3 9.64 C3 4.81 3.77 4 8.42 4 Z"/><path d="M3 9 L17 9"/></g><path d="M15 12.6 L15 18 M12.5 15 L17.52 15"/><path d="M7 2.16 L7 5.84 M13 2.16 L13 5.84"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M15 12.6 L15 18 M12.5 15 L17.52 15" stroke="#000" stroke-width="4.75" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M0.90 9 L19.09 9" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M8.42 4 L11.57 4 C16.23 4 17 4.81 17 9.64 L17 12.19 C17 17.07 16.23 18 11.57 18 L8.42 18 C3.77 18 3 17.07 3 12.19 L3 9.64 C3 4.81 3.77 4 8.42 4 Z" fill="currentColor"/></g><path d="M15 12.6 L15 18 M12.5 15 L17.52 15"/><path d="M7 2.16 L7 5.84 M13 2.16 L13 5.84"/>',
    o16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M12.25 10.05 L12.25 14.25 M10.29 12.25 L14.17 12.25" stroke="#000" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M6.55 2.75 L9.44 2.75 C13.17 2.75 13.75 3.39 13.75 7.34 L13.75 9.67 C13.75 13.63 13.17 14.25 9.44 14.25 L6.55 14.25 C2.82 14.25 2.25 13.63 2.25 9.67 L2.25 7.34 C2.25 3.39 2.82 2.75 6.55 2.75 Z"/><path d="M2.25 6.75 L13.75 6.75"/></g><path d="M12.25 10.05 L12.25 14.25 M10.29 12.25 L14.17 12.25"/><path d="M5.25 1.28 L5.25 4.22 M10.75 1.28 L10.75 4.22"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M12.25 10.05 L12.25 14.25 M10.29 12.25 L14.17 12.25" stroke="#000" stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/><path d="M0.57 6.75 L15.42 6.75" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M6.55 2.75 L9.44 2.75 C13.17 2.75 13.75 3.39 13.75 7.34 L13.75 9.67 C13.75 13.63 13.17 14.25 9.44 14.25 L6.55 14.25 C2.82 14.25 2.25 13.63 2.25 9.67 L2.25 7.34 C2.25 3.39 2.82 2.75 6.55 2.75 Z" fill="currentColor"/></g><path d="M12.25 10.05 L12.25 14.25 M10.29 12.25 L14.17 12.25"/><path d="M5.25 1.28 L5.25 4.22 M10.75 1.28 L10.75 4.22"/>',
  );

  static const chevronLeft = HairlineIconData(
    o20: r'<path d="M12.34 5.32 L9.13 8.52 C8.31 9.34 8.31 10.65 9.13 11.47 L12.34 14.68"/>',
    s20: r'<path d="M12.34 5.32 L9.13 8.52 C8.31 9.34 8.31 10.65 9.13 11.47 L12.34 14.68"/>',
    o16: r'<path d="M9.87 4.25 L7.30 6.82 C6.65 7.47 6.65 8.52 7.30 9.17 L9.87 11.74"/>',
    s16: r'<path d="M9.87 4.25 L7.30 6.82 C6.65 7.47 6.65 8.52 7.30 9.17 L9.87 11.74"/>',
  );

  static const chevronRight = HairlineIconData(
    o20: r'<path d="M7.66 5.32 L10.86 8.52 C11.68 9.34 11.68 10.65 10.86 11.47 L7.66 14.68"/>',
    s20: r'<path d="M7.66 5.32 L10.86 8.52 C11.68 9.34 11.68 10.65 10.86 11.47 L7.66 14.68"/>',
    o16: r'<path d="M6.12 4.25 L8.69 6.82 C9.34 7.47 9.34 8.52 8.69 9.17 L6.12 11.74"/>',
    s16: r'<path d="M6.12 4.25 L8.69 6.82 C9.34 7.47 9.34 8.52 8.69 9.17 L6.12 11.74"/>',
  );

  static const x = HairlineIconData(
    o20: r'<path d="M4.8 4.8 L15.2 15.2 M15.2 4.8 L4.8 15.2"/>',
    s20: r'<path d="M4.8 4.8 L15.2 15.2 M15.2 4.8 L4.8 15.2"/>',
    o16: r'<path d="M3.84 3.84 L12.16 12.16 M12.16 3.84 L3.84 12.16"/>',
    s16: r'<path d="M3.84 3.84 L12.16 12.16 M12.16 3.84 L3.84 12.16"/>',
  );

  static const user = HairlineIconData(
    o20: r'<circle cx="10" cy="5.31" r="3.31"/><path d="M6.41 18 L13.58 18 A2.75 2.75 0 0 0 16.34 15.24 C16.34 13.14 13.53 11.65 10 11.65 C6.46 11.65 3.65 13.14 3.65 15.24 A2.75 2.75 0 0 0 6.41 18 Z"/>',
    s20: r'<circle cx="10" cy="5.31" r="3.31" fill="currentColor"/><path d="M6.41 18 L13.58 18 A2.75 2.75 0 0 0 16.34 15.24 C16.34 13.14 13.53 11.65 10 11.65 C6.46 11.65 3.65 13.14 3.65 15.24 A2.75 2.75 0 0 0 6.41 18 Z" fill="currentColor"/>',
    o16: r'<circle cx="8" cy="4.59" r="2.64"/><path d="M5.13 14.75 L10.86 14.75 A2.20 2.20 0 0 0 13.07 12.54 C13.07 10.86 10.82 9.67 8 9.67 C5.17 9.67 2.92 10.86 2.92 12.54 A2.20 2.20 0 0 0 5.13 14.75 Z"/>',
    s16: r'<circle cx="8" cy="4.59" r="2.64" fill="currentColor"/><path d="M5.13 14.75 L10.86 14.75 A2.20 2.20 0 0 0 13.07 12.54 C13.07 10.86 10.82 9.67 8 9.67 C5.17 9.67 2.92 10.86 2.92 12.54 A2.20 2.20 0 0 0 5.13 14.75 Z" fill="currentColor"/>',
  );

  static const clock = HairlineIconData(
    o20: r'<path d="M2 10 A8 8 0 1 0 18 10 A8 8 0 1 0 2 10 Z"/><path d="M10 6.13 L10 8.75 C10 9.52 10.40 10.24 11.07 10.64 L12.75 11.65"/>',
    s20: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="20" height="20" stroke="none"><rect width="20" height="20" fill="#fff"/><path d="M10 6.13 L10 8.75 C10 9.52 10.40 10.24 11.07 10.64 L12.75 11.65" stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M2 10 A8 8 0 1 0 18 10 A8 8 0 1 0 2 10 Z" fill="currentColor"/></g>',
    o16: r'<path d="M1.85 8 A6.4 6.4 0 1 0 14.65 8 A6.4 6.4 0 1 0 1.85 8 Z"/><path d="M8.25 4.91 L8.25 7.00 C8.25 7.62 8.57 8.19 9.10 8.51 L10.45 9.32"/>',
    s16: r'<mask id="__ID__0" maskUnits="userSpaceOnUse" x="0" y="0" width="16" height="16" stroke="none"><rect width="16" height="16" fill="#fff"/><path d="M8.25 4.91 L8.25 7.00 C8.25 7.62 8.57 8.19 9.10 8.51 L10.45 9.32" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" fill="none"/></mask><g mask="url(#__ID__0)"><path d="M1.85 8 A6.4 6.4 0 1 0 14.65 8 A6.4 6.4 0 1 0 1.85 8 Z" fill="currentColor"/></g>',
  );

  static const bell = HairlineIconData(
    o20: r'<path d="M10 2.92 C13.07 2.92 15 5.39 15 8.60 L15 10.82 C15 12.12 15.60 13.13 16.40 13.93 C17.31 14.79 16.76 16 15.55 16 L4.44 16 C3.24 16 2.68 14.79 3.59 13.93 C4.39 13.13 5 12.12 5 10.82 L5 8.60 C5 5.39 6.92 2.92 10 2.92 Z"/><path d="M8.31 17.76 A1.91 1.91 0 0 0 11.68 17.76"/>',
    s20: r'<path d="M10 2.92 C13.07 2.92 15 5.39 15 8.60 L15 10.82 C15 12.12 15.60 13.13 16.40 13.93 C17.31 14.79 16.76 16 15.55 16 L4.44 16 C3.24 16 2.68 14.79 3.59 13.93 C4.39 13.13 5 12.12 5 10.82 L5 8.60 C5 5.39 6.92 2.92 10 2.92 Z" fill="currentColor"/><path d="M8.31 17.76 A1.91 1.91 0 0 0 11.68 17.76"/>',
    o16: r'<path d="M8 2.29 C10.61 2.29 12.25 4.26 12.25 6.83 L12.25 8.60 C12.25 9.65 12.73 10.45 13.37 11.10 C14.1 11.78 13.65 12.75 12.69 12.75 L3.30 12.75 C2.34 12.75 1.9 11.78 2.62 11.10 C3.26 10.45 3.75 9.65 3.75 8.60 L3.75 6.83 C3.75 4.26 5.38 2.29 8 2.29 Z"/><path d="M6.57 14.15 A1.52 1.52 0 0 0 9.43 14.15"/>',
    s16: r'<path d="M8 2.29 C10.61 2.29 12.25 4.26 12.25 6.83 L12.25 8.60 C12.25 9.65 12.73 10.45 13.37 11.10 C14.1 11.78 13.65 12.75 12.69 12.75 L3.30 12.75 C2.34 12.75 1.9 11.78 2.62 11.10 C3.26 10.45 3.75 9.65 3.75 8.60 L3.75 6.83 C3.75 4.26 5.38 2.29 8 2.29 Z" fill="currentColor"/><path d="M6.57 14.15 A1.52 1.52 0 0 0 9.43 14.15"/>',
  );
}

/// Renders a `@hairline/icons` glyph with optical 16 px / 20 px drawings and
/// smooth outline <-> solid transition when [active] changes.
class HairlineIcon extends StatelessWidget {
  const HairlineIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
    this.active = false,
  });

  final HairlineIconData icon;
  final double size;
  final Color? color;
  final bool active;

  static double strokeForSize(double size) {
    if (size <= 17) return 1.5;
    if (size > 20) return 1.75 * math.pow(size / 20, -0.4);
    return 1.75;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ?? IconTheme.of(context).color ?? const Color(0xFF09090B);
    final small = size <= 17;
    final grid = small ? 16.0 : 20.0;
    final outline = small ? icon.o16 : icon.o20;
    final solid = small ? icon.s16 : icon.s20;
    final svg = active ? solid : outline;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeIn,
        child: CustomPaint(
          key: ValueKey('${icon.hashCode}-$small-$active-${resolvedColor.toARGB32()}'),
          size: Size(size, size),
          painter: _HairlinePainter(
            svgBody: svg,
            grid: grid,
            color: resolvedColor,
            strokeWidth: strokeForSize(size),
          ),
        ),
      ),
    );
  }
}

class _HairlinePainter extends CustomPainter {
  _HairlinePainter({
    required this.svgBody,
    required this.grid,
    required this.color,
    required this.strokeWidth,
  });

  final String svgBody;
  final double grid;
  final Color color;
  final double strokeWidth;

  static final RegExp _maskGroupRegExp = RegExp(
    r'<mask[^>]*>(.*?)</mask>\s*<g[^>]*>(.*?)</g>',
    dotAll: true,
  );
  static final RegExp _tagRegExp = RegExp(r'<(path|circle)\s+([^>]+?)/?>');
  static final RegExp _attrRegExp = RegExp(r'([\w-]+)="([^"]*)"');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / grid, size.height / grid);

    final maskMatch = _maskGroupRegExp.firstMatch(svgBody);
    if (maskMatch != null) {
      final maskInner = maskMatch.group(1)!;
      final groupInner = maskMatch.group(2)!;
      final remainder = svgBody.replaceRange(maskMatch.start, maskMatch.end, '');

      canvas.saveLayer(Rect.fromLTWH(0, 0, grid, grid), Paint());
      _drawElements(canvas, groupInner, isMaskCutout: false);
      _drawElements(canvas, maskInner, isMaskCutout: true);
      canvas.restore();

      if (remainder.trim().isNotEmpty) {
        _drawElements(canvas, remainder, isMaskCutout: false);
      }
    } else {
      _drawElements(canvas, svgBody, isMaskCutout: false);
    }

    canvas.restore();
  }

  void _drawElements(
    Canvas canvas,
    String source, {
    required bool isMaskCutout,
  }) {
    for (final match in _tagRegExp.allMatches(source)) {
      final tag = match.group(1)!;
      final attrs = <String, String>{};
      for (final attr in _attrRegExp.allMatches(match.group(2)!)) {
        attrs[attr.group(1)!] = attr.group(2)!;
      }

      final fillAttr = attrs['fill'];
      final strokeAttr = attrs['stroke'];
      final hasFill = fillAttr != null && fillAttr != 'none';
      final hasStroke = strokeAttr != 'none' &&
          (strokeAttr != null || !hasFill || isMaskCutout);

      if (tag == 'path') {
        final d = attrs['d'];
        if (d == null) continue;
        final path = _parseSvgPath(d);
        if (hasFill) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.fill
              ..color = isMaskCutout ? const Color(0xFFFFFFFF) : color
              ..blendMode =
                  isMaskCutout ? BlendMode.dstOut : BlendMode.srcOver,
          );
        }
        if (hasStroke && (!hasFill || strokeAttr != null)) {
          final sw = double.tryParse(attrs['stroke-width'] ?? '') ?? strokeWidth;
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = sw
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = isMaskCutout ? const Color(0xFFFFFFFF) : color
              ..blendMode =
                  isMaskCutout ? BlendMode.dstOut : BlendMode.srcOver,
          );
        }
      } else if (tag == 'circle') {
        final cx = double.tryParse(attrs['cx'] ?? '') ?? 0;
        final cy = double.tryParse(attrs['cy'] ?? '') ?? 0;
        final r = double.tryParse(attrs['r'] ?? '') ?? 0;
        if (hasFill) {
          canvas.drawCircle(
            Offset(cx, cy),
            r,
            Paint()
              ..style = PaintingStyle.fill
              ..color = isMaskCutout ? const Color(0xFFFFFFFF) : color
              ..blendMode =
                  isMaskCutout ? BlendMode.dstOut : BlendMode.srcOver,
          );
        }
        if (hasStroke && (!hasFill || strokeAttr != null)) {
          final sw = double.tryParse(attrs['stroke-width'] ?? '') ?? strokeWidth;
          canvas.drawCircle(
            Offset(cx, cy),
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = sw
              ..color = isMaskCutout ? const Color(0xFFFFFFFF) : color
              ..blendMode =
                  isMaskCutout ? BlendMode.dstOut : BlendMode.srcOver,
          );
        }
      }
    }
  }

  static final RegExp _cmdRegExp = RegExp(r'[MLCAZ]|-?\d*\.?\d+');

  Path _parseSvgPath(String d) {
    final tokens =
        _cmdRegExp.allMatches(d).map((m) => m.group(0)!).toList(growable: false);
    final path = Path();
    var i = 0;
    var cmd = '';

    double nextDouble() => double.parse(tokens[i++]);

    while (i < tokens.length) {
      final t = tokens[i];
      if (t == 'M' || t == 'L' || t == 'C' || t == 'A' || t == 'Z') {
        cmd = t;
        i++;
        if (cmd == 'Z') {
          path.close();
          continue;
        }
      }

      switch (cmd) {
        case 'M':
          path.moveTo(nextDouble(), nextDouble());
          cmd = 'L';
        case 'L':
          path.lineTo(nextDouble(), nextDouble());
        case 'C':
          final x1 = nextDouble();
          final y1 = nextDouble();
          final x2 = nextDouble();
          final y2 = nextDouble();
          final x = nextDouble();
          final y = nextDouble();
          path.cubicTo(x1, y1, x2, y2, x, y);
        case 'A':
          final rx = nextDouble();
          final ry = nextDouble();
          final rot = nextDouble();
          final largeArc = nextDouble() != 0;
          final sweep = nextDouble() != 0;
          final x = nextDouble();
          final y = nextDouble();
          path.arcToPoint(
            Offset(x, y),
            radius: Radius.elliptical(rx, ry),
            rotation: rot,
            largeArc: largeArc,
            clockwise: sweep,
          );
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _HairlinePainter oldDelegate) {
    return oldDelegate.svgBody != svgBody ||
        oldDelegate.grid != grid ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
