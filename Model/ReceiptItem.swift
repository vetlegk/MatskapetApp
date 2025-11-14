//
//  ReceiptItem.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 11/09/2025.
//

import SwiftData

@Model
class ReceiptItem {
    var name: String
    var price: Double
    var quantity: Int
    var unitType: String
    var unitPrice: Double
    var discount: Double

    init(
        name: String,
        price: Double,
        quantity: Int,
        unitType: String,
        unitPrice: Double,
        discount: Double
    ) {
        self.name = name
        self.price = price
        self.quantity = quantity
        self.unitType = unitType
        self.unitPrice = unitPrice
        self.discount = discount
    }
}
