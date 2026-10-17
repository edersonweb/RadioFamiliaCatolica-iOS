import SwiftUI

struct ContactView: View {
    @Environment(\.openURL) private var openURL

    @State private var contactType = ""
    @State private var name = ""
    @State private var city = ""
    @State private var contactMethod: ContactMethod = .whatsapp
    @State private var contact = ""
    @State private var message = ""

    @State private var alertMessage = ""
    @State private var showAlert = false

    private let contactTypes = ["Pedido de Oração", "Informações", "Publicidade"]

    private enum ContactMethod: String, CaseIterable {
        case whatsapp = "WhatsApp"
        case email = "E-mail"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Menu {
                    ForEach(contactTypes, id: \.self) { type in
                        Button(type) {
                            contactType = type
                        }
                    }
                } label: {
                    HStack {
                        Text(contactType.isEmpty ? "Tipo de Contato" : contactType)
                            .foregroundColor(contactType.isEmpty ? Color.gray.opacity(0.8) : Theme.textPrimary)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .foregroundColor(Color.gray)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 13)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.gray.opacity(0.45), lineWidth: 1)
                    )
                }

                TextField("Nome", text: $name)
                    .textContentType(.name)
                    .outlinedField()

                TextField("Cidade", text: $city)
                    .textContentType(.addressCity)
                    .outlinedField()

                Picker("Forma de contato", selection: $contactMethod) {
                    ForEach(ContactMethod.allCases, id: \.self) { method in
                        Text(method.rawValue).tag(method)
                    }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 4) {
                    TextField(
                        contactMethod == .whatsapp ? "WhatsApp" : "E-mail",
                        text: $contact
                    )
                    .keyboardType(contactMethod == .whatsapp ? .phonePad : .emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .outlinedField()

                    Text(contactMethod == .whatsapp ? "Ex: 19 98810-2977" : "Ex: seu.email@gmail.com")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.textSecondary)
                        .padding(.leading, 12)
                }

                ZStack(alignment: .topLeading) {
                    if message.isEmpty {
                        Text("Mensagem")
                            .foregroundColor(Color.gray.opacity(0.7))
                            .padding(.top, 14)
                            .padding(.leading, 16)
                    }

                    TextEditor(text: $message)
                        .frame(minHeight: 120)
                        .padding(8)
                        .scrollContentBackground(.hidden)
                }
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color.gray.opacity(0.45), lineWidth: 1)
                )

                HStack(spacing: 16) {
                    Button {
                        clearFields()
                    } label: {
                        Text("Limpar")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(OutlinedButtonStyle())

                    Button {
                        sendMessage()
                    } label: {
                        Text("Enviar")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(FilledButtonStyle())
                }
                .padding(.top, 8)
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Fale Conosco")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert("Atenção", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    private func sendMessage() {
        guard let error = validationError() else {
            openWhatsApp()
            return
        }

        alertMessage = error
        showAlert = true
    }

    private func validationError() -> String? {
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Por favor, informe seu nome"
        }
        if city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Por favor, informe sua cidade"
        }
        if contactType.isEmpty {
            return "Por favor, selecione o tipo de contato"
        }
        if contact.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Por favor, informe seu contato"
        }
        if message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Por favor, escreva sua mensagem"
        }
        return nil
    }

    private func openWhatsApp() {
        var components = URLComponents(string: "https://wa.me/\(AppConfig.whatsappNumber)")!
        components.queryItems = [
            URLQueryItem(name: "text", value: formattedMessage)
        ]

        guard let url = components.url else {
            alertMessage = "Não foi possível abrir o WhatsApp"
            showAlert = true
            return
        }

        openURL(url)
    }

    private var formattedMessage: String {
        """
        *Novo Contato - Rádio Família Católica*

        *Tipo:* \(contactType)
        *Nome:* \(name)
        *Cidade:* \(city)
        *\(contactMethod.rawValue):* \(contact)

        *Mensagem:*
        \(message)
        """
    }

    private func clearFields() {
        contactType = ""
        name = ""
        city = ""
        contact = ""
        message = ""
        contactMethod = .whatsapp
    }
}

private struct OutlinedFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.gray.opacity(0.45), lineWidth: 1)
            )
    }
}

private extension View {
    func outlinedField() -> some View {
        modifier(OutlinedFieldModifier())
    }
}
