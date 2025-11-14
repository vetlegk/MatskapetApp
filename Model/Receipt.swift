//
//  Recite.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 09/09/2025.
//

import SwiftUI
import SwiftData

@Model
class Receipt {
    var receiptID: UUID = UUID()
    var merchantID: String // name of the store brand
    var items: [ReceiptItem]
    var total: Double
    var date: String // date receipt was scanned
    
    @Attribute(.externalStorage)
    var receiptImage: Data?
    
    init(
        merchantID: String?,
        items: [ReceiptItem]?,
        total: Double?,
        date: String?
    ) {
        self.merchantID = merchantID ?? "Unknown"
        self.items = items ?? []
        self.total = total ?? 0.0
        self.date = date ?? ""
    }
}
