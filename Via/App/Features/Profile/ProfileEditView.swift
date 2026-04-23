import SwiftUI
import PhotosUI

struct ProfileEditView: View {
    @State var user: ViaUser
    let onSave: (ViaUser) -> Void

    @StateObject private var vm = ProfileEditViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var photosPickerItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        PhotosPicker(selection: $photosPickerItem, matching: .images) {
                            ZStack(alignment: .bottomTrailing) {
                                AsyncImageView(url: user.avatarURL, placeholder: AnyView(
                                    Image(systemName: "person.circle.fill")
                                        .font(.system(size: 80))
                                        .foregroundColor(.viaSurface)
                                ))
                                .frame(width: 96, height: 96)
                                .clipShape(Circle())

                                Image(systemName: "camera.circle.fill")
                                    .font(.system(size: 28))
                                    .foregroundColor(.viaPrimary)
                                    .background(Color.viaBackground)
                                    .clipShape(Circle())
                            }
                        }

                        VStack(spacing: 12) {
                            TextField("Имя", text: Binding(
                                get: { user.displayName ?? "" },
                                set: { user.displayName = $0.isEmpty ? nil : $0 }
                            ))
                            .textFieldStyle(ViaTextFieldStyle())

                            TextField("Username", text: $user.username)
                                .textFieldStyle(ViaTextFieldStyle())
                                .autocapitalization(.none)

                            ZStack(alignment: .topLeading) {
                                if (user.bio ?? "").isEmpty {
                                    Text("О себе...")
                                        .foregroundColor(.viaTextSecondary)
                                        .padding(16)
                                }
                                TextEditor(text: Binding(
                                    get: { user.bio ?? "" },
                                    set: { user.bio = $0.isEmpty ? nil : $0 }
                                ))
                                .foregroundColor(.viaText)
                                .scrollContentBackground(.hidden)
                                .background(Color.viaSurface)
                                .frame(minHeight: 100)
                                .cornerRadius(12)
                            }
                        }

                        Button("Сохранить") {
                            Task {
                                await vm.save(user: user)
                                onSave(user)
                                dismiss()
                            }
                        }
                        .buttonStyle(ViaButtonStyle())
                        .disabled(vm.isLoading)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Редактировать профиль")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }.foregroundColor(.viaTextSecondary)
                }
            }
        }
        .onChange(of: photosPickerItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    if let url = try? await ImageService.shared.uploadAvatar(img, userID: user.id) {
                        await MainActor.run { user.avatarURL = url }
                    }
                }
            }
        }
    }
}
