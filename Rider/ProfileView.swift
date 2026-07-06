import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var session: UserSession
    @State private var showEditProfile = false

    private let menuItems: [(icon: String, label: String)] = [
        ("clock.arrow.circlepath",                  "My Rides"),
        ("wallet.pass.fill",                        "Wallet & Payments"),
        ("mappin.and.ellipse",                      "Saved Places"),
        ("arrow.triangle.swap",                     "Favorite Routes"),
        ("phone.fill",                              "Emergency SOS Contact"),
        ("questionmark.circle",                     "Help & Support"),
        ("gearshape",                               "Settings"),
        ("rectangle.portrait.and.arrow.right",      "Logout"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerSection
                    profileBody
                }
            }
            RyduuTabBar()
        }
        .background(Color.white)
        .ignoresSafeArea(edges: .top)
        .task {
            if session.currentUser == nil {
                await session.load()
            }
        }
        .alert("Error", isPresented: .constant(session.loadError != nil), actions: {
            Button("OK") { session.loadError = nil }
        }, message: {
            Text(session.loadError ?? "")
        })
        .sheet(isPresented: $showEditProfile) {
            EditProfileSheet()
                .environmentObject(session)
        }
    }

    // MARK: - Header (green zone + avatar)

    private var headerSection: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.Ryduu.darkGreen

                VStack(spacing: 0) {
                    topBar
                        .padding(.top, geo.safeAreaInsets.top + 12)

                    Spacer().frame(height: 16)

                    avatar
                        .padding(.bottom, -44)
                }
            }
        }
        .frame(height: 200)
    }

    private var topBar: some View {
        HStack {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(Color.white)

            Spacer()

            Text("Profile")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.white)

            Spacer()

            Image(systemName: "bell.fill")
                .font(.system(size: 20))
                .foregroundStyle(Color.white)
        }
        .padding(.horizontal, 20)
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(Color.Ryduu.yellow)
                .frame(width: 96, height: 96)
            Circle()
                .fill(Color.white)
                .frame(width: 88, height: 88)
            Image(systemName: "person.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .foregroundStyle(Color.Ryduu.gray1)
        }
    }

    // MARK: - White body

    private var profileBody: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 56)

            Text(session.displayName)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.primary)

            Spacer().frame(height: 4)

            Text(session.displayPhone)
                .font(.system(size: 15))
                .foregroundStyle(Color.Ryduu.gray1)

            Spacer().frame(height: 20)

            editProfileButton

            Spacer().frame(height: 16)

            statsRow

            Spacer().frame(height: 8)

            menuList
        }
        .background(Color.white)
    }

    private var editProfileButton: some View {
        Button("Edit Profile") { showEditProfile = true }
            .font(.system(size: 16, weight: .medium))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.Ryduu.green)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 20)
    }

    private var statsRow: some View {
        HStack(spacing: 0) {
            statCell(label: "Total Rides",    value: "87")
            Divider().frame(height: 44)
            statCell(label: "Total Distance", value: "1500 Km")
            Divider().frame(height: 44)
            statCell(label: "Total Saved",    value: "$1,240")
        }
        .padding(.vertical, 14)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    private func statCell(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Color.Ryduu.gray1)
                .multilineTextAlignment(.center)
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.primary)
        }
        .frame(maxWidth: .infinity)
    }

    private var menuList: some View {
        VStack(spacing: 0) {
            ForEach(menuItems.indices, id: \.self) { i in
                let item = menuItems[i]
                menuRow(icon: item.icon, label: item.label) {
                    if item.label == "Logout" {
                        session.logout()
                        router.navigate(to: .login)
                    } else if item.label == "Wallet & Payments" {
                        router.navigate(to: .wallet)
                    }
                }
                if i < menuItems.count - 1 {
                    Divider().padding(.leading, 56)
                }
            }
        }
        .padding(.top, 8)
    }

    private func menuRow(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(label == "Logout" ? Color.red : Color.primary)
                    .frame(width: 24)

                Text(label)
                    .font(.system(size: 15))
                    .foregroundStyle(label == "Logout" ? Color.red : Color.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.Ryduu.gray2)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Edit Profile Sheet

private struct EditProfileSheet: View {
    @EnvironmentObject var session: UserSession
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var email: String = ""
    @State private var gender: String = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var photoPickerItem: PhotosPickerItem?
    @State private var selectedPhoto: UIImage?
    @State private var showPhotoSource = false
    @State private var showCamera = false
    @State private var showLibrary = false

    private let genderOptions = ["Male", "Female", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        Button {
                            showPhotoSource = true
                        } label: {
                            ZStack(alignment: .bottomTrailing) {
                                Group {
                                    if let selectedPhoto {
                                        Image(uiImage: selectedPhoto)
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        Image(systemName: "person.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .padding(16)
                                            .foregroundColor(Color.Ryduu.gray1)
                                    }
                                }
                                .frame(width: 88, height: 88)
                                .background(Color.Ryduu.inputBackground)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.Ryduu.green, lineWidth: 2))

                                Image(systemName: "camera.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(6)
                                    .background(Color.Ryduu.green)
                                    .clipShape(Circle())
                                    .offset(x: 2, y: 2)
                            }
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 8)
                }

                Section("Personal Info") {
                    HStack {
                        Text("Name")
                            .foregroundColor(Color.Ryduu.gray1)
                        TextField("Full name", text: $name)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Email")
                            .foregroundColor(Color.Ryduu.gray1)
                        TextField("Email address", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Gender") {
                    Picker("Gender", selection: $gender) {
                        ForEach(genderOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                }

                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.system(size: 13))
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Color.Ryduu.gray1)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Save") { save() }
                            .fontWeight(.semibold)
                            .foregroundColor(Color.Ryduu.green)
                    }
                }
            }
            .onAppear { prefill() }
            .onChange(of: photoPickerItem) { item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let image = UIImage(data: data) else { return }
                    selectedPhoto = image
                }
            }
            .confirmationDialog("Choose Photo", isPresented: $showPhotoSource, titleVisibility: .visible) {
                Button("Take Selfie") { showCamera = true }
                PhotosPicker(selection: $photoPickerItem, matching: .images) {
                    Text("Choose from Library")
                }
                Button("Cancel", role: .cancel) { }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraView(image: $selectedPhoto)
                    .ignoresSafeArea()
            }
        }
    }

    private func prefill() {
        name   = session.currentUser?.name   ?? ""
        email  = session.currentUser?.email  ?? ""
        gender = session.currentUser?.gender ?? ""
    }

    private func save() {
        isSaving = true
        errorMessage = nil
        let update = UserUpdate(
            name:          name.isEmpty  ? nil : name,
            email:         email.isEmpty ? nil : email,
            gender:        gender.isEmpty ? nil : gender,
            profile_photo: nil
        )
        Task {
            do {
                let updated = try await AuthService.shared.updateProfile(update)
                session.currentUser = updated
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}

// MARK: - Camera View

private struct CameraView: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraDevice = .front
        picker.allowsEditing = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView

        init(_ parent: CameraView) { self.parent = parent }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            parent.image = (info[.editedImage] ?? info[.originalImage]) as? UIImage
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppRouter())
        .environmentObject(UserSession())
}
