import SwiftUI

enum Severity: String, Decodable {
    case critical, caution, info

    var title: String {
        switch self {
        case .critical: return "Critical"
        case .caution:  return "Needs attention"
        case .info:     return "Info"
        }
    }
    var color: Color {
        switch self {
        case .critical: return .red
        case .caution:  return .orange
        case .info:     return .green
        }
    }
}

struct WarningInfo: Identifiable, Decodable {
    let id: String          // اسم الفئة من المودل، وهو نفسه اسم الصورة في Assets
    let title: String
    let severity: Severity
    let summary: String
    let what_to_do: String
    let meaning: String
    let causes: [String]
    let guidance: String
}

enum WarningData {
    static let all: [WarningInfo] = {
        guard let url = Bundle.main.url(forResource: "warnings", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([WarningInfo].self, from: data)
        else { return [] }
        return items
    }()

    // الكاميرا تعطي اسم الفئة، وهذي تجيب بياناتها
    static func info(for id: String) -> WarningInfo? {
        all.first { $0.id == id }
    }
}
