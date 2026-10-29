
import SwiftUI

struct HomePageView: View {

    var body: some View {

        NavigationStack {

            ZStack {

                // Background

                Color("BackRound")
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 32) {

                    // MARK: - Header

                    VStack(alignment: .leading, spacing: 12) {

                        HStack(spacing: 12) {

                            Text("Good morning")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.black)

                            Image(systemName: "sun.max")
                                .font(.system(size: 24))
                                .foregroundColor(.orange)
                        }

                        Text("Ready to check your car?")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 40)

                    // MARK: - Scan Card

                    VStack(spacing: 40) {

                        Text("Take photo or upload")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)

                        Image(systemName: "camera.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.gray.opacity(0.45))
                            .frame(width: 160, height: 100)

                        NavigationLink(destination: ContentView()) {

                            Text("Scan")
                                .font(
                                    .system(
                                        size: 16,
                                        weight: .semibold
                                    )
                                )
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    Color(
                                        red: 0.96,
                                        green: 0.49,
                                        blue: 0.19
                                    )
                                )
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 24)
                    .background(
                        Color(
                            red: 0.93,
                            green: 0.91,
                            blue: 0.87
                        )
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 24)
                    )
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
                                .font(
                                    .system(
                                        size: 20,
                                        weight: .bold
                                    )
                                )
                                .foregroundColor(.black)

                            Spacer()

                            // See All Navigation

                            NavigationLink(destination: SeeAllView()) {

                                Text("See all >")
                                    .font(
                                        .system(
                                            size: 14,
                                            weight: .medium
                                        )
                                    )
                                    .foregroundColor(.gray)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 24)

                        // MARK: - Sign Cards

                        HStack(spacing: 12) {

                            SignCardView(
                                iconName: "engine.combustion",
                                title: "Engine"
                            )

                            SignCardView(
                                iconName: "carBattery",
                                title: "Battery"
                            )

                            SignCardView(
                                iconName: "exclamationmark",
                                title: "General"
                            )
                        }
                        .padding(.horizontal, 24)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.top, 0)
                .padding(.bottom, 24)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - See All Page

struct SeeAllView: View {

    var body: some View {

        ZStack {

            Color("BackRound")
                .ignoresSafeArea()

            // الصفحة فاضية حاليًا، تقدرين تضيفين محتواها لاحقًا
        }
        .navigationTitle("Common Signs")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Common Signs Card

struct SignCardView: View {

    var iconName: String
    var title: String

    private let iconColor = Color(
        red: 0.96,
        green: 0.49,
        blue: 0.19
    )

    var body: some View {

        VStack(spacing: 12) {

            // Car battery icon or SF Symbol

            Group {

                if iconName == "carBattery" {

                    ZStack {

                        // Battery body

                        RoundedRectangle(cornerRadius: 4)
                            .stroke(
                                iconColor,
                                lineWidth: 2
                            )
                            .frame(width: 32, height: 21)

                        // Positive and negative signs

                        HStack(spacing: 7) {
                            Text("+")
                            Text("−")
                        }
                        .font(
                            .system(
                                size: 11,
                                weight: .bold
                            )
                        )
                        .foregroundColor(iconColor)

                        // Battery terminals

                        VStack {

                            HStack(spacing: 14) {

                                RoundedRectangle(cornerRadius: 1)
                                    .fill(iconColor)
                                    .frame(width: 6, height: 4)

                                RoundedRectangle(cornerRadius: 1)
                                    .fill(iconColor)
                                    .frame(width: 6, height: 4)
                            }

                            Spacer(minLength: 0)
                        }
                        .frame(height: 27)
                    }

                } else {

                    Image(systemName: iconName)
                }
            }
            .font(.system(size: 24))
            .foregroundColor(iconColor)
            .frame(height: 30)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(
            Color(
                UIColor(
                    red: 0.90,
                    green: 0.89,
                    blue: 0.86,
                    alpha: 1.0
                )
            )
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
        .shadow(
            color: .black.opacity(0.10),
            radius: 4,
            x: 0,
            y: 3
        )
    }
}

#Preview {
    HomePageView()
}
