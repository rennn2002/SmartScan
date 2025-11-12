//
//  SettingsView.swift
//  SmartScan
//
//  Created by AI Assistant on 2025/07/27.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var aiSystemPrompt: String = ""
    @State private var aiUserPrompt: String = ""
    @State private var showingSaveAlert = false
    
    private let defaultSystemPrompt = "あなたはOCRで読み取ったテキストの誤字脱字や改行を修正する専門家です。"
    private let defaultUserPrompt = "以下のOCRしたテキストの誤字と改行を直してください。\n\n{text}"
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("AIシステムプロンプト設定")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("AIの役割や基本的な動作を設定します")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $aiSystemPrompt)
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("AIユーザープロンプト設定")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("OCRテキストに対する具体的な指示を設定します")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("注: {text} の部分がOCRテキストに置換されます")
                            .font(.caption2)
                            .foregroundColor(.orange)
                        
                        TextEditor(text: $aiUserPrompt)
                            .frame(minHeight: 100)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.vertical, 4)
                }
                
                Section {
                    Button(action: {
                        resetToDefault()
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("デフォルトに戻す")
                        }
                    }
                    .foregroundColor(.blue)
                }
                
                Section(header: Text("プロンプトの例")) {
                    VStack(alignment: .leading, spacing: 12) {
                        Group {
                            Text("【システムプロンプトの例】")
                                .font(.caption)
                                .fontWeight(.semibold)
                            
                            Text("基本的な補正:")
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("あなたはOCRで読み取ったテキストの誤字脱字や改行を修正する専門家です。")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.bottom, 4)
                            
                            Text("詳細な補正:")
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("あなたはOCRテキストの専門家です。誤字脱字の修正、適切な改行の挿入、句読点の最適化、自然な日本語への調整を行ってください。")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Divider()
                        
                        Group {
                            Text("【ユーザープロンプトの例】")
                                .font(.caption)
                                .fontWeight(.semibold)
                            
                            Text("基本的な指示:")
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("以下のOCRしたテキストの誤字と改行を直してください。\n\n{text}")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.bottom, 4)
                            
                            Text("詳細な指示:")
                                .font(.caption2)
                                .fontWeight(.medium)
                            Text("以下のOCRテキストを処理してください：\n1. 誤字脱字を修正\n2. 適切な段落分けを実施\n3. 句読点を最適化\n4. 読みやすい形式に整形\n\nOCRテキスト:\n{text}")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("キャンセル") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveSettings()
                }
                .fontWeight(.semibold)
            )
            .alert("設定を保存しました", isPresented: $showingSaveAlert) {
                Button("OK") {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
        .onAppear {
            loadSettings()
        }
    }
    
    private func loadSettings() {
        aiSystemPrompt = UserDefaults.standard.string(forKey: "aiSystemPrompt") ?? defaultSystemPrompt
        aiUserPrompt = UserDefaults.standard.string(forKey: "aiUserPrompt") ?? defaultUserPrompt
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(aiSystemPrompt, forKey: "aiSystemPrompt")
        UserDefaults.standard.set(aiUserPrompt, forKey: "aiUserPrompt")
        showingSaveAlert = true
    }
    
    private func resetToDefault() {
        aiSystemPrompt = defaultSystemPrompt
        aiUserPrompt = defaultUserPrompt
    }
}

#Preview {
    SettingsView()
}
