import SwiftUI

@main
struct ChatApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

struct ContentView: View {
    @State private var messages: [Message] = [Message(text: "Привет! Что решаем?", isUser: false)]
    @State private var inputText: String = ""
    @State private var isLoading: Bool = false
    
    let apiKey = "sk-e-ZiskBkxfY3uVPjtimrEqflm8kbSDXo5nYS8VmZ1dE"
    let apiUrl = "https://api.zveno.ai/v1/chat/completions"
    let modelName = "nvidia/nemotron-3.5-lightning:free"
    
    var body: some View {
        VStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(messages) { msg in
                            HStack {
                                if msg.isUser { Spacer() }
                                Text(msg.text)
                                    .padding(12)
                                    .background(msg.isUser ? Color.blue : Color.gray.opacity(0.2))
                                    .foregroundColor(msg.isUser ? .white : .primary)
                                    .cornerRadius(16)
                                if !msg.isUser { Spacer() }
                            }.id(msg.id)
                        }
                    }.padding()
                }
                .onChange(of: messages.count) { _ in
                    proxy.scrollTo(messages.last?.id, anchor: .bottom)
                }
            }
            
            HStack {
                TextField("Вопрос...", text: $inputText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button("Отпр.") {
                    sendMessage()
                }.disabled(inputText.isEmpty || isLoading)
            }.padding()
        }
    }
    
    func sendMessage() {
        let text = inputText
        messages.append(Message(text: text, isUser: true))
        inputText = ""
        isLoading = true
        
        guard let url = URL(string: apiUrl) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "model": modelName,
            "messages": [["role": "user", "content": text]]
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, _ in
            DispatchQueue.main.async {
                isLoading = false
                if let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let choices = json["choices"] as? [[String: Any]], let message = choices[0]["message"] as? [String: Any], let content = message["content"] as? String {
                    messages.append(Message(text: content, isUser: false))
                } else {
                    messages.append(Message(text: "Ошибка API", isUser: false))
                }
            }
        }.resume()
    }
}
