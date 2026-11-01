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

                    VStack(alignment: .leading, spacing: 32) {

                        // MARK: - Header

                        VStack(alignment: .leading, spacing: 12) {

                            HStack(spacing: 12) {

                                Text(greeting)
                                    .font(.system(size: 32, weight: .bold))

                                Image(systemName: "sun.max")
                                    .font(.system(size: 24))
                                    .foregroundColor(.appAccent)
                            }

                            Text("Ready to check your car?")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 40)

                        // MARK: - Scan Card

                        VStack(spacing: 40) {

                            Text("Take photo or upload")
                                .font(.system(size: 16, weight: .semibold))

                            Image(systemName: "camera.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.gray.opacity(0.45))
                                .frame(width: 160, height: 100)

                            Button {
                                showScan = true
                            } label: {

                                Text("Scan")
                                    .font(.system(size: 16, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.appAccent)
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 24)
                        .frame(maxWidth: .infinity)
                        .background(Color.cardBG)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(
                            color: .black.opacity(0.12),
                            radius: 5,
                            x: 0,
                            y: 5
                        )
                        .padding(.horizontal, 20)

                        // MARK: - Common Signs

                        VStack(alignment: .leading, spacing: 28) {

                            HStack {

                                Text("Common Signs")
                                    .font(.system(size: 20, weight: .bold))

                                Spacer()

                                Button("See all ›") {
                                    showLibrary = true
                                }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 24)

                            VStack(spacing: 12) {

                                HStack(spacing: 12) {

                                    tile("Engine", "Check Engine")
                                    tile("Battery", "Charging System Issue")
                                    tile("General", "Master Warning")
                                }

                                HStack(spacing: 12) {

                                    tile("Airbag", "SRS-Airbag")
                                    tile("Steering", "Electronic Power Steering Warning")
                                    tile("ABS", "Anti-lock brake system ABS")
                                }
                            }
                            .padding(.horizontal, 24)
                        }

                    }
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showScan) {
                ScanView()
            }
            .navigationDestination(isPresented: $showLibrary) {
                WarningLibraryView()
            }
            .navigationDestination(item: $detected) { info in
                WarningDetailView(info: info)
            }
        }
    }

    // MARK: - Sign Cards

    private func tile(_ title: String, _ id: String) -> some View {

        Button {

            if let info = WarningData.info(for: id) {
                detected = info
            }

        } label: {

            VStack(spacing: 12) {

                WarningIcon(id: id, size: 24)

                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, minHeight: 104)
            .background(Color.cardBG)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(
                color: .black.opacity(0.10),
                radius: 4,
                x: 0,
                y: 3
            )
        }
        .buttonStyle(.plain)
    }
}



