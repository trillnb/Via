import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var vm: AuthViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color.viaBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        header

                        VStack(spacing: 16) {
                            if vm.isSignUp {
                                TextField("Username", text: $vm.username)
                                    .textFieldStyle(ViaTextFieldStyle())
                                    .autocapitalization(.none)

                                TextField("Имя (опционально)", text: $vm.displayName)
                                    .textFieldStyle(ViaTextFieldStyle())
                            }

                            TextField("Email", text: $vm.email)
                                .textFieldStyle(ViaTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)

                            SecureField("Пароль", text: $vm.password)
                                .textFieldStyle(ViaTextFieldStyle())
                        }

                        if let error = vm.errorMessage {
                            Text(error)
                                .font(.system(size: 14))
                                .foregroundColor(.viaAccent)
                                .multilineTextAlignment(.center)
                        }

                        Button(vm.isSignUp ? "Зарегистрироваться" : "Войти") {
                            vm.submit()
                        }
                        .buttonStyle(ViaButtonStyle())
                        .disabled(vm.isLoading)

                        if !vm.isSignUp {
                            Button("Забыли пароль?") {
                                vm.resetPassword()
                            }
                            .font(.system(size: 14))
                            .foregroundColor(.viaTextSecondary)
                        }

                        Button(vm.isSignUp ? "Уже есть аккаунт? Войти" : "Нет аккаунта? Зарегистрироваться") {
                            withAnimation { vm.isSignUp.toggle() }
                        }
                        .font(.system(size: 15))
                        .foregroundColor(.viaPrimary)
                    }
                    .padding(24)
                }
            }
            .navigationBarHidden(true)
        }
        .overlay {
            if vm.isLoading { ProgressView().tint(.viaPrimary) }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("Via")
                .font(.system(size: 48, weight: .black))
                .foregroundColor(.viaPrimary)
            Text("Твои путешествия — живые маршруты")
                .font(.system(size: 16))
                .foregroundColor(.viaTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
    }
}
