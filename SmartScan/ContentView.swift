//
//  ContentView.swift
//  SmartScan
//
//  Created by Nomura Rentaro on 2025/07/26.
//

import SwiftUI

struct ContentView: View {
    @State private var recognisedText = ""
    @State private var correctedText = ""
    @State private var showingScanningView = false
    @State private var isProcessing = false
    @State private var showingCorrectedText = false
    @State private var errorMessage = ""
    @State private var showingError = false
    @State private var showingSettings = false
    
    private let openAIService = OpenAIService()
    let buttonHeight: CGFloat = 50
    
    var body: some View {
        NavigationView {
            VStack {
                ScrollView {
                    Spacer()
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(.white)
                        
                        if showingCorrectedText && !correctedText.isEmpty {
                            TextField("AI補正テキスト", text: $correctedText, axis: .vertical)
                                .padding()
                        } else {
                            TextField("スキャンボタンを教えて下さい", text: $recognisedText, axis: .vertical)
                                .padding()
                        }
                    }
                    .padding()
                    
                    // AI補正の切り替えボタン
                    if !recognisedText.isEmpty && !correctedText.isEmpty {
                        HStack {
                            Button(action: {
                                showingCorrectedText.toggle()
                            }) {
                                Text(showingCorrectedText ? "オリジナルテキスト" : "AI補正テキスト")
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.2))
                                    .cornerRadius(15)
                            }
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    
                    HStack(spacing: 20) {
                        Button(action: {
                            self.showingScanningView = true
                        }) {
                            HStack {
                                Image(systemName: "camera.viewfinder")
                                Text("スキャン")
                            }
                            .imageScale(.large)
                            .padding()
                        }
                        
                        Button(action: {
                            Task {
                                await correctTextWithAI()
                            }
                        }) {
                            HStack {
                                if isProcessing {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "wand.and.rays")
                                }
                                Text("AI補正")
                            }
                            .padding()
                        }
                        .disabled(recognisedText.isEmpty || isProcessing)
                        
                        Button(action: {
                            self.copyToClipboard()
                        }) {
                            HStack {
                                Image(systemName: "clipboard")
                                Text("コピー")
                            }
                            .padding()
                        }
                        .disabled(recognisedText.isEmpty && correctedText.isEmpty)
                    }
                    .padding()
                }
                .background(.gray.opacity(0.1))
                .navigationBarTitle("SmartScan")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            showingSettings = true
                        }) {
                            Image(systemName: "gearshape")
                        }
                    }
                }
                .sheet(isPresented: $showingScanningView) {
                    ScanDocumnetView(recognisedText: self.$recognisedText, onScanCompleted: {
                        // 新しいスキャンが完了したときの処理
                        resetAIState()
                    })
                }
                .sheet(isPresented: $showingSettings) {
                    SettingsView()
                }
                .alert("エラー", isPresented: $showingError) {
                    Button("OK") { }
                } message: {
                    Text(errorMessage)
                }
            }
        }
    }
    
    private func resetAIState() {
        // AI補正関連の状態をリセット
        correctedText = ""
        showingCorrectedText = false
        isProcessing = false
    }
    
    private func correctTextWithAI() async {
        guard !recognisedText.isEmpty else { return }
        
        isProcessing = true
        
        do {
            let corrected = try await openAIService.correctOCRText(recognisedText)
            DispatchQueue.main.async {
                self.correctedText = corrected
                self.showingCorrectedText = true
                self.isProcessing = false
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.showingError = true
                self.isProcessing = false
            }
        }
    }
    
    private func copyToClipboard() {
        let textToCopy = showingCorrectedText && !correctedText.isEmpty ? correctedText : recognisedText
        UIPasteboard.general.string = textToCopy
    }
}

#Preview {
    ContentView()
}
