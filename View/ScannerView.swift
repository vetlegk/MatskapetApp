//
//  ScannerView.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 09/09/2025.
//

// This file works as a wrapper for our VisionKit document scanner so that we can use the scanner with SwiftUI.
// The 3 variables declared are functions that will be triggered based on the events of our scanner, the coordinator listens to the scanner
// and triggers the appropriate function call based on what we do with our scanner.


import SwiftUI
import VisionKit

struct ScannerView: UIViewControllerRepresentable {
    
    // Scanner events
    var didFinishWithError: (Error) -> ()
    var didCancel: () -> ()
    var didFinish: (VNDocumentCameraScan) -> ()
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    // Creates our scanner UI and tells it to return scanner events to our coordinator to be handled
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        
        return controller
    }
    
    // Called when we need to update the UI of our scanner (rarely)
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController , context: Context) {
        
    }
    
    // Our coordinator which triggers events
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        var parent: ScannerView
        
        init(parent: ScannerView) {
            self.parent = parent
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            parent.didFinish(scan)
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.didCancel()
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: any Error) {
            parent.didFinishWithError(error)
        }
    }
}
