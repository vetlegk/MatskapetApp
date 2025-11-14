//
//  ReceiptItem.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 23/09/2025.
//

import SwiftUI

struct ReceiptThumbnailView: View {
    
    var receipt: Receipt
    
    var body: some View {
        HStack {
            Image("/assets/\(receipt.merchantID)_logo.png")
            
            Spacer()
            
            VStack {
                Text(receipt.date)
            }
        }
        .padding()
        .cornerRadius(8)
    }
}
