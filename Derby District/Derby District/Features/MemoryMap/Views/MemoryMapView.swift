import SwiftUI

struct MemoryMapView: View {

    @EnvironmentObject private var router: Router
    @EnvironmentObject private var store: SoundprintsStore
    @EnvironmentObject private var audioService: AudioService
    @StateObject private var vm: MemoryMapViewModel

    init(audioService: AudioService, storage: StorageService) {
        _vm = StateObject(wrappedValue: MemoryMapViewModel(
            audioService: audioService,
            storage: storage
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            navBar

            if store.soundprints.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "waveform")
                        .font(.system(size: 48))
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                    Text("No Soundprints Yet")
                        .font(DesignSystem.Fonts.body17Semibold())
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                    Text("Record your first audio snapshot to see it here.")
                        .font(DesignSystem.Fonts.caption14())
                        .foregroundColor(DesignSystem.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: DesignSystem.Spacing.screenPadding) {
                        ForEach(store.soundprints) { soundprint in
                            soundprintCard(soundprint)
                        }
                    }
                    .padding(.top, DesignSystem.Spacing.screenPadding)
                    .padding(.horizontal, DesignSystem.Spacing.screenPadding)
                    .padding(.bottom, 40)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .onDisappear { vm.stopAll() }
    }

    // Nav Bar

    private var navBar: some View {
        HStack {
            Button { router.pop() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DesignSystem.Colors.textPrimary)
            }

            Spacer()

            Text("Memory Map")
                .font(DesignSystem.Fonts.screenTitle())
                .foregroundColor(DesignSystem.Colors.textPrimary)

            Spacer()

            Color.clear.frame(width: 24, height: 24)
        }
        .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // Card

    private func soundprintCard(_ soundprint: Soundprint) -> some View {
        let playing = vm.isPlaying(soundprint)

        return VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 12) {
                // Thumbnail
                ZStack {
                    if let uiImage = vm.imageForSoundprint(soundprint) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "waveform")
                            .font(.system(size: 24))
                            .foregroundColor(playing ? DesignSystem.Colors.pauseYellow : DesignSystem.Colors.accentRed)
                    }
                }
                .frame(
                    width: DesignSystem.Spacing.thumbnailSize,
                    height: DesignSystem.Spacing.thumbnailSize
                )
                .background(Color.white.opacity(0.1))
                .cornerRadius(DesignSystem.Spacing.cardCornerRadius)

                VStack(alignment: .leading) {
                    Text(soundprint.title.isEmpty ? "Untitled" : soundprint.title)
                        .font(DesignSystem.Fonts.body17Semibold())
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                        .lineLimit(1)

                    HStack(spacing: 2) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                            .opacity(0.5)

                        Text(soundprint.formattedTime)
                            .font(DesignSystem.Fonts.caption14())
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                            .opacity(0.5)
                    }

                    HStack(spacing: 2) {
                        Image("icon_location")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 12, height: 12)
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                            .opacity(0.5)

                        Text(soundprint.locationName)
                            .font(DesignSystem.Fonts.caption14())
                            .foregroundColor(DesignSystem.Colors.textPrimary)
                            .opacity(0.5)
                            .lineLimit(1)
                    }
                }

                Spacer()

                // Play/Pause button
                Button { vm.togglePlayback(for: soundprint) } label: {
                    ZStack {
                        Circle()
                            .fill(playing
                                  ? DesignSystem.Colors.pauseYellow
                                  : DesignSystem.Colors.accentRed)
                            .frame(
                                width: DesignSystem.Spacing.playerButtonSize,
                                height: DesignSystem.Spacing.playerButtonSize
                            )

                        Image(systemName: playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(playing ? .black : .white)
                    }
                }
            }

            // Progress bar
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(DesignSystem.Colors.background)
                            .frame(height: DesignSystem.Spacing.progressHeight)

                        RoundedRectangle(cornerRadius: 2)
                            .fill(playing ? Color(red: 1, green: 0.13, blue: 0.13) : DesignSystem.Colors.accentRed)
                            .frame(
                                width: geo.size.width * vm.playbackProgress(for: soundprint),
                                height: DesignSystem.Spacing.progressHeight + 1
                            )
                    }
                }
                .frame(height: DesignSystem.Spacing.progressHeight)

                HStack {
                    Text(formatTime(vm.currentTime(for: soundprint)))
                        .font(DesignSystem.Fonts.caption14())
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    Spacer()

                    Text(soundprint.formattedDuration)
                        .font(DesignSystem.Fonts.caption14())
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
                .opacity(0.5)
            }
        }
        .padding(DesignSystem.Spacing.screenPadding)
        .background(playing ? DesignSystem.Colors.cardBgSolid : DesignSystem.Colors.cardBg)
        .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
        .onTapGesture {
            router.push(.soundprintDetail(soundprint))
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    MemoryMapView(
        audioService: AudioService(),
        storage: StorageService()
    )
    .environmentObject(Router())
    .environmentObject(SoundprintsStore(storage: StorageService()))
    .environmentObject(AudioService())
}
