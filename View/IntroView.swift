//
//  IntroView.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 09/09/2025.
//

import SwiftUI

struct IntroView: View {
    @AppStorage("showIntroView") private var showIntroView: Bool = true
    
    var body: some View {
        
        VStack(spacing: 15) {
            Text("Hva er nytt i Matskapet ?")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .padding(.top, 65)
                .padding(.bottom, 35)
            
            VStack(alignment: .leading, spacing: 25) {
                PointView(
                    title: "Scan Kvitteringer",
                    image: "document.viewfinder",
                    description: "Du kan nå enkelt scanne kvitteringen fra butikk for å automatisk legge til alle varene i Matksapet."
                )
            }
            .padding(.horizontal, 25)
            
            Spacer()
            
            Button { showIntroView = false } label: {
                Text("Fortsett")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .hSpacing(.center)
                    .padding(.vertical, 12)
                    .background(.green.gradient, in: .capsule)
            }
        }
        .padding(15)
    }
}

@ViewBuilder
private func PointView(title: String, image: String, description: String) -> some View {
    HStack (spacing: 15) {
        Image(systemName: image)
            .font(.largeTitle)
            .foregroundColor(.green)
        
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
            
            Text(description)
                .font(.callout)
                .foregroundStyle(.gray)
        }
    }
}

#Preview {
    IntroView()
}
