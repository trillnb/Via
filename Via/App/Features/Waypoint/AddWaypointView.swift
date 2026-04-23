import SwiftUI
import PhotosUI
import CoreLocation

@MainActor
struct AddWaypointView: View {
    let tripID: UUID
    let currentLocation: CLLocationCoordinate2D?
    let onSave: (Waypoint) -> Void

    @StateObject private var vm = AddWaypointViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var photosPickerItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        photoSection

                        VStack(spacing: 12) {
                            TextField("Название места", text: $vm.title)
                                .textFieldStyle(ViaTextFieldStyle())

                            ZStack(alignment: .topLeading) {
                                if vm.description.isEmpty {
                                    Text("Описание (до 280 символов)")
                                        .foregroundColor(.viaTextSecondary)
                                        .padding(16)
                                }
                                TextEditor(text: $vm.description)
                                    .foregroundColor(.viaText)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.viaSurface)
                                    .frame(minHeight: 100)
                                    .cornerRadius(12)
                                    .onChange(of: vm.description) { _, v in
                                        if v.count > 280 { vm.description = String(v.prefix(280)) }
                                    }
                            }
                        }

                        categoryPicker

                        Button("Сохранить точку") {
                            Task {
                                if let w = await vm.save(tripID: tripID, location: currentLocation) {
                                    onSave(w)
                                    dismiss()
                                }
                            }
                        }
                        .buttonStyle(ViaButtonStyle())
                        .disabled(vm.isLoading)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Точка интереса")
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
                    await MainActor.run { selectedImage = img; vm.selectedImage = img }
                }
            }
        }
    }

    private var photoSection: some View {
        PhotosPicker(selection: $photosPickerItem, matching: .images) {
            Group {
                if let img = selectedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "camera")
                            .font(.system(size: 32))
                            .foregroundColor(.viaPrimary)
                        Text("Добавить фото")
                            .font(.system(size: 14))
                            .foregroundColor(.viaTextSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 160)
                    .background(Color.viaSurface)
                }
            }
            .frame(height: 160)
            .cornerRadius(12)
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WaypointCategory.allCases, id: \.self) { cat in
                    Button {
                        vm.category = cat
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: cat.icon)
                            Text(cat.displayName)
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(vm.category == cat ? .white : .viaTextSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(vm.category == cat ? Color.viaPrimary : Color.viaSurface)
                        .cornerRadius(20)
                    }
                }
            }
        }
    }
}
