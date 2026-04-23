import SwiftUI

struct StatBadge: View {
    let title: String
    let value: String
    var icon: String? = nil

    var body: some View {
        VStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.viaPrimary)
            }
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.viaText)
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.viaTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.viaSurface)
        .cornerRadius(12)
    }
}
