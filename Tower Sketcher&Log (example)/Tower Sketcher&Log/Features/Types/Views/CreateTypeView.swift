import SwiftUI
import PhotosUI

struct CreateTypeView: View {
    @EnvironmentObject private var store: TypesStore
    @EnvironmentObject private var router: Router
    @Environment(\.dismiss) private var dismiss

    var typeToEdit: TowerType?

    @State private var name: String = ""
    @State private var descriptionText: String = ""
    @State private var examples: [String] = []
    @State private var newExample: String = ""
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var photoItem: PhotosPickerItem?
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case name, description, example(Int)
    }

    private var isEditing: Bool { typeToEdit != nil }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            ScrollView {
                VStack(spacing: 20) {
                    photoSection
                    nameSection
                    descriptionSection
                    examplesSection
                    
                    saveButton
                        .padding(.top, 20)
                }
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                .padding(.top, 20)
                .padding(.bottom, DesignSystem.Spacing.tabBarHeight + 20)
            }
        }
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: populateIfEditing)
        .onTapGesture { focusedField = nil }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Button {
                router.pop()
            } label: {
                Image(systemName: "chevron.left")
                    .font(DesignSystem.Fonts.navChevron())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
            }

            Text(isEditing ? "Edit type" : "Create a type")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Spacer()
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 10)
    }

    private var photoSection: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            ZStack {
                RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius)
                    .fill(DesignSystem.Colors.blueAccent)
                    .frame(width: DesignSystem.Spacing.photoSize, height: DesignSystem.Spacing.photoSize)

                if let selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: DesignSystem.Spacing.photoSize, height: DesignSystem.Spacing.photoSize)
                        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius))
                } else {
                    VStack(spacing: 8) {
                        Image("photo_icon")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                            .foregroundColor(DesignSystem.Colors.iconOnAccent)
                        Text("Add a photo")
                            .font(DesignSystem.Fonts.smallButton())
                            .foregroundColor(DesignSystem.Colors.iconOnAccent)
                    }
                }
            }
        }
        .onChange(of: photoItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
                }
            }
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            TextField("Enter a name", text: $name)
                .font(DesignSystem.Fonts.body14())
                .foregroundColor(DesignSystem.Colors.titleBlack)
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
                .focused($focusedField, equals: .name)
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Description:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $descriptionText)
                    .font(DesignSystem.Fonts.body14())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(height: DesignSystem.Spacing.multilineFieldHeight)
                    .background(DesignSystem.Colors.fieldBg)
                    .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
                    .focused($focusedField, equals: .description)

                if descriptionText.isEmpty {
                    Text("Description")
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(DesignSystem.Colors.placeholderText)
                        .padding(.horizontal, 12)
                        .padding(.top, 16)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Examples:")
                    .font(DesignSystem.Fonts.title())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                Spacer()
                Button("Add") {
                    let trimmed = newExample.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty {
                        examples.append(trimmed)
                        newExample = ""
                    }
                }
                .font(DesignSystem.Fonts.body14())
                .foregroundColor(newExample.trimmingCharacters(in: .whitespaces).isEmpty ? DesignSystem.Colors.secondaryText : DesignSystem.Colors.yellowAccent)
            }

            TextField("Add example...", text: $newExample)
                .font(DesignSystem.Fonts.body14())
                .foregroundColor(DesignSystem.Colors.titleBlack)
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
                .focused($focusedField, equals: .example(0))
                .onSubmit {
                    let trimmed = newExample.trimmingCharacters(in: .whitespaces)
                    if !trimmed.isEmpty {
                        examples.append(trimmed)
                        newExample = ""
                        focusedField = .example(0)
                    }
                }

            ForEach(examples.indices, id: \.self) { index in
                HStack {
                    Text(examples[index])
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(DesignSystem.Colors.iconOnAccent)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(DesignSystem.Colors.blueAccent)
                        .cornerRadius(DesignSystem.Spacing.pillCornerRadius)
                        .overlay(alignment: .topTrailing) {
                            Button {
                                examples.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(DesignSystem.Colors.deleteRed)
                                    .background(Circle().fill(Color.white).frame(width: 14, height: 14))
                                    .offset(x: 6, y: -6)
                            }
                        }
                    Spacer()
                }
            }
        }
    }

    private var saveButton: some View {
        Button(action: saveType) {
            Text("Save")
                .font(DesignSystem.Fonts.buttonTitle())
                .foregroundColor(DesignSystem.Colors.iconOnAccent)
                .frame(maxWidth: .infinity)
                .frame(height: DesignSystem.Spacing.buttonHeight)
                .background(canSave ? DesignSystem.Colors.yellowAccent : DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
        }
        .disabled(!canSave)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func saveType() {
        var cleanExamples = examples.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        let trimmedNew = newExample.trimmingCharacters(in: .whitespaces)
        if !trimmedNew.isEmpty {
            cleanExamples.append(trimmedNew)
        }
        
        var type = typeToEdit ?? TowerType()
        type.name = name
        type.descriptionText = descriptionText
        type.examples = cleanExamples

        if let image = selectedImage {
            type = store.saveImage(image, for: type)
        }

        if isEditing {
            store.updateType(type)
        } else {
            store.addType(type)
        }

        router.pop()
    }

    private func populateIfEditing() {
        guard let type = typeToEdit else { return }
        name = type.name
        descriptionText = type.descriptionText
        examples = type.examples
        if let fileName = type.imageFileName {
            if !fileName.hasSuffix(".jpg") {
                selectedImage = UIImage(named: fileName)
            } else {
                let url = store.imageURL(for: fileName)
                if let data = try? Data(contentsOf: url) {
                    selectedImage = UIImage(data: data)
                }
            }
        }
    }
}

#Preview {
    CreateTypeView()
        .environmentObject(TypesStore(storage: StorageService()))
        .environmentObject(Router())
}
