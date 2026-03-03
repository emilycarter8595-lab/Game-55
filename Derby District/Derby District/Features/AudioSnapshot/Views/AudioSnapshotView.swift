import SwiftUI

struct AudioSnapshotView: View {

    @EnvironmentObject private var router: Router
    @EnvironmentObject private var store: SoundprintsStore
    @StateObject private var vm: AudioSnapshotViewModel

    init(audioService: AudioService, locationService: LocationService, storage: StorageService) {
        _vm = StateObject(wrappedValue: AudioSnapshotViewModel(
            audioService: audioService,
            locationService: locationService,
            storage: storage
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            navBar
            Spacer()
            locationBlock
            Spacer().frame(height: 20)
            recordButton
            Spacer()
            progressBlock
            Spacer().frame(height: 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignSystem.Colors.background)
        .onChange(of: vm.isRecordingComplete) { complete in
            if complete, let soundprint = vm.getCompletedSoundprint() {
                router.push(.soundprint(soundprint))
            }
        }
    }

    // Navigation Bar

    private var navBar: some View {
        HStack {
            Spacer()

            Text("Audio snapshot")
                .font(DesignSystem.Fonts.screenTitle())
                .foregroundColor(DesignSystem.Colors.textPrimary)

            Spacer()

            Button {
                router.push(.memoryMap)
            } label: {
                Image("icon_archive")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(DesignSystem.Colors.goldBorder)
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        .padding(.top, 8)
    }

    // Location

    private var locationBlock: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image("icon_location")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundColor(DesignSystem.Colors.textPrimary)

                Text(vm.currentCity)
                    .font(DesignSystem.Fonts.locationTitle())
                    .foregroundColor(DesignSystem.Colors.textPrimary)
            }

            Text(vm.currentTimeString)
                .font(DesignSystem.Fonts.timeLarge())
                .foregroundColor(DesignSystem.Colors.accentRed)
        }
    }

    // Record Button

    private var recordButton: some View {
        ZStack {
            Circle()
                .stroke(DesignSystem.Colors.accentRed.opacity(0.5), lineWidth: 0.5)
                .frame(
                    width: DesignSystem.Spacing.recordButtonOuter,
                    height: DesignSystem.Spacing.recordButtonOuter
                )
                .shadow(
                    color: Color(red: 0.01, green: 0.28, blue: 0.30),
                    radius: 29.7
                )

            Circle()
                .trim(from: 0, to: vm.recordingProgress)
                .stroke(DesignSystem.Colors.accentRed, lineWidth: 6)
                .frame(
                    width: DesignSystem.Spacing.recordButtonRing,
                    height: DesignSystem.Spacing.recordButtonRing
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.05), value: vm.recordingProgress)

            Circle()
                .fill(DesignSystem.Colors.innerCircle)
                .frame(
                    width: DesignSystem.Spacing.recordButtonInner,
                    height: DesignSystem.Spacing.recordButtonInner
                )
                .overlay(
                    Circle()
                        .inset(by: 0.5)
                        .stroke(DesignSystem.Colors.accentRed, lineWidth: 0.5)
                )
                .shadow(
                    color: Color(red: 0.30, green: 0.01, blue: 0.01),
                    radius: 29.7
                )

            // Mic icon + label
            VStack(spacing: 4) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 30))
                    .foregroundColor(DesignSystem.Colors.accentRed)

                Text("hold to record")
                    .font(DesignSystem.Fonts.caption12())
                    .foregroundColor(DesignSystem.Colors.accentRed)
                    .opacity(0.5)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !vm.isHolding {
                        vm.startRecording()
                    }
                }
                .onEnded { _ in
                    if vm.isHolding {
                        vm.stopRecording()
                    }
                }
        )
    }

    // Progress

    private var progressBlock: some View {
        VStack(spacing: DesignSystem.Spacing.screenPadding) {
            HStack {
                Text("Recording...")
                    .font(DesignSystem.Fonts.body17Semibold())
                    .foregroundColor(DesignSystem.Colors.textPrimary)

                Spacer()

                Text("\(vm.recordingSeconds)s")
                    .font(DesignSystem.Fonts.body17Semibold())
                    .foregroundColor(DesignSystem.Colors.textPrimary)
            }
            .opacity(vm.isHolding ? 0.5 : 0)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(DesignSystem.Colors.progressTrack)
                        .frame(height: DesignSystem.Spacing.progressHeight)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(DesignSystem.Colors.accentRed)
                        .frame(
                            width: geo.size.width * vm.recordingProgress,
                            height: DesignSystem.Spacing.progressHeight + 1
                        )
                        .animation(.linear(duration: 0.05), value: vm.recordingProgress)
                }
            }
            .frame(height: DesignSystem.Spacing.progressHeight)
        }
        .padding(.horizontal, DesignSystem.Spacing.screenPadding)
    }
}

#Preview {
    AudioSnapshotView(
        audioService: AudioService(),
        locationService: LocationService(),
        storage: StorageService()
    )
    .environmentObject(Router())
    .environmentObject(SoundprintsStore(storage: StorageService()))
}
