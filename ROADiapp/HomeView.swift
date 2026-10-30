import SwiftUI

struct HomeView: View {
    @State private var showScan = false
    @State private var showLibrary = false
    @State private var detected: WarningInfo?

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning" }
        if h < 18 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBG.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text(greeting).font(.title2.bold())
                                Image(systemName: "sun.max").foregroundColor(.appAccent)
                            }
                            Text("Ready to check your car?")
                                .font(.footnote.bold()).foregroundColor(.secondary)
                        }

                        VStack(spacing: 16) {
                            Text("Take photo or upload").font(.footnote.bold())
                            Image(systemName: "camera.fill")
                                .font(.system(size: 64)).foregroundColor(.gray.opacity(0.5))
                                .padding(.vertical, 8)
                            Button { showScan = true } label: {
                                Text("Scan").font(.footnote.bold())
                                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(Color.appAccent).foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Color.cardBG)
                        .cornerRadius(24)
                        .shadow(color: .black.opacity(0.08), radius: 8, y: 3)

                        HStack {
                            Text("Common Signs").font(.subheadline.bold())
                            Spacer()
                            Button("See all ›") { showLibrary = true }
                                .font(.caption).foregroundColor(.secondary)
                        }

                        HStack(spacing: 12) {
                            tile("Engine", "Check Engine")
                            tile("Battery", "Charging System Issue")
                            tile("General", "Master Warning")
                        }
                    }
                    .padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showScan) { ScanView() }
            .navigationDestination(isPresented: $showLibrary) { WarningLibraryView() }
            .navigationDestination(item: $detected) { WarningDetailView(info: $0) }
        }
    }

    private func tile(_ title: String, _ id: String) -> some View {
        Button {
            if let info = WarningData.info(for: id) { detected = info }
        } label: {
            VStack(spacing: 10) {
                WarningIcon(id: id, size: 30)
                Text(title).font(.caption2.bold()).foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 18)
            .background(Color.cardBG).cornerRadius(14)
            .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
        }
    }
}


