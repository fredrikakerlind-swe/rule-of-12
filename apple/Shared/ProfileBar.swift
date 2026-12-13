import SwiftUI

/// The shot as a strip: fringe, green, landing ring and flag.
struct ProfileBar: View {
    let total: Double
    let edge: Double
    let carry: Double
    var height: CGFloat = 16

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let span = max(total, 0.01)
            let edgeX = CGFloat(min(max(edge / span, 0), 1)) * w
            let landX = CGFloat(min(max(carry / span, 0), 1)) * w
            let ring = height * 0.65

            ZStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(Color(red: 0.18, green: 0.42, blue: 0.2))
                        .frame(width: edgeX)
                    Rectangle()
                        .fill(Color(red: 0.37, green: 0.70, blue: 0.35))
                }
                .frame(height: height * 0.6)
                .clipShape(Capsule())

                Circle()
                    .strokeBorder(Color.red, lineWidth: 2)
                    .frame(width: ring, height: ring)
                    .offset(x: landX - ring / 2)

                Rectangle()
                    .fill(Color.primary)
                    .frame(width: 2, height: height)
                    .offset(x: w - 2)
            }
            .frame(height: height)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
