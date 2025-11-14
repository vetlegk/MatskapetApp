//
//  MatskapetApp.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 29/08/2025.
//

import SwiftUI
import SwiftData

@main
struct MatskapetApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Receipt.self, ReceiptItem.self])
    }
}
