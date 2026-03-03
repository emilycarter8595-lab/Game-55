import SwiftUI

struct SplashView: View {

    @State private var progress: CGFloat = 0
    let onComplete: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                DesignSystem.Colors.background
                    .ignoresSafeArea()

                Image("app_logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .blur(radius: 14)
                    .opacity(0.6)
                    .clipped()

                VStack(spacing: 0) {
                    Spacer()

                    Image("app_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: proxy.size.width * 0.55)
                        .cornerRadius(16)

                    Spacer()

                    loadingBar
                        .padding(.bottom, 50)
                }
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
            }
        }
        .ignoresSafeArea()
        .task {
            withAnimation(.easeInOut(duration: 1.5)) {
                progress = 1.0
            }
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            onComplete()
        }
    }

    private var loadingBar: some View {
        VStack(spacing: 12) {
            Text("Loading...")
                .font(DesignSystem.Fonts.caption12())
                .foregroundColor(DesignSystem.Colors.textSecondary)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 70)
                    .fill(DesignSystem.Colors.progressTrack)
                    .frame(height: 8)

                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 70)
                        .fill(DesignSystem.Colors.accentRed)
                        .frame(width: max(0, geo.size.width * progress), height: 8)
                }
                .frame(height: 8)
            }
            .frame(maxWidth: 220)
            .frame(height: 8)
        }
    }
}

#Preview {
    SplashView(onComplete: {})
}
