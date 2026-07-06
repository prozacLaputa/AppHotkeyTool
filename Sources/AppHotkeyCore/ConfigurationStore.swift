import Foundation

public enum ConfigurationStoreError: Error {
    case applicationSupportUnavailable
}

public final class ConfigurationStore: @unchecked Sendable {
    public let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileURL: URL? = nil) throws {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            guard let supportURL = FileManager.default.urls(
                for: .applicationSupportDirectory,
                in: .userDomainMask
            ).first else {
                throw ConfigurationStoreError.applicationSupportUnavailable
            }

            self.fileURL = supportURL
                .appendingPathComponent("AppHotkeyTool", isDirectory: true)
                .appendingPathComponent("config.json")
        }

        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        decoder = JSONDecoder()
    }

    public func loadOrCreateDefault() throws -> HotkeyConfiguration {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            let data = try Data(contentsOf: fileURL)
            return try decoder.decode(HotkeyConfiguration.self, from: data)
        }

        let configuration = HotkeyConfiguration.defaultConfig
        try save(configuration)
        return configuration
    }

    public func save(_ configuration: HotkeyConfiguration) throws {
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        let data = try encoder.encode(configuration)
        try data.write(to: fileURL, options: [.atomic])
    }
}
