//
//  ScanDocumnetView.swift
//  SmartScan
//
//  Created by Nomura Rentaro on 2025/07/26.
//

import SwiftUI
import Foundation
import VisionKit
import Vision

struct ScanDocumnetView: UIViewControllerRepresentable {
    
    @Environment(\.presentationMode) var presentationMode
    @Binding var recognisedText: String
    let onScanCompleted: () -> Void // 新しいスキャン完了時のコールバック
    
    func makeCoordinator() -> Coordinator {
        Coordinator(recognisedText: $recognisedText, parent: self)
    }
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let documentViewController = VNDocumentCameraViewController()
        documentViewController.delegate = context.coordinator
        return documentViewController
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        
        var recognisedText: Binding<String>
        var parent: ScanDocumnetView
        
        init(recognisedText: Binding<String>, parent: ScanDocumnetView) {
            self.recognisedText = recognisedText
            self.parent = parent
        }
            
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            let extractedImages = extractImages(from: scan)
            let processedText = recogniseText(from: extractedImages)
            
            DispatchQueue.main.async {
                self.recognisedText.wrappedValue = processedText
                self.parent.onScanCompleted() // スキャン完了のコールバックを実行
                self.parent.presentationMode.wrappedValue.dismiss()
            }
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        fileprivate func extractImages(from scan: VNDocumentCameraScan) -> [CGImage] {
            var extractedImages = [CGImage]()
            for index in 0..<scan.pageCount {
                let extractedImage = scan.imageOfPage(at: index)
            
                guard let cgImage = extractedImage.cgImage else {
                    continue
                }
                extractedImages.append(cgImage)
            }
            return extractedImages
        }
        
        fileprivate func recogniseText(from images: [CGImage]) -> String {
            var entireRecognisedText = ""
            let semaphore = DispatchSemaphore(value: 0)
            
            let recognisedTextRequest = VNRecognizeTextRequest { request, error in
                defer { semaphore.signal() }
                
                guard error == nil else { return }
                guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
                
                let maximumRecognitionCandidates = 1
                
                for observation in observations {
                    guard let candidate = observation.topCandidates(maximumRecognitionCandidates).first else { continue }
                    entireRecognisedText += "\(candidate.string)\n"
                }
            }
            
            recognisedTextRequest.recognitionLanguages = ["ja-JP"]
            recognisedTextRequest.recognitionLevel = .accurate
            
            for image in images {
                let requestHandler = VNImageRequestHandler(cgImage: image, options: [:])
                try? requestHandler.perform([recognisedTextRequest])
                semaphore.wait()
            }
            
            return entireRecognisedText
        }
    }
}
