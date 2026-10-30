import SwiftUI

// MARK: - Theme
extension Color {
    static let appAccent = Color(red: 0.93, green: 0.52, blue: 0.27)
    static let appBG = Color(UIColor { t in
        t.userInterfaceStyle == .dark
        ? UIColor(red: 0.125, green: 0.125, blue: 0.133, alpha: 1)
        : UIColor(red: 0.91, green: 0.89, blue: 0.85, alpha: 1)
    })
    static let cardBG = Color(UIColor { t in
        t.userInterfaceStyle == .dark
        ? UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1)
        : UIColor(red: 0.95, green: 0.94, blue: 0.91, alpha: 1)
    })
    static let rowBG = Color(red: 0.17, green: 0.17, blue: 0.18)
}

extension Severity {
    var tint: Color {
        switch self {
        case .critical: return Color(red: 0.88, green: 0.27, blue: 0.24)
        case .caution:  return Color(red: 0.96, green: 0.73, blue: 0.24)
        case .info:     return Color(red: 0.36, green: 0.78, blue: 0.42)
        }
    }
    var headline: Color { self == .caution ? .appAccent : tint }
}

extension WarningInfo: Hashable {
    static func == (a: WarningInfo, b: WarningInfo) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - الأيقونة (تستخدم صورة من Assets إذا موجودة باسم id، وإلا رمز نظام)
struct WarningIcon: View {
    let id: String
    var size: CGFloat = 24

    var body: some View {
        if UIImage(named: id) != nil {
            Image(id).resizable().scaledToFit().frame(width: size, height: size)
        } else {
            Image(systemName: Self.symbol(for: id))
                .font(.system(size: size * 0.85))
                .foregroundColor(.appAccent)
                .frame(width: size, height: size)
        }
    }

    static func symbol(for id: String) -> String {
        switch id {
        case "Check Engine": return "engine.combustion"
        case "Charging System Issue": return "minus.plus.batteryblock"
        case "Low Engine Oil Warning": return "drop.fill"
        case "Engine Overheating Warning": return "thermometer.high"
        case "Low Fuel": return "fuelpump"
        case "Electronic Power Steering Warning": return "steeringwheel"
        case "Door open": return "door.left.hand.open"
        case "SRS-Airbag": return "person.fill"
        case "Seat Belt": return "figure.seated.seatbelt"
        case "Low beam", "SideLamp": return "lightbulb"
        case "FrontFogLight": return "cloud.fog"
        case "Lane Departure": return "arrow.left.and.right"
        case "Master Warning", "Central Warning lamp", "Electronic Stability Problem":
            return "exclamationmark.triangle"
        default: return "exclamationmark.circle"
        }
    }
}

// MARK: - مكونات الشرح
struct AccordionRow<Content: View>: View {
    let title: String
    let content: () -> Content
    @State private var open = false

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack {
                    Text(title).font(.footnote.bold())
                    Spacer()
                    Image(systemName: "chevron.down").font(.caption2)
                        .rotationEffect(.degrees(open ? 180 : 0))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14).padding(.vertical, 12)
            }
            if open {
                content()
                    .font(.footnote).foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 14).padding(.bottom, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color.rowBG)
        .cornerRadius(10)
    }
}

struct WarningDetailContent: View {
    let info: WarningInfo

    var body: some View {
        VStack(spacing: 16) {
            WarningIcon(id: info.id, size: 84).padding(.top, 4)
            Text(info.title).font(.headline).multilineTextAlignment(.center)

            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle().fill(info.severity.headline).frame(width: 34, height: 34)
                    Text("!").font(.headline.bold()).foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(info.severity.title).font(.footnote.bold())
                        .foregroundColor(info.severity.headline)
                    Text(info.summary).font(.caption)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBG).cornerRadius(16)
            .shadow(color: .black.opacity(0.08), radius: 6, y: 2)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb.fill").foregroundColor(.appAccent).font(.caption)
                    Text("What should I do?").font(.footnote.bold())
                }
                Text(info.what_to_do).font(.caption)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBG).cornerRadius(16)
            .shadow(color: .black.opacity(0.08), radius: 6, y: 2)

            AccordionRow("What it means?") { Text(info.meaning) }
            AccordionRow("Possible causes") {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(info.causes, id: \.self) { Text("• \($0)") }
                }
            }
            AccordionRow("Full guidance") { Text(info.guidance) }
        }
    }
}

struct WarningDetailView: View {
    let info: WarningInfo

    var body: some View {
        ZStack {
            Color.appBG.ignoresSafeArea()
            ScrollView {
                WarningDetailContent(info: info).padding(20)
            }
        }
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - المكتبة
struct WarningLibraryView: View {
    @State private var search = ""
    @State private var filter: Severity? = nil

    private var items: [WarningInfo] {
        WarningData.all.filter { w in
            (filter == nil || w.severity == filter) &&
            (search.isEmpty || w.title.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        ZStack {
            Color.appBG.ignoresSafeArea()
            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(.appAccent)
                    TextField("", text: $search,
                              prompt: Text("Search warning signs...").foregroundColor(.gray))
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(Color.rowBG)
                .clipShape(Capsule())

                HStack(spacing: 8) {
                    chip("All", nil, .appAccent)
                    chip("Critical", .critical, Severity.critical.tint)
                    chip("Caution", .caution, Severity.caution.tint)
                    chip("Info", .info, Severity.info.tint)
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(items) { w in
                            NavigationLink {
                                WarningDetailView(info: w)
                            } label: {
                                row(w)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .padding(.horizontal, 16)
        }
        .navigationTitle("Warning Library")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ w: WarningInfo) -> some View {
        HStack(spacing: 12) {
            WarningIcon(id: w.id, size: 24)
            Text(w.title).font(.footnote.bold()).foregroundColor(.white)
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 14).padding(.vertical, 14)
        .background(Color.rowBG)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(filter == nil ? Color.clear : w.severity.tint, lineWidth: 1.2)
        )
    }

    private func chip(_ title: String, _ value: Severity?, _ color: Color) -> some View {
        Button { filter = value } label: {
            Text(title).font(.caption2.bold())
                .frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(filter == value ? color : Color.cardBG)
                .foregroundColor(filter == value ? .black : .primary)
                .clipShape(Capsule())
        }
    }
}
