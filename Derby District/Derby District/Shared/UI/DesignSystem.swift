import SwiftUI

enum DesignSystem {

    enum Colors {
        static let background = Color(red: 0.16, green: 0.05, blue: 0.05)
        static let accentRed = Color(red: 0.95, green: 0, blue: 0)
        static let cardBg = Color(red: 0.54, green: 0.11, blue: 0.11).opacity(0.50)
        static let cardBgSolid = Color(red: 0.35, green: 0.10, blue: 0.10)
        static let fieldBg = Color(red: 0.35, green: 0.08, blue: 0.08)
        static let fieldStroke = Color(red: 1, green: 0, blue: 0)
        static let progressTrack = Color(red: 0.54, green: 0.11, blue: 0.11)
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.50)
        static let creamText = Color(red: 1, green: 0.99, blue: 0.96)
        static let innerCircle = Color(red: 0.30, green: 0.01, blue: 0.01)
        static let goldBorder = Color(red: 0.85, green: 0.80, blue: 0.62)
        static let pauseYellow = Color(red: 1, green: 0.78, blue: 0)
    }

    enum Spacing {
        static let screenPadding: CGFloat = 16
        static let cardCornerRadius: CGFloat = 4
        static let recordButtonOuter: CGFloat = 290
        static let recordButtonRing: CGFloat = 251
        static let recordButtonInner: CGFloat = 200
        static let playerButtonSize: CGFloat = 52
        static let thumbnailSize: CGFloat = 64
        static let saveButtonHeight: CGFloat = 52
        static let progressHeight: CGFloat = 8
        static let settingsButtonSize: CGFloat = 34
    }

    enum Fonts {
        static func locationTitle() -> Font {
            .system(size: 28, weight: .semibold)
        }

        static func screenTitle() -> Font {
            .system(size: 17, weight: .semibold)
        }

        static func body17() -> Font {
            .system(size: 17)
        }

        static func body17Semibold() -> Font {
            .system(size: 17, weight: .semibold)
        }

        static func timeLarge() -> Font {
            .system(size: 20, weight: .semibold)
        }

        static func caption14() -> Font {
            .system(size: 14)
        }

        static func caption12() -> Font {
            .system(size: 12, weight: .semibold)
        }

        static func caption15() -> Font {
            .system(size: 15)
        }

        static func saveButton() -> Font {
            .system(size: 17)
        }
    }
}
