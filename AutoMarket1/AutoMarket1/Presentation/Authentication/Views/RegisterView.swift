import SwiftUI

struct RegisterView: View {

    @ObservedObject var viewModel: AuthViewModel

    var onShowLogin: () -> Void

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: 22) {

            Spacer()

            Image(systemName: "car.fill")
                .font(.system(size: 50))
                .foregroundStyle(.blue)

            VStack(spacing: 8) {
                Text("Создать аккаунт")
                    .font(.largeTitle.bold())

                Text("Присоединяйтесь к AutoMarket")
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 14) {

                TextField("Ваше имя", text: $name)
                    .textContentType(.name)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                SecureField("Пароль (минимум 6 символов)", text: $password)
                    .textContentType(.newPassword)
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
                    await viewModel.signUp(
                        email: email,
                        password: password,
                        name: name
                    )
                }
            } label: {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Зарегистрироваться")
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
                Text("Уже есть аккаунт?")

                Button("Войти") {
                    viewModel.errorMessage = nil
                    onShowLogin()
                }
                .fontWeight(.semibold)
            }
            .font(.footnote)

            Spacer()
        }
        .padding(24)
    }
}
