import SwiftUI

struct TowerTypeListView: View {
    @EnvironmentObject private var store: TypesStore
    @EnvironmentObject private var router: Router
    @State private var showDeleteAlert = false
    @State private var typeToDelete: TowerType?

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    ForEach(store.types) { type in
                        SwipeableTypeCard(
                            type: type,
                            onTap: { router.push(.typeDetail(type)) },
                            onEdit: { router.push(.editType(type)) },
                            onDelete: {
                                typeToDelete = type
                                showDeleteAlert = true
                            }
                        )
                    }

                    Button {
                        router.push(.createType)
                    } label: {
                        Text("Create Custom Type")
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
        .alert("Delete type?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let type = typeToDelete {
                    store.deleteType(type)
                }
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    private var header: some View {
        HStack {
            Text("Tower Types")
                .font(DesignSystem.Fonts.title())
                .foregroundColor(DesignSystem.Colors.titleBlack)
            Spacer()
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 10)
    }
}

private struct SwipeableTypeCard: View {
    let type: TowerType
    let onTap: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @EnvironmentObject private var store: TypesStore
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
        .contentShape(Rectangle())
        .onTapGesture {
            if dragOffset == 0 {
                onTap()
            }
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
            typeImage
                .frame(width: DesignSystem.Spacing.cardImageWidth, height: DesignSystem.Spacing.cardHeight)
                .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(type.name)
                    .font(DesignSystem.Fonts.title())
                    .foregroundColor(DesignSystem.Colors.titleBlack)

                Text(type.descriptionText)
                    .font(DesignSystem.Fonts.body12())
                    .italic()
                    .foregroundColor(DesignSystem.Colors.titleBlack)
                    .lineLimit(2)

                if !type.examples.isEmpty {
                    Text("Examples:")
                        .font(DesignSystem.Fonts.captionBold())
                        .foregroundColor(DesignSystem.Colors.titleBlack)
                        .padding(.top, 2)

                    ForEach(type.examples, id: \.self) { example in
                        Text(example)
                            .font(DesignSystem.Fonts.caption())
                            .foregroundColor(DesignSystem.Colors.titleBlack)
                    }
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
    }

    @ViewBuilder
    private var typeImage: some View {
        ZStack {
            if let fileName = type.imageFileName {
                if !fileName.hasSuffix(".jpg") {
                    if let uiImage = UIImage(named: fileName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    }
                } else {
                    let url = store.imageURL(for: fileName)
                    CachedAsyncImage(url: url) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        EmptyView()
                    }
                    .id(fileName)
                }
            } else {
                Color.clear
            }
        }
    }
}

#Preview {
    TowerTypeListView()
        .environmentObject(TypesStore(storage: StorageService()))
        .environmentObject(Router())
}
