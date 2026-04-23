import SwiftUI

struct OnboardingSlide: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
}

struct OnboardingView: View {
    @Binding var isComplete: Bool
    @State private var currentPage = 0

    private let slides: [OnboardingSlide] = [
        OnboardingSlide(icon: "map.fill", title: "Записывай маршрут", subtitle: "Запусти GPS-трекинг и фиксируй каждый шаг путешествия"),
        OnboardingSlide(icon: "camera.fill", title: "Добавляй точки", subtitle: "Отмечай интересные места с фото и описанием прямо на маршруте"),
        OnboardingSlide(icon: "photo.on.rectangle", title: "Получай открытку", subtitle: "По итогам путешествия — красивый коллаж с маршрутом и фото")
    ]

    var body: some View {
        ZStack {
            Color.viaBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(Array(slides.enumerated()), id: \.element.id) { index, slide in
                        slideView(slide).tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: 20) {
                    HStack(spacing: 8) {
                        ForEach(0..<slides.count, id: \.self) { i in
                            Circle()
                                .fill(i == currentPage ? Color.viaPrimary : Color.viaSurface)
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }

                    Button(currentPage < slides.count - 1 ? "Далее" : "Начать") {
                        if currentPage < slides.count - 1 {
                            withAnimation { currentPage += 1 }
                        } else {
                            isComplete = true
                        }
                    }
                    .buttonStyle(ViaButtonStyle())
                    .padding(.horizontal, 24)

                    if currentPage < slides.count - 1 {
                        Button("Пропустить") { isComplete = true }
                            .font(.system(size: 15))
                            .foregroundColor(.viaTextSecondary)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func slideView(_ slide: OnboardingSlide) -> some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: slide.icon)
                .font(.system(size: 80))
                .foregroundColor(.viaPrimary)
            Text(slide.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.viaText)
            Text(slide.subtitle)
                .font(.system(size: 17))
                .foregroundColor(.viaTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
}
