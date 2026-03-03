import SwiftUI

struct TowerTypeDetailView: View {
    let initialType: TowerType
    
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var store: TypesStore
    
    private var type: TowerType {
        store.types.first(where: { $0.id == initialType.id }) ?? initialType
    }
    
    init(type: TowerType) {
        self.initialType = type
    }

    var body: some View {
        ZStack(alignment: .top) {
            DesignSystem.Colors.detailBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.top, 10)
                    .padding(.bottom, 20)

                ScrollView {
                    VStack(spacing: 32) {
                        heroImage
                            .frame(width: DesignSystem.Spacing.heroImageSize, height: DesignSystem.Spacing.heroImageSize)
                            .cornerRadius(DesignSystem.Spacing.heroCornerRadius)

                        VStack(alignment: .center, spacing: 16) {
                            VStack(spacing: 4) {
                                Text(type.name)
                                    .font(DesignSystem.Fonts.title())
                                    .foregroundColor(DesignSystem.Colors.titleBlack)
                                    .multilineTextAlignment(.center)

                                Text(type.descriptionText)
                                    .font(DesignSystem.Fonts.body16())
                                    .italic()
                                    .foregroundColor(DesignSystem.Colors.titleBlack)
                                    .multilineTextAlignment(.center)
                            }

                            if !type.examples.isEmpty {
                                VStack(alignment: .center, spacing: 4) {
                                    Text("Examples:")
                                        .font(DesignSystem.Fonts.title())
                                        .foregroundColor(DesignSystem.Colors.titleBlack)

                                    Text(type.examples.joined(separator: "\n"))
                                        .font(DesignSystem.Fonts.body16())
                                        .foregroundColor(DesignSystem.Colors.titleBlack)
                                        .multilineTextAlignment(.center)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                    .frame(maxWidth: .infinity)
                }
                .safeAreaInset(edge: .bottom) {
                    Button {
                        router.push(.newProjectWithType(type))
                    } label: {
                        Text("Inspire")
                            .font(DesignSystem.Fonts.buttonTitle())
                            .foregroundColor(DesignSystem.Colors.titleBlack)
                            .frame(maxWidth: .infinity)
                            .frame(height: DesignSystem.Spacing.buttonHeight)
                            .background(DesignSystem.Colors.yellowAccent)
                            .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
                    }
                    .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
                    .padding(.bottom, DesignSystem.Spacing.tabBarHeight + 8)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            Button {
                router.pop()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(DesignSystem.Fonts.navChevron())
                    Text(type.name)
                        .font(DesignSystem.Fonts.title())
                }
                .foregroundColor(DesignSystem.Colors.titleBlack)
            }

            Spacer()

            Button {
                router.push(.editType(type))
            } label: {
                Text("Edit")
                    .font(DesignSystem.Fonts.body16())
                    .foregroundColor(DesignSystem.Colors.titleBlack)
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
    }

    @ViewBuilder
    private var heroImage: some View {
        ZStack {
            DesignSystem.Colors.cardBg

            if let fileName = type.imageFileName {
                if !fileName.hasSuffix(".jpg") {
                    if let uiImage = UIImage(named: fileName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    }
                } else {
                    let url = store.imageURL(for: fileName)
                    if let data = try? Data(contentsOf: url), let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    }
                }
            } else {
                Image("photo_icon")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(DesignSystem.Colors.secondaryText)
            }
        }
    }
}

#Preview {
    TowerTypeDetailView(type: TowerType(name: "Needle", descriptionText: "Slender vertical structure", examples: ["CN Tower", "Space Needle"]))
        .environmentObject(TypesStore(storage: StorageService()))
        .environmentObject(Router())
}
