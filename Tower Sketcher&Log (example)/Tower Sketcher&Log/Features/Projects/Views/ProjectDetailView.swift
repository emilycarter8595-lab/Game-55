import SwiftUI

struct ProjectDetailView: View {
    @EnvironmentObject private var store: ProjectsStore
    @EnvironmentObject private var router: Router
    @State private var showDeleteAlert = false

    let project: Project

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            ScrollView {
                VStack(spacing: 16) {
                    projectImage
                    fieldsSection
                }
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                .padding(.top, 16)
                .padding(.bottom, 100)
            }

            Spacer()

            bottomButtons
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                .padding(.bottom, 8)
        }
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Delete project?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.deleteProject(project)
                router.pop()
            }
            Button("Cancel", role: .cancel) { }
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

            Text(project.name.isEmpty ? "Project" : project.name)
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Spacer()
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 10)
    }

    private var projectImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius)
                .fill(DesignSystem.Colors.imagePlaceholder)
                .frame(width: DesignSystem.Spacing.photoSize, height: DesignSystem.Spacing.photoSize)

            RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius)
                .fill(DesignSystem.Colors.blueAccent)
                .frame(width: DesignSystem.Spacing.photoSize, height: DesignSystem.Spacing.photoSize)

            Rectangle()
                .fill(DesignSystem.Colors.imageTint)
                .frame(width: DesignSystem.Spacing.detailImageOverlayWidth, height: DesignSystem.Spacing.photoSize + 1)

            if let fileName = project.sketchImageFileName ?? project.imageFileName {
                let url = store.imageURL(for: fileName)
                CachedAsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    EmptyView()
                }
                .frame(width: DesignSystem.Spacing.photoSize, height: DesignSystem.Spacing.photoSize)
                .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Spacing.cardCornerRadius))
            }
        }
    }

    private var fieldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            readOnlyField("Name:", project.name)

            if !project.typeName.isEmpty {
                readOnlyField("Type:", project.typeName)
            }

            if let purpose = project.purpose {
                readOnlyField("Purpose:", purpose.rawValue)
            }

            if let shape = project.shape {
                readOnlyField("Shape:", shape.rawValue)
            }

            if !project.descriptionText.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Description:")
                        .font(DesignSystem.Fonts.title())
                        .foregroundColor(DesignSystem.Colors.titleBlack)

                    Text(project.descriptionText)
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(DesignSystem.Colors.titleBlack)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: DesignSystem.Spacing.multilineFieldHeight)
                        .background(DesignSystem.Colors.fieldBg)
                        .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
                }
            }
        }
    }

    private func readOnlyField(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)

            Text(value)
                .font(DesignSystem.Fonts.body14())
                .foregroundColor(DesignSystem.Colors.titleBlack)
                .padding(.horizontal, 12)
                .frame(height: DesignSystem.Spacing.fieldHeight)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DesignSystem.Colors.fieldBg)
                .cornerRadius(DesignSystem.Spacing.fieldCornerRadius)
        }
    }

    private var bottomButtons: some View {
        HStack(spacing: 16) {
            Button {
                showDeleteAlert = true
            } label: {
                Text("Delete")
                    .font(DesignSystem.Fonts.smallButton())
                    .foregroundColor(DesignSystem.Colors.iconOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.smallButtonHeight)
                    .background(DesignSystem.Colors.deleteRed)
                    .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
            }

            Button {
                router.push(.editProject(project))
            } label: {
                Text("Edit")
                    .font(DesignSystem.Fonts.smallButton())
                    .foregroundColor(DesignSystem.Colors.iconOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.smallButtonHeight)
                    .background(DesignSystem.Colors.blueAccent)
                    .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
            }
        }
    }
}

#Preview {
    ProjectDetailView(project: Project(name: "Skyline Needle", purpose: .ecological, shape: .spiral, descriptionText: "Slender tower with observation deck at the top.", typeName: "Needle"))
        .environmentObject(ProjectsStore(storage: StorageService()))
        .environmentObject(Router())
}
