import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "onboarding_1",
            title: "Sketch Your Future Tower",
            subtitle: "Transform vision into vertical architecture."
        ),
        OnboardingPage(
            imageName: "onboarding_2",
            title: "Explore Architectural Forms",
            subtitle: "Understand structure through real silhouettes."
        ),
        OnboardingPage(
            imageName: "onboarding_3",
            title: "Design Without Limits",
            subtitle: "Create bold structures with clarity and purpose."
        )
    ]

    var body: some View {
        ZStack {
            DesignSystem.Colors.background.ignoresSafeArea()

            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    pageView(pages[index], isLast: index == pages.count - 1)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
        }
    }

    private func pageView(_ page: OnboardingPage, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Image(page.imageName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .cornerRadius(DesignSystem.Spacing.onboardingCornerRadius)

            Spacer()

            VStack(spacing: 8) {
                Text(page.title)
                    .font(DesignSystem.Fonts.onboardingTitle())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(DesignSystem.Fonts.onboardingSubtitle())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)

            Spacer()

            Button {
                if isLast {
                    withAnimation {
                        hasSeenOnboarding = true
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        currentPage += 1
                    }
                }
            } label: {
                Text(isLast ? "Get Started" : "Next")
                    .font(DesignSystem.Fonts.buttonTitle())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.onboardingButtonHeight)
                    .background(DesignSystem.Colors.yellowAccent)
                    .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
            }
            .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
            .padding(.bottom, 40)
        }
    }
}

private struct OnboardingPage {
    let imageName: String
    let title: String
    let subtitle: String
}

#Preview {
    OnboardingView(hasSeenOnboarding: .constant(false))
}
