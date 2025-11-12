//
//  OpenAIService.swift
//  SmartScan
//
//  Created by AI Assistant on 2025/07/27.
//

import Foundation

class OpenAIService {
    private let apiKey: String
    init() {
            // Info.plistから環境変数を読み込む
            guard let key = Bundle.main.object(forInfoDictionaryKey: "OPENAI_API_KEY") as? String,
                  !key.isEmpty,
                  !key.starts(with: "$(") else { // 環境変数が展開されているか確認
                fatalError("⚠️ API Key not found. Please check Config.xcconfig and Info.plist")
            }
            self.apiKey = key
        }
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    struct ChatCompletionRequest: Codable {
        let model: String
        let messages: [Message]
        let temperature: Double
        
        struct Message: Codable {
            let role: String
            let content: String
        }
    }
    
    struct ChatCompletionResponse: Codable {
        let choices: [Choice]
        
        struct Choice: Codable {
            let message: Message
            
            struct Message: Codable {
                let content: String
            }
        }
    }
    
    func correctOCRText(_ text: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // UserDefaultsからカスタムプロンプトを取得
        let systemPrompt = UserDefaults.standard.string(forKey: "aiSystemPrompt") ?? "あなたはOCRで読み取ったテキストの誤字脱字や改行を修正する専門家です。"
        let userPromptTemplate = UserDefaults.standard.string(forKey: "aiUserPrompt") ?? "以下のOCRしたテキストの誤字と改行を直してください。\n\n{text}"
        
        // ユーザープロンプトのテンプレート内の{text}をOCRテキストで置換
        let userPrompt = userPromptTemplate.replacingOccurrences(of: "{text}", with: text)
        
        let requestBody = ChatCompletionRequest(
            model: "gpt-4o",
            messages: [
                ChatCompletionRequest.Message(
                    role: "system",
                    content: systemPrompt
                ),
                ChatCompletionRequest.Message(
                    role: "user",
                    content: userPrompt
                )
            ],
            temperature: 0.3
        )
        
        let jsonData = try JSONEncoder().encode(requestBody)
        request.httpBody = jsonData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.requestFailed
        }
        
        let completionResponse = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
        
        guard let correctedText = completionResponse.choices.first?.message.content else {
            throw APIError.noResponse
        }
        
        return correctedText
    }
    
    enum APIError: Error, LocalizedError {
        case invalidURL
        case requestFailed
        case noResponse
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid URL"
            case .requestFailed:
                return "API Request Failed"
            case .noResponse:
                return "Response Error"
            }
        }
    }
}
