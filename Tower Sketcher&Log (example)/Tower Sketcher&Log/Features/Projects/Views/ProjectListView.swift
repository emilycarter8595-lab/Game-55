import SwiftUI

struct ProjectListView: View {
    @EnvironmentObject private var store: ProjectsStore
    @EnvironmentObject private var router: Router
    @State private var showDeleteAlert = false
    @State private var projectToDelete: Project?

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            if store.projects.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "building.2")
                        .font(DesignSystem.Fonts.emptyStateIcon())
                        .foregroundColor(DesignSystem.Colors.secondaryText)
                    Text("No projects yet")
                        .font(DesignSystem.Fonts.title())
                        .foregroundColor(DesignSystem.Colors.titleBlack)
                    Text("Tap \"New Project\" to create your first tower project")
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(DesignSystem.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal * 2)
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(Array(store.projects.enumerated()), id: \.element.id) { index, project in
                            SwipeableProjectCard(
                                project: project,
                                accentColor: index % 2 == 0 ? DesignSystem.Colors.blueAccent : DesignSystem.Colors.yellowAccent,
                                onTap: { router.push(.projectDetail(project)) },
                                onEdit: { router.push(.editProject(project)) },
                                onDelete: {
                                    projectToDelete = project
                                    showDeleteAlert = true
                                }
                            )
                        }

                    Button {
                        router.push(.newProject)
                    } label: {
                        Text("New Project")
                            .font(DesignSystem.Fonts.buttonTitle())
                            .foregroundColor(DesignSystem.Colors.titleBlack)
                            .frame(maxWidth: .infinity)
                            .frame(height: DesignSystem.Spacing.buttonHeight)
                            .background(DesignSystem.Colors.yellowAccent)
                            .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                .padding(.top, 12)
                .padding(.bottom, DesignSystem.Spacing.tabBarHeight + 20)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            }
        }
        .alert("Delete project?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let project = projectToDelete {
                    store.deleteProject(project)
                }
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    private var header: some View {
        HStack {
            Text("Projects")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)
            Spacer()
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 10)
    }
}

private struct SwipeableProjectCard: View {
    let project: Project
    let accentColor: Color
    let onTap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @EnvironmentObject private var store: ProjectsStore
    @State private var dragOffset: CGFloat = 0
    @State private var startOffset: CGFloat = 0
    private let revealWidth: CGFloat = 56

    var body: some View {
        ZStack(alignment: .trailing) {
            actionButtons
            cardContent
                .offset(x: dragOffset)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 20, coordinateSpace: .local)
                        .onChanged { value in
                            let x = value.translation.width + startOffset
                            dragOffset = min(0, max(x, -revealWidth))
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.3)) {
                                dragOffset = dragOffset < -revealWidth / 2 ? -revealWidth : 0
                            }
                            startOffset = dragOffset
                        }
                )
        }
    }

    private var actionButtons: some View {
        HStack {
            Spacer()
            VStack(spacing: 5) {
                Button {
                    withAnimation(.spring(response: 0.3)) { dragOffset = 0 }
                    startOffset = 0
                    onEdit()
                } label: {
                    Circle()
                        .fill(DesignSystem.Colors.blueAccent)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image("edit_icon")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18, height: 18)
                                .foregroundColor(DesignSystem.Colors.iconOnAccent)
                        )
                }

                Button {
                    withAnimation(.spring(response: 0.3)) { dragOffset = 0 }
                    startOffset = 0
                    onDelete()
                } label: {
                    Circle()
                        .fill(DesignSystem.Colors.deleteRed)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image("Trash_line_icon")
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18, height: 18)
                                .foregroundColor(DesignSystem.Colors.iconOnAccent)
                        )
                }
            }
            .padding(.trailing, 8)
        }
    }

    private var cardContent: some View {
        HStack(spacing: 0) {
            projectImage
                .frame(width: DesignSystem.Spacing.cardImageWidth, height: DesignSystem.Spacing.cardHeight)
                .clipped()

            VStack(alignment: .leading, spacing: 2) {
                Text(project.name.isEmpty ? "Untitled" : project.name)
                    .font(DesignSystem.Fonts.title())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .lineLimit(1)

                if !project.typeName.isEmpty {
                    infoRow("Type", project.typeName)
                }
                if let purpose = project.purpose {
                    infoRow("Purpose", purpose.rawValue)
                }
                if let shape = project.shape {
                    infoRow("Shape", shape.rawValue)
                }
                if let style = project.style {
                    infoRow("Style", style.rawValue)
                }

                if !project.descriptionText.isEmpty {
                    Text(project.descriptionText)
                        .font(DesignSystem.Fonts.caption())
                        .italic()
                        .foregroundColor(DesignSystem.Colors.titleBlack)
                        .lineLimit(2)
                        .padding(.top, 2)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Spacer()
        }
        .frame(height: DesignSystem.Spacing.cardHeight)
        .background(DesignSystem.Colors.cardBg)
        .cornerRadius(DesignSystem.Spacing.cardCornerRadius)
        .shadow(color: DesignSystem.Colors.shadowCard, radius: 4, y: 1)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Text("\(label):")
                .font(DesignSystem.Fonts.captionBold())
                .foregroundColor(DesignSystem.Colors.titleBlack)
            Text(value)
                .font(DesignSystem.Fonts.caption())
                .foregroundColor(DesignSystem.Colors.titleBlack)
        }
    }

    @ViewBuilder
    private var projectImage: some View {
        ZStack {
            accentColor

            if let fileName = project.sketchImageFileName ?? project.imageFileName {
                let url = store.imageURL(for: fileName)
                CachedAsyncImage(url: url) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    EmptyView()
                }
                .id(fileName)
            } else {
                Color.clear
            }
        }
    }
}

#Preview {
    ProjectListView()
        .environmentObject(ProjectsStore(storage: StorageService()))
        .environmentObject(Router())
}
