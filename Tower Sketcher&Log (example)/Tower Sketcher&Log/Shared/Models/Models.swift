import Foundation
import SwiftUI

struct TowerType: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var descriptionText: String
    var examples: [String]
    var imageFileName: String?

    init(id: UUID = UUID(), name: String = "", descriptionText: String = "", examples: [String] = [], imageFileName: String? = nil) {
        self.id = id
        self.name = name
        self.descriptionText = descriptionText
        self.examples = examples
        self.imageFileName = imageFileName
    }
}

extension TowerType {
    static let defaults: [TowerType] = [
        TowerType(
            name: "Box",
            descriptionText: "Simple geometry with maximum space efficiency.",
            examples: [
                "John Hancock Center — diagonal bracing",
                "Willis Tower — bundled tube system"
            ],
            imageFileName: "type_Box"
        ),
        TowerType(
            name: "Needle",
            descriptionText: "Minimal base with extreme vertical emphasis.",
            examples: [
                "Burj Khalifa — vertical dominance",
                "Shanghai Tower — aerodynamic height"
            ],
            imageFileName: "type_Needle"
        ),
        TowerType(
            name: "Sculpture",
            descriptionText: "Expressive form defining the identity of the building.",
            examples: [
                "Turning Torso — twisted form",
                "Absolute World Towers — flowing curves"
            ],
            imageFileName: "type_Sculpture"
        ),
        TowerType(
            name: "Multi-Core",
            descriptionText: "Multiple vertical towers connected into one system.",
            examples: [
                "Petronas Towers — twin connection",
                "Marina Bay Sands — unified structure"
            ],
            imageFileName: "type_Multi-Core"
        )
    ]
}

enum Purpose: String, Codable, CaseIterable, Hashable {
    case residential = "Residential"
    case cultural = "Cultural"
    case ecological = "Ecological"
    case mixed = "Mixed"
}

enum TowerShape: String, Codable, CaseIterable, Hashable {
    case cylinder = "Cylinder"
    case pyramid = "Pyramid"
    case spiral = "Spiral"
    case prism = "Prism"
}

enum DrawingStyle: String, Codable, CaseIterable, Hashable {
    case needle = "Needle"
    case stepped = "Stepped"
    case smooth = "Smooth"
    case fragmented = "Fragmented"
}

struct DrawingLine: Codable, Hashable {
    var points: [CGPoint]
    var style: DrawingStyle

    enum CodingKeys: String, CodingKey {
        case points, style
    }

    init(points: [CGPoint] = [], style: DrawingStyle = .needle) {
        self.points = points
        self.style = style
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        style = try container.decode(DrawingStyle.self, forKey: .style)
        let rawPoints = try container.decode([[String: CGFloat]].self, forKey: .points)
        points = rawPoints.compactMap { dict in
            guard let x = dict["x"], let y = dict["y"] else { return nil }
            return CGPoint(x: x, y: y)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(style, forKey: .style)
        let rawPoints = points.map { ["x": $0.x, "y": $0.y] }
        try container.encode(rawPoints, forKey: .points)
    }
}

struct Project: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var purpose: Purpose?
    var shape: TowerShape?
    var style: DrawingStyle?
    var descriptionText: String
    var typeName: String
    var sketchLines: [DrawingLine]
    var sketchImageFileName: String?
    var imageFileName: String?

    init(id: UUID = UUID(), name: String = "", purpose: Purpose? = nil, shape: TowerShape? = nil, style: DrawingStyle? = nil, descriptionText: String = "", typeName: String = "", sketchLines: [DrawingLine] = [], sketchImageFileName: String? = nil, imageFileName: String? = nil) {
        self.id = id
        self.name = name
        self.purpose = purpose
        self.shape = shape
        self.style = style
        self.descriptionText = descriptionText
        self.typeName = typeName
        self.sketchLines = sketchLines
        self.sketchImageFileName = sketchImageFileName
        self.imageFileName = imageFileName
    }
}
