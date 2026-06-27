//
//  Theme.swift
//  Ryduu Workspace
//
// ─────────────────────────────────────────────────────────────────────────────
// ROLE
//   Single source of truth for all design tokens (colors + typography).
//   Import this file's tokens in every view — never use raw hex literals or
//   .system(size:weight:) directly in view files.
//
// COLOR TOKENS  (Color.Ryduu.*)
//   .orange        — F17300  — primary CTA, OTP box fill, highlights
//   .green         — 2F9038  — active states, success, map overlays
//   .yellow        — FFCA01  — logo accent, rating stars, CTA backgrounds
//   .darkGreen     — 16491B  — headers, navbars, splash background
//   .cream         — FBF7F4  — OTP screen / success screen background
//   .mapGreen      — DCEBDC  — map tile background colour
//   .inputBackground — F5F5F5 — search bar, card backgrounds
//   .gray1         — 666666  — secondary body text
//   .gray2         — 888888  — placeholder / caption text
//
// FONT TOKENS  (Font.Ryduu.*)
//   .heading(size)    — bold,      used for screen titles & large labels
//   .subheading(size) — semibold,  used for card headers & section titles
//   .body(size)       — medium,    used for body copy & field labels
//   .caption(size)    — regular,   used for captions, timestamps, subtitles
// ─────────────────────────────────────────────────────────────────────────────


import SwiftUI

extension Color {
    enum Ryduu {
        static let orange         = Color(red: 241/255, green: 115/255, blue: 0/255)
        static let green          = Color(red: 47/255,  green: 144/255, blue: 56/255)
        static let yellow         = Color(red: 255/255, green: 202/255, blue: 1/255)
        static let darkGreen      = Color(red: 22/255,  green: 77/255,  blue: 27/255)
        static let cream          = Color(red: 251/255, green: 247/255, blue: 244/255)
        static let mapGreen       = Color(red: 220/255, green: 235/255, blue: 220/255)
        static let inputBackground = Color(red: 245/255, green: 245/255, blue: 245/255)
        static let gray1          = Color(red: 102/255, green: 102/255, blue: 102/255)
        static let gray2          = Color(red: 136/255, green: 136/255, blue: 136/255)
    }
}

extension Font {
    enum Ryduu {
        static func heading(_ size: CGFloat)    -> Font { .system(size: size, weight: .bold) }
        static func subheading(_ size: CGFloat) -> Font { .system(size: size, weight: .semibold) }
        static func body(_ size: CGFloat)       -> Font { .system(size: size, weight: .medium) }
        // caption is visually lighter than body — use regular weight
        static func caption(_ size: CGFloat)    -> Font { .system(size: size, weight: .regular) }
    }
}
