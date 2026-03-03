import PhotosUI
import SwiftUI

struct SoundprintView: View {

    @EnvironmentObject private var router: Router
    @EnvironmentObject private var store: SoundprintsStore
    @EnvironmentObject private var audioService: AudioService
    @StateObject private var vm: SoundprintViewModel

    @FocusState private var focusedField: Field?
    @State private var selectedItem: PhotosPickerItem?
    @State private var thumbnailImage: UIImage?
    @State private var showDeleteConfirmation = false

    enum Field { case title, note }

    init(soundprint: Soundprint, audioService: AudioService, storage: StorageService, isEditing: Bool = false) {
        _vm = StateObject(wrappedValue: SoundprintViewModel(
            soundprint: soundprint,
            audioService: audioService,
            storage: storage,
            isEditing: isEditing
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            navBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    statusHeader
                    playerCard
                    titleSection
                    noteSection
                }
                .padding(.top, 24)
                .padding(.horizontal, DesignSystem.Spacing.screenPadding)
                .padding(.bottom, 72)
            }

            saveButton
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .onTapGesture { focusedField = nil }
        .onAppear {
            if let image = vm.loadExistingImage() {
                thumbnailImage = image
            }
        }
        .onChange(of: selectedItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    thumbnailImage = image
                    vm.saveImage(image)
                }
            }
        }
        .alert("Delete Soundprint?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                audioService.stopPlayback()
                store.delete(vm.soundprint)
                router.pop()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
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

            Text("Soundprint")
                .font(DesignSystem.Fonts.screenTitle())
                .foregroundColor(DesignSystem.Colors.textPrimary)

            Spacer()

            if vm.isEditing {
                Button {
                    showDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(DesignSystem.Colors.accentRed)
                }
            } else {
                Color.clear.frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.screenPadding)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // Status Header

    private var statusHeader: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                Circle()
                    .fill(DesignSystem.Colors.accentRed)
                    .frame(width: 8, height: 8)

                Text("recorded \(Int(vm.soundprint.duration))s clip")
                    .font(DesignSystem.Fonts.body17Semibold())
                    .foregroundColor(DesignSystem.Colors.accentRed)
                    .textCase(.uppercase)
            }

            HStack(spacing: 4) {
                Image("icon_location")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundColor(DesignSystem.Colors.textPrimary)

                Text(vm.soundprint.locationName)
                    .font(DesignSystem.Fonts.body17())
                    .foregroundColor(DesignSystem.Colors.textPrimary)

                Text("/")
                    .font(DesignSystem.Fonts.body17())
                    .foregroundColor(DesignSystem.Colors.textPrimary)

                Text(vm.isEditing ? vm.soundprint.relativeTime : "Just now")
                    .font(DesignSystem.Fonts.body17())
                    .foregroundColor(DesignSystem.Colors.textPrimary)
            }
            .opacity(0.5)
        }
    }

    // Player Card

    private var playerCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 12) {
                // Thumbnail with upload
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    ZStack {
                        if let thumbnailImage {
                            Image(uiImage: thumbnailImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipped()
                                .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
                        } else {
                            Color.white.opacity(0.1)
                                .frame(width: 64, height: 64)
                                .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
                        }

                        Image("icon_upload")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading) {
                    Text("Audio Snapshot")
                        .font(DesignSystem.Fonts.body17Semibold())
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    Text("\(Int(vm.soundprint.duration)) seconds captured")
                        .font(DesignSystem.Fonts.body17())
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                        .opacity(0.5)
                }

                Spacer()

                // Play button
                Button { vm.togglePlayback() } label: {
                    ZStack {
                        Circle()
                            .fill(audioService.isPlaying
                                  ? DesignSystem.Colors.pauseYellow
                                  : DesignSystem.Colors.accentRed)
                            .frame(width: 52, height: 52)

                        Image(systemName: audioService.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 20))
                            .foregroundColor(audioService.isPlaying ? .black : .white)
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
                            .fill(DesignSystem.Colors.accentRed)
                            .frame(
                                width: geo.size.width * audioService.playbackProgress,
                                height: DesignSystem.Spacing.progressHeight + 1
                            )
                    }
                }
                .frame(height: DesignSystem.Spacing.progressHeight)

                HStack {
                    Text(formatTime(audioService.currentPlaybackTime))
                        .font(DesignSystem.Fonts.caption14())
                        .foregroundColor(DesignSystem.Colors.textPrimary)

                    Spacer()

                    Text(vm.soundprint.formattedDuration)
                        .font(DesignSystem.Fonts.caption14())
                        .foregroundColor(DesignSystem.Colors.textPrimary)
                }
                .opacity(0.5)
            }
        }
        .padding(DesignSystem.Spacing.screenPadding)
        .background(DesignSystem.Colors.cardBg)
        .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
    }

    // Title Section

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Title")
                .font(DesignSystem.Fonts.body17Semibold())
                .foregroundColor(DesignSystem.Colors.creamText)

            TextField("Rain in Mountmartre", text: $vm.title)
                .font(DesignSystem.Fonts.body17())
                .foregroundColor(DesignSystem.Colors.creamText)
                .padding(DesignSystem.Spacing.screenPadding)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius)
                        .inset(by: 0.5)
                        .stroke(DesignSystem.Colors.fieldStroke, lineWidth: 0.5)
                )
                .focused($focusedField, equals: .title)
                .submitLabel(.done)
                .onSubmit { focusedField = nil }
        }
    }

    // Note Section

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Note")
                    .font(DesignSystem.Fonts.body17Semibold())
                    .foregroundColor(DesignSystem.Colors.creamText)

                Spacer()

                Text("\(vm.charCount) / 1000")
                    .font(DesignSystem.Fonts.caption15())
                    .foregroundColor(DesignSystem.Colors.creamText)
                    .opacity(0.5)
            }

            ZStack(alignment: .topLeading) {
                if vm.note.isEmpty {
                    Text("Rain in Mountmartre")
                        .font(DesignSystem.Fonts.body17())
                        .foregroundColor(DesignSystem.Colors.creamText.opacity(0.25))
                        .padding(DesignSystem.Spacing.screenPadding)
                }

                Text(vm.note.isEmpty ? " " : vm.note)
                    .font(DesignSystem.Fonts.body17())
                    .foregroundColor(.clear)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: 100)

                TextEditor(text: $vm.note)
                    .font(DesignSystem.Fonts.body17())
                    .foregroundColor(DesignSystem.Colors.creamText)
                    .scrollContentBackground(.hidden)
                    .scrollDisabled(true)
                    .padding(12)
                    .frame(minHeight: 100)
                    .focused($focusedField, equals: .note)
                    .onChange(of: vm.note) { _ in vm.updateCharCount() }
            }
            .background(DesignSystem.Colors.fieldBg)
            .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius)
                    .inset(by: 0.5)
                    .stroke(DesignSystem.Colors.fieldStroke, lineWidth: 0.5)
            )
        }
    }

    // Save Button

    private var saveButton: some View {
        VStack(spacing: 0) {
            Button {
                let final = vm.buildFinalSoundprint()
                if vm.isEditing {
                    store.update(final)
                } else {
                    store.add(final)
                }
                audioService.stopPlayback()
                if vm.isEditing {
                    router.pop()
                } else {
                    router.pop()
                    router.push(.memoryMap)
                }
            } label: {
                Text("Save")
                    .font(DesignSystem.Fonts.saveButton())
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.saveButtonHeight)
                    .background(DesignSystem.Colors.accentRed)
                    .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
            }
            .padding(.horizontal, DesignSystem.Spacing.screenPadding)
            .padding(.bottom, 8)
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#Preview {
    SoundprintView(
        soundprint: Soundprint(
            audioFileName: "test.m4a",
            duration: 10,
            locationName: "Paris, France"
        ),
        audioService: AudioService(),
        storage: StorageService()
    )
    .environmentObject(Router())
    .environmentObject(SoundprintsStore(storage: StorageService()))
    .environmentObject(AudioService())
}
