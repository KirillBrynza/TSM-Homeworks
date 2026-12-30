import SwiftUI

struct LoginView: View {

    @ObservedObject var viewModel: AuthViewModel

    var onShowRegister: () -> Void

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: 24) {

            Spacer()

            Image(systemName: "car.fill")
                .font(.system(size: 55))
                .foregroundStyle(.blue)

            VStack(spacing: 8) {
                Text("AutoMarket")
                    .font(.largeTitle.bold())

                Text("Войдите в свой аккаунт")
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 16) {

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                SecureField("Пароль", text: $password)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task {
                    await viewModel.signIn(
                        email: email,
                        password: password
                    )
                }
            } label: {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Войти")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .foregroundStyle(.white)
                .background(Color.blue)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(viewModel.isLoading)

            HStack {
                Text("Нет аккаунта?")

                Button("Зарегистрироваться") {
                    viewModel.errorMessage = nil
                    onShowRegister()
                }
                .fontWeight(.semibold)
            }
            .font(.footnote)

            Spacer()
        }
        .padding(24)
    }
}
