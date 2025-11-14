//
//  ScanRecite.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 09/09/2025.
//

import SwiftUI
import SwiftData
import VisionKit
import Vision

struct ReceiptsView: View {
    
    @State private var newReceipts: [Receipt] = []
    @State private var scan: VNDocumentCameraScan?
    @State private var showScanner: Bool = false
    @State private var showConfirm: Bool = false
    @State private var isLoading: Bool = false
    @Query(sort: [.init(\Receipt.date, order: .reverse)]) private var receipts: [Receipt]
    // , animation: .snappy(duration: 0.25, extraBounce: 0)
    
    // Environment vairbles
    @Environment(\.modelContext) private var context
    
    var body: some View {
        
        NavigationStack {
            ScrollView(.vertical) {
                LazyVGrid(columns: Array(repeating: GridItem(spacing: 10), count: 3), spacing: 15) {
                    ForEach(receipts) { receipt in
                        
                        HStack {
                            ReceiptThumbnailView(receipt: receipt)
                        }
                    }
                } // LazyVGrid
                .padding(15)
            } // Scroll View
            .navigationTitle("Mine Kvitteringer")
            .safeAreaInset(edge: .bottom) {
                ScanReceiptButton()
            }
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.3)
                        ProgressView("Processing receipts...")
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(10)
                    }
                }
            }
        } // Nav Stack
        .fullScreenCover(isPresented: $showScanner) {
            ScannerView { error in
                // Handle error
            } didCancel: {
                showScanner = false
                
            } didFinish: { _scan in
                scan = _scan
                showScanner = false
                newReceipts = createReceipts()
                showConfirm = true
            }
            .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $showConfirm) {
            ConfirmReceiptView(receipts: newReceipts)
                .ignoresSafeArea()
        }
    } // body
    
    @ViewBuilder
    private func ScanReceiptButton() -> some View {
        Button {
            showScanner.toggle()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "document.viewfinder")
                    .font(.title3)
                Text("Ny Kvittering")
            }
            .foregroundColor(.white)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(.green.gradient, in: .capsule)
        }
        .hSpacing(.center)
        .padding(.vertical, 10)
    }
    
    
    
    // Helper functions
    private func createReceipts() -> [Receipt] {
        guard let scan else { return [] }
        isLoading = true
        
        Task(priority: .userInitiated) {
            
            var parsedReceipts: [Receipt] = []
            
            for i in 0..<scan.pageCount { // Loop to create a Receipt object for each "page" captured
                let receiptImage = scan.imageOfPage(at: i) // Gets UIImage from scan
                
                let lines = extractText(from: receiptImage)
                
                let parser = ReceiptParser()
                let receipt = parser.parseReceipt(lines: lines)
                receipt.receiptImage = receiptImage.jpegData(compressionQuality: 0.6)
                
                parsedReceipts.append(receipt)
                
            }

            for receipt in parsedReceipts {
                context.insert(receipt)
            }
            
            isLoading = false
            return parsedReceipts
        }
        
        return []
    }
    
    
    private func extractText(from image: UIImage) -> [String] {
        
        var recognizedTextLines: [String] = []
        guard let CGImage = image.cgImage else { return [] } // Converts UIImage to CGImage so it can be read by OCR Engine
        
        // Define the request to read the image and what to do with the request once its finished
        let request = VNRecognizeTextRequest()
        
        // Request configurations
        request.recognitionLevel = .accurate
    
        // Trigger request
        let handler = VNImageRequestHandler(cgImage: CGImage, options: [:])
        try? handler.perform([request])
        
        // Get the observation after the request has finished
        guard let observations = request.results else {
            print("Failed to get results from OCR Engine (VNRecognizeTextRequest).")
            return []
        }
        
        // For simpler data extraction from the observed text we want to sort
        // the text blocks detected by Y position, then X position. This helps put text detected on the same line, together.
        // We do this with a 2D-matrix array, where each index in the top level array represents
        // a line of text.
        
        var sortedObservations: [[VNRecognizedTextObservation]] = []
        
        // The tolerated offset margin when comparing the Y position of 2 text observations.
        let yTolerance = 0.006 // 0.6% of image height
        
        for observation in observations {
            let currentY = observation.boundingBox.origin.y
            var addedToExistingLine = false
            
            // Check if current observation belongs to an existing line in the array
            for i in 0..<sortedObservations.count {
                
                if let firstInLine = sortedObservations[i].first {
                    let lineY = firstInLine.boundingBox.origin.y
                    
                    // If Y values are close enough, they're on the same line
                    if abs(currentY - lineY) <= yTolerance {
                        sortedObservations[i].append(observation)
                        addedToExistingLine = true
                        break
                    }
                }
            }
            
            // If not added to existing line, create new line
            if !addedToExistingLine {
                sortedObservations.append([observation])
            }
        }
        
        // Sort lines from top to bottom by Y coordinate of the first word in a line
        // (Vision/OCR: higher Y = higher on receipt)
        sortedObservations.sort { line1, line2 in
            let y1 = line1.first?.boundingBox.origin.y ?? 0
            let y2 = line2.first?.boundingBox.origin.y ?? 0
            return y1 > y2  // Descending order for Vision coordinates
        }
        
        // Sort each word in a line by X coordinate / left to right
        for i in 0..<sortedObservations.count {
            sortedObservations[i].sort { $0.boundingBox.origin.x < $1.boundingBox.origin.x }
        }
        
        for observedLine in sortedObservations {
            let converted = observedLine.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            let line = converted.joined(separator: " ")
            
            recognizedTextLines.append(line)
        }
        
        return recognizedTextLines
    }
    
} // ReceiptView



#Preview {
    ReceiptsView()
}
