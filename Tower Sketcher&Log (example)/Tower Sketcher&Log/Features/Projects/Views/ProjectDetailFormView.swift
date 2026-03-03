import SwiftUI

struct ProjectDetailFormView: View {
    @EnvironmentObject private var store: ProjectsStore
    @EnvironmentObject private var typesStore: TypesStore
    @EnvironmentObject private var router: Router

    var projectToEdit: Project?

    @State private var name: String = ""
    @State private var selectedPurpose: Purpose?
    @State private var selectedShape: TowerShape?
    @State private var descriptionText: String = ""
    @State private var selectedTypeName: String
    @FocusState private var focusedField: Field?

    init(projectToEdit: Project? = nil, preselectedType: String = "") {
        self.projectToEdit = projectToEdit
        self._selectedTypeName = State(initialValue: preselectedType)
    }

    enum Field: Hashable {
        case name, description
    }

    private var isEditing: Bool { projectToEdit != nil }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    nameField
                    typePicker
                    purposePicker
                    shapePicker
                    descriptionField
                    
                    nextButton
                        .padding(.top, 20)
                }
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                .padding(.top, 20)
                .padding(.bottom, DesignSystem.Spacing.tabBarHeight + 20)
            }
        }
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if isEditing {
                populateIfEditing()
            }
        }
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

            Text(isEditing ? "Edit Project" : "Project Details")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Spacer()
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 10)
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Name:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            TextField("Tower name", text: $name)
                .font(DesignSystem.Fonts.body14())
                .foregroundColor(DesignSystem.Colors.titleBlack)
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
                .focused($focusedField, equals: .name)
        }
    }

    private var typePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Type:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Menu {
                ForEach(typesStore.types) { type in
                    Button(type.name) {
                        selectedTypeName = type.name
                    }
                }
            } label: {
                HStack {
                    Text(selectedTypeName.isEmpty ? "Select" : selectedTypeName)
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(selectedTypeName.isEmpty ? DesignSystem.Colors.placeholderText : .black)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(DesignSystem.Fonts.chevronSmall())
                        .foregroundColor(DesignSystem.Colors.secondaryText)
                }
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
            }
        }
    }

    private var purposePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Purpose:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Menu {
                ForEach(Purpose.allCases, id: \.self) { purpose in
                    Button(purpose.rawValue) {
                        selectedPurpose = purpose
                    }
                }
            } label: {
                HStack {
                    Text(selectedPurpose?.rawValue ?? "Select")
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(selectedPurpose == nil ? DesignSystem.Colors.placeholderText : .black)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(DesignSystem.Fonts.chevronSmall())
                        .foregroundColor(DesignSystem.Colors.secondaryText)
                }
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
            }
        }
    }

    private var shapePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Shape:")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Menu {
                ForEach(TowerShape.allCases, id: \.self) { shape in
                    Button(shape.rawValue) {
                        selectedShape = shape
                    }
                }
            } label: {
                HStack {
                    Text(selectedShape?.rawValue ?? "Select")
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(selectedShape == nil ? DesignSystem.Colors.placeholderText : .black)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(DesignSystem.Fonts.chevronSmall())
                        .foregroundColor(DesignSystem.Colors.secondaryText)
                }
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
            }
        }
    }

    private var descriptionField: some View {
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

    private var nextButton: some View {
        Button(action: goToCanvas) {
            Text("Next")
                .font(DesignSystem.Fonts.buttonTitle())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: DesignSystem.Spacing.buttonHeight)
                .background(canProceed ? DesignSystem.Colors.yellowAccent : DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
        }
        .disabled(!canProceed)
    }

    private var canProceed: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func goToCanvas() {
        var project = projectToEdit ?? Project()
        project.name = name
        project.purpose = selectedPurpose
        project.shape = selectedShape
        project.descriptionText = descriptionText
        project.typeName = selectedTypeName

        if project.typeName.isEmpty && !typesStore.types.isEmpty {
            project.typeName = typesStore.types.first?.name ?? ""
        }

        if isEditing {
            store.updateProject(project)
        } else {
            store.addProject(project)
        }

        router.push(.sketchCanvas(project))
    }

    private func populateIfEditing() {
        guard let project = projectToEdit else { return }
        name = project.name
        selectedPurpose = project.purpose
        selectedShape = project.shape
        descriptionText = project.descriptionText
        selectedTypeName = project.typeName
    }
}

#Preview {
    ProjectDetailFormView()
        .environmentObject(ProjectsStore(storage: StorageService()))
        .environmentObject(TypesStore(storage: StorageService()))
        .environmentObject(Router())
}
