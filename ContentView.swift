//
//  ContentView.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 29/08/2025.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("showIntroView") private var showIntroView: Bool = true
    
    var body: some View {
        
        ReceiptsView()
            .sheet(isPresented: $showIntroView) {
                IntroView()
                    .interactiveDismissDisabled()
            }
    }
}

#Preview {
    ContentView()
}
