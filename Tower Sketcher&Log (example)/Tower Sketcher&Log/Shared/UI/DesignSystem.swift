import SwiftUI

enum DesignSystem {

    enum Colors {
        static let background = Color.white
        static let yellowAccent = Color(red: 1, green: 0.78, blue: 0)
        static let blueAccent = Color(red: 0, green: 0.70, blue: 0.98)
        static let fieldBg = Color(red: 0.91, green: 0.91, blue: 0.91)
        static let imagePlaceholder = Color(red: 0.85, green: 0.85, blue: 0.85)
        static let imageTint = Color(red: 0.50, green: 0.23, blue: 0.27).opacity(0.50)
        static let cardBg = Color.white
        static let detailBackground = Color(red: 248/255, green: 248/255, blue: 248/255)
        static let tabInactiveIcon = Color(red: 0.91, green: 0.91, blue: 0.91)
        static let tabLabelColor = Color(red: 0.13, green: 0.13, blue: 0.13)
        static let deleteRed = Color.red
        static let placeholderText = Color.gray
        static let titleBlack = Color.black
        static let iconOnAccent = Color.white
        static let secondaryText = Color.gray
        static let strokeLight = Color.black.opacity(0.3)
        static let shadowCard = Color.black.opacity(0.25)
        static let shadowPopover = Color.black.opacity(0.15)
        static let drawingStroke = Color.black
    }

    enum Spacing {
        static let screenHorizontal: CGFloat = 20
        static let cardCornerRadius: CGFloat = 20
        static let fieldCornerRadius: CGFloat = 8
        static let buttonCornerRadius: CGFloat = 80
        static let cardHeight: CGFloat = 130
        static let cardImageWidth: CGFloat = 130
        static let tabBarHeight: CGFloat = 83
        static let tabIconSize: CGFloat = 36
        static let buttonHeight: CGFloat = 48
        static let smallButtonHeight: CGFloat = 42
        static let fieldHeight: CGFloat = 40
        static let multilineFieldHeight: CGFloat = 90
        static let photoSize: CGFloat = 160
        static let onboardingButtonHeight: CGFloat = 48
        static let iconSmall: CGFloat = 18
        static let actionCircle: CGFloat = 40
        static let popoverWidth: CGFloat = 140
        static let pillCornerRadius: CGFloat = 16
        static let detailImageOverlayWidth: CGFloat = 109
        static let heroImageSize: CGFloat = 160
        static let heroCornerRadius: CGFloat = 20
        static let onboardingCornerRadius: CGFloat = 40
    }

    enum Fonts {
        static func title() -> Font {
            .system(size: 20, weight: .bold)
        }

        static func body16() -> Font {
            .system(size: 16)
        }

        static func body14() -> Font {
            .system(size: 14)
        }

        static func caption() -> Font {
            .system(size: 12)
        }

        static func captionBold() -> Font {
            .system(size: 12, weight: .bold)
        }

        static func body12() -> Font {
            .system(size: 12)
        }

        static func tabLabel() -> Font {
            .system(size: 11)
        }

        static func buttonTitle() -> Font {
            .system(size: 20, weight: .bold)
        }

        static func smallButton() -> Font {
            .system(size: 16, weight: .bold)
        }

        static func onboardingTitle() -> Font {
            .system(size: 32, weight: .bold)
        }

        static func onboardingSubtitle() -> Font {
            .system(size: 20)
        }

        static func navChevron() -> Font {
            .system(size: 17, weight: .semibold)
        }

        static func chevronSmall() -> Font {
            .system(size: 12)
        }

        static func canvasStyleIcon() -> Font {
            .system(size: 18, weight: .bold)
        }

        static func splashLoading() -> Font {
            .system(size: 16, weight: .bold)
        }

        static func emptyStateIcon() -> Font {
            .system(size: 48)
        }
    }
}
