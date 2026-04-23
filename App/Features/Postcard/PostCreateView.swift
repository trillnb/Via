import SwiftUI

struct PostCreateView: View {
    let trip: Trip
    let postcardImage: UIImage?

    @StateObject private var vm = PostCreateViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        if let img = postcardImage {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                        }

                        ZStack(alignment: .topLeading) {
                            if vm.caption.isEmpty {
                                Text("Расскажи о путешествии...")
                                    .foregroundColor(.viaTextSecondary)
                                    .padding(16)
                            }
                            TextEditor(text: $vm.caption)
                                .foregroundColor(.viaText)
                                .scrollContentBackground(.hidden)
                                .background(Color.viaSurface)
                                .frame(minHeight: 100)
                                .cornerRadius(12)
                        }

                        visibilityPicker

                        Button("Опубликовать") {
                            Task {
                                await vm.publish(trip: trip)
                                dismiss()
                            }
                        }
                        .buttonStyle(ViaButtonStyle())
                        .disabled(vm.isLoading)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Публикация")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }.foregroundColor(.viaTextSecondary)
                }
            }
        }
        .overlay {
            if vm.isLoading { ProgressView().tint(.viaPrimary) }
        }
    }

    private var visibilityPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Видимость")
                .font(.system(size: 14))
                .foregroundColor(.viaTextSecondary)
            Picker("Видимость", selection: $vm.visibility) {
                Text("Публичный").tag(TripVisibility.public)
                Text("Для друзей").tag(TripVisibility.friends)
                Text("Приватный").tag(TripVisibility.private)
            }
            .pickerStyle(.segmented)
        }
    }
}
