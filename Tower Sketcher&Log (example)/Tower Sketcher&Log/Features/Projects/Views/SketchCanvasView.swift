import SwiftUI

struct SketchCanvasView: View {
    @EnvironmentObject private var store: ProjectsStore
    @EnvironmentObject private var router: Router

    @State var project: Project

    @State private var lines: [DrawingLine] = []
    @State private var currentLine: DrawingLine = DrawingLine()
    @State private var selectedStyle: DrawingStyle = .needle
    @State private var showStylePicker = false

    var body: some View {
        VStack(spacing: 0) {
            header
            dashedBorder

            GeometryReader { geo in
                ZStack {
                    DesignSystem.Colors.background

                    Canvas { context, size in
                        for line in lines {
                            drawLine(line, in: &context)
                        }
                        if !currentLine.points.isEmpty {
                            drawLine(currentLine, in: &context)
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let point = value.location
                                if currentLine.points.isEmpty {
                                    currentLine = DrawingLine(points: [point], style: selectedStyle)
                                } else {
                                    currentLine.points.append(point)
                                }
                            }
                            .onEnded { _ in
                                lines.append(currentLine)
                                currentLine = DrawingLine()
                            }
                    )

                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            VStack(alignment: .trailing, spacing: 8) {
                                if showStylePicker {
                                    stylePickerPanel
                                }

                                Button {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        showStylePicker.toggle()
                                    }
                                } label: {
                                    Circle()
                                        .fill(DesignSystem.Colors.blueAccent)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Image(systemName: "square.3.layers.3d")
                                                .font(DesignSystem.Fonts.canvasStyleIcon())
                                                .foregroundColor(DesignSystem.Colors.iconOnAccent)
                                        )
                                }
                            }
                            .padding(.trailing, 16)
                            .padding(.bottom, 16)
                        }
                    }
                }
            }

            dashedBorder
            bottomButtons
        }
        .background(DesignSystem.Colors.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Button {
                    router.pop()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(DesignSystem.Fonts.navChevron())
                        .foregroundColor(DesignSystem.Colors.titleBlack)
                }

                Text(project.typeName.isEmpty ? "Sketch" : project.typeName)
                    .font(DesignSystem.Fonts.title())
                    .foregroundColor(DesignSystem.Colors.titleBlack)

                Spacer()
            }
            .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
            .padding(.vertical, 10)

            Divider()
        }
    }

    private var dashedBorder: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(height: 1)
            .overlay(
                Rectangle()
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                    .foregroundColor(DesignSystem.Colors.strokeLight)
            )
            .padding(.horizontal, 0)
    }

    private var stylePickerPanel: some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(DrawingStyle.allCases, id: \.self) { style in
                Button {
                    selectedStyle = style
                    showStylePicker = false
                } label: {
                    Text(style.rawValue)
                        .font(DesignSystem.Fonts.body14())
                        .foregroundColor(style == selectedStyle ? DesignSystem.Colors.yellowAccent : DesignSystem.Colors.titleBlack)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .contentShape(Rectangle())
                }
                
                if style != DrawingStyle.allCases.last {
                    Divider()
                        .padding(.leading, 16)
                }
            }
        }
        .background(DesignSystem.Colors.background)
        .frame(width: DesignSystem.Spacing.popoverWidth)
        .cornerRadius(12)
        .shadow(color: DesignSystem.Colors.shadowPopover, radius: 8, y: 4)
    }

    private var bottomButtons: some View {
        HStack(spacing: 16) {
            Button {
                lines.removeAll()
            } label: {
                Text("Clear")
                    .font(DesignSystem.Fonts.smallButton())
                    .foregroundColor(DesignSystem.Colors.iconOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.smallButtonHeight)
                    .background(DesignSystem.Colors.blueAccent)
                    .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
            }

            Button(action: saveSketch) {
                Text("Save Sketch")
                    .font(DesignSystem.Fonts.smallButton())
                    .foregroundColor(DesignSystem.Colors.iconOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: DesignSystem.Spacing.smallButtonHeight)
                    .background(DesignSystem.Colors.yellowAccent)
                    .cornerRadius(DesignSystem.Spacing.buttonCornerRadius)
            }
        }
        .padding(.horizontal, DesignSystem.Spacing.screenHorizontal)
        .padding(.vertical, 12)
    }

    private func drawLine(_ line: DrawingLine, in context: inout GraphicsContext) {
        guard line.points.count > 1 else { return }
        var path = Path()
        path.move(to: line.points[0])
        for i in 1..<line.points.count {
            path.addLine(to: line.points[i])
        }

        let lineWidth: CGFloat
        let dash: [CGFloat]

        switch line.style {
        case .needle:
            lineWidth = 1.5
            dash = []
        case .stepped:
            lineWidth = 2.0
            dash = [8, 4]
        case .smooth:
            lineWidth = 2.5
            dash = []
        case .fragmented:
            lineWidth = 1.5
            dash = [3, 3]
        }

        if dash.isEmpty {
            context.stroke(path, with: .color(.black), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        } else {
            context.stroke(path, with: .color(.black), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round, dash: dash))
        }
    }

    private func saveSketch() {
        project.sketchLines = lines
        project.style = selectedStyle

        let rendered = renderSketchImage()
        if let image = rendered {
            project = store.saveSketchImage(image, for: project)
        }

        store.updateProject(project)
        router.popToRoot()
    }

    private func renderSketchImage() -> UIImage? {
        let size = CGSize(width: 300, height: 400)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))

            let context = ctx.cgContext
            for line in lines {
                guard line.points.count > 1 else { continue }
                context.setStrokeColor(UIColor.black.cgColor)
                context.setLineCap(.round)
                context.setLineJoin(.round)

                switch line.style {
                case .needle:
                    context.setLineWidth(1.5)
                    context.setLineDash(phase: 0, lengths: [])
                case .stepped:
                    context.setLineWidth(2.0)
                    context.setLineDash(phase: 0, lengths: [8, 4])
                case .smooth:
                    context.setLineWidth(2.5)
                    context.setLineDash(phase: 0, lengths: [])
                case .fragmented:
                    context.setLineWidth(1.5)
                    context.setLineDash(phase: 0, lengths: [3, 3])
                }

                context.beginPath()
                context.move(to: line.points[0])
                for i in 1..<line.points.count {
                    context.addLine(to: line.points[i])
                }
                context.strokePath()
            }
        }
    }
}

#Preview {
    SketchCanvasView(project: Project(name: "Test", typeName: "Needle"))
        .environmentObject(ProjectsStore(storage: StorageService()))
        .environmentObject(Router())
}
