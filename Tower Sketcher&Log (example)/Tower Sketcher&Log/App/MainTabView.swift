import SwiftUI

struct MainTabView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showLoading = true

    @StateObject private var router = Router()
    @StateObject private var storage: StorageService
    @State private var selectedTab: Int = 0

    @StateObject private var typesStore: TypesStore
    @StateObject private var projectsStore: ProjectsStore

    init() {
        let storage = StorageService()
        _storage = StateObject(wrappedValue: storage)
        _typesStore = StateObject(wrappedValue: TypesStore(storage: storage))
        _projectsStore = StateObject(wrappedValue: ProjectsStore(storage: storage))
    }

    var body: some View {
        if !hasSeenOnboarding {
            OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
        } else {
            mainContent
        }
    }

    private var mainContent: some View {
        NavigationStack(path: $router.path) {
            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case 0: TowerTypeListView()
                    case 1: ProjectListView()
                    default: TowerTypeListView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }
            .ignoresSafeArea(.keyboard)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .createType:
                    CreateTypeView()
                case .editType(let type):
                    CreateTypeView(typeToEdit: type)
                case .typeDetail(let type):
                    TowerTypeDetailView(type: type)
                case .newProject:
                    ProjectDetailFormView()
                case .newProjectWithType(let type):
                    ProjectDetailFormView(preselectedType: type.name)
                case .projectDetail(let project):
                    ProjectDetailView(project: project)
                case .editProject(let project):
                    ProjectDetailFormView(projectToEdit: project)
                case .sketchCanvas(let project):
                    SketchCanvasView(project: project)
                }
            }
        }
        .environmentObject(router)
        .environmentObject(typesStore)
        .environmentObject(projectsStore)
        .environmentObject(storage)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            Spacer()
            tabItem(index: 0, title: "Types", iconName: "tabbar_types")
            Spacer()
            tabItem(index: 1, title: "Projects", iconName: "tabbar_projects")
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .frame(height: DesignSystem.Spacing.tabBarHeight)
        .background(DesignSystem.Colors.background)
    }

    private func tabItem(index: Int, title: String, iconName: String) -> some View {
        let isSelected = selectedTab == index
        return Button {
            selectedTab = index
        } label: {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(isSelected ? DesignSystem.Colors.yellowAccent : Color.clear)
                    .frame(width: DesignSystem.Spacing.tabIconSize, height: DesignSystem.Spacing.tabIconSize)
                    .overlay(
                        Image(iconName)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: DesignSystem.Spacing.iconSmall, height: DesignSystem.Spacing.iconSmall)
                            .foregroundColor(isSelected ? DesignSystem.Colors.iconOnAccent : DesignSystem.Colors.secondaryText)
                    )

                Text(title)
                    .font(DesignSystem.Fonts.tabLabel())
                    .foregroundColor(DesignSystem.Colors.tabLabelColor)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MainTabView()
}
