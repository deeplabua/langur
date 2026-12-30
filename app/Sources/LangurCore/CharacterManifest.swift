import Foundation

/// `character.json`: the parts of a character and how it moves. Data only.
public struct CharacterManifest: Decodable, Sendable {
    public struct Part: Decodable, Sendable {
        public let id: String
        public let image: String
        public let parent: String?
        /// Rotation point on the canvas; child parts use canvas coordinates too.
        public let position: [Double]
        /// The same point inside the image, as a fraction of its size.
        public let anchor: [Double]
        public let z: Double
        /// Extra tilt of the part during fast movement, in degrees.
        public let swing: Double?
        /// Normal opacity; 0 for eyelids, which only blinking and sleep show.
        public let opacity: Double?
    }

    public struct Transform: Decodable, Equatable, Sendable {
        public let rotation, scale, x, y: Double
        /// Added to the normal opacity of the part.
        public let opacity: Double

        public static let identity = Transform()

        public init(rotation: Double = 0, scale: Double = 1, x: Double = 0, y: Double = 0, opacity: Double = 0) {
            self.rotation = rotation
            self.scale = scale
            self.x = x
            self.y = y
            self.opacity = opacity
        }

        /// The language pose combined with an addition such as sleep.
        public func adding(_ other: Transform) -> Transform {
            Transform(
                rotation: rotation + other.rotation, scale: scale * other.scale,
                x: x + other.x, y: y + other.y, opacity: opacity + other.opacity
            )
        }

        enum CodingKeys: String, CodingKey { case rotation, scale, x, y, opacity }

        public init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            rotation = try values.decodeIfPresent(Double.self, forKey: .rotation) ?? 0
            scale = try values.decodeIfPresent(Double.self, forKey: .scale) ?? 1
            x = try values.decodeIfPresent(Double.self, forKey: .x) ?? 0
            y = try values.decodeIfPresent(Double.self, forKey: .y) ?? 0
            opacity = try values.decodeIfPresent(Double.self, forKey: .opacity) ?? 0
        }
    }

    public struct Motion: Decodable, Sendable {
        public let stiffness, damping, swing: Double
    }

    public enum Problem: Error, Equatable {
        case unsupportedFormat(Int)
        case invalid(String)
    }

    public static let supportedFormat = 1
    static let maxCanvas = 128.0
    static let maxParts = 32

    public let format: Int
    public let id, name: String
    public let size, grip: [Double]
    public let parts: [Part]
    public let poses: [String: [String: Transform]]
    /// Poses for layouts, in order. The app decides which layout gets which.
    public let layoutPoses: [String]
    public let motion: Motion
    public let idle: IdleBehavior?

    public static func load(from data: Data) throws -> CharacterManifest {
        struct Header: Decodable { let format: Int }
        let version = try JSONDecoder().decode(Header.self, from: data).format
        guard version == supportedFormat else { throw Problem.unsupportedFormat(version) }
        let manifest = try JSONDecoder().decode(CharacterManifest.self, from: data)
        try manifest.validate()
        return manifest
    }

    /// No number, or no pose with that number: the rest pose.
    public func poseName(slot: Int?) -> String {
        guard let slot, layoutPoses.indices.contains(slot) else { return "rest" }
        return layoutPoses[slot]
    }

    public func pose(slot: Int?) -> [String: Transform] {
        poses[poseName(slot: slot)] ?? [:]
    }

    private func validate() throws {
        func check(_ condition: Bool, _ message: String) throws {
            if !condition { throw Problem.invalid(message) }
        }
        try check(size.count == 2 && size.allSatisfy { $0 > 0 && $0 <= Self.maxCanvas }, "size")
        try check(grip.count == 2, "grip")
        try check(!parts.isEmpty && parts.count <= Self.maxParts, "parts count")
        let byID = Dictionary(parts.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        try check(byID.count == parts.count, "duplicate part id")
        for part in parts {
            try check(part.position.count == 2 && part.anchor.count == 2, "\(part.id): position or anchor")
            try check(Self.isInside(part.image), "\(part.id): image path")
            // A chain of parents longer than the number of parts means a cycle.
            var parent = part.parent
            for _ in parts {
                guard let id = parent else { break }
                guard let next = byID[id] else { throw Problem.invalid("\(part.id): unknown parent \(id)") }
                parent = next.parent
            }
            try check(parent == nil, "\(part.id): parent cycle")
        }
        for (name, pose) in poses {
            for (id, transform) in pose {
                try check(byID[id] != nil, "pose \(name): unknown part \(id)")
                try check(transform.scale > 0 && transform.scale <= 4, "pose \(name): scale of \(id)")
            }
        }
        for pose in layoutPoses { try check(poses[pose] != nil, "layoutPoses: unknown pose \(pose)") }
        try check(Set(layoutPoses).count == layoutPoses.count && layoutPoses.count <= 8, "layoutPoses")
        try check(motion.stiffness > 0 && motion.damping > 0 && abs(motion.swing) <= 90, "motion")
        if let problem = idle?.problem(parts: Set(byID.keys), poses: Set(poses.keys).union(["rest"])) {
            throw Problem.invalid(problem)
        }
    }

    static func isInside(_ path: String) -> Bool {
        !path.isEmpty && !path.hasPrefix("/") && !path.split(separator: "/").contains("..")
    }
}
