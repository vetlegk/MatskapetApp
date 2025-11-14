//
//  ReceiptPattern.swift
//  Matskapet
//
//  Created by Vetle Kalsaas on 10/09/2025.
//

import SwiftUI

class ReceiptParser {
    
    func parseReceipt(lines: [String]) -> Receipt {
        let merchantID = extractMerchantID(from: lines)
        let items = extractItems(from: lines, merchantID: merchantID)
        let total = extractTotal(from: lines)
        let date = extractDate(from: lines)
        
        return Receipt(
            merchantID: merchantID,
            items: items,
            total: total,
            date: date
        )
    }
    
    
    
    // EXTRACTION FUNCTIONS
    private func extractMerchantID(from lines: [String]) -> String {
        let headerLines = lines.prefix(8)
        
        let merchantIdPatterns = [
            "EXTRA", "KIWI", "REMA 1000"
        ]

        for line in headerLines {
            for pattern in merchantIdPatterns {
                if line.contains(pattern) {
                    return line
                }
            }
        }
        
        return "**Merchant not recognized"
    }
    
    private func extractItems(from lines: [String], merchantID: String) -> [ReceiptItem] {
        
        // Describes at what line on a receipt the product-list usually starts, based on merchant
        let productStartPattern = [
            "EXTRA": 8,
            "KIWI": 9,
            "REMA 1000": 12
        ]
        
        var items: [ReceiptItem] = []
        
        var i = productStartPattern[merchantID] ?? 0
        let endIndex = findItemsEndIndex(lines: lines, startIndex: i)
        
        while i <= endIndex {
            
            // tuple (Bool, ReceiptItem?) where the bool represents if the line read is a detail line or not
            let data = parseItemAt(i: i, lines: lines)
            let item = data.1
            
            if item != nil {
                items.append(item!)
                
                if data.0 { i += 2 } else { i += 1 } // If next line is a detail line, skip next line
            }
        }
        
        return items
    }
    
    private func extractTotal(from lines: [String]) -> Double {
       for line in lines {
           // Check if line contains "Sum" or "Totalt", aswell as a price
           if (line.contains("Sum") || line.contains("Totalt")) && line.contains("^\\d+[.,]\\d{2}$") {
               
               return extractPriceValue(line)
           }
       }
       
       return 0.0
   }

    
    
    // HELPER FUNCTIONS
    let footerKeywords = ["Sum", "Totalt", "MVA", "Bank", "Herav", "Terminal", "Subtotal", "TOTALT", "Salgskvittering"]
    
    let pricePatterns = [
        "^\\d+[.,]\\d{2}$",         // 123.45 or 123,45
        "^\\d+[.,]\\d{2}\\s*kr?$",  // 123.45 kr
        "^NOK\\s*\\d+[.,]\\d{2}$"   // NOK 123.45
    ]
    
    private func parseItemAt(i: Int, lines: [String]) -> (Bool, ReceiptItem?) {
        let currentLine = lines[i].trimmingCharacters(in: .whitespacesAndNewlines)
        
        var isProductDetails: Bool = false
        
        let price: Double
        var quantity: Int = 1
        var unitType: String = "*Unknow unit type"
        var unitPrice: Double
        var discount: Double = 0
        
        // Check for details on next line
        let nextLine = lines[i + 1]
        
        // Get line details from nextLine, related to currentLine
        if parseDetailsLine(nextLine.lowercased()) {
            isProductDetails = true
            
            if let lineDetailsRange = nextLine.range(of: "\\d+[ ]stk|\\d+[ ]kg", options: .regularExpression) {
                let temp = String(nextLine[lineDetailsRange])
                
                unitType = temp
                    .replacingOccurrences(of: "\\d+", with: "")
                    .replacingOccurrences(of: "\\d+[.,]d+", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    
                quantity = Int(temp
                    .replacingOccurrences(of: "stk", with: "")
                    .replacingOccurrences(of: "kg", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)) ?? 1
            }
        }
        
        price = extractPriceValue(currentLine)
        
        //TODO: Add check for unit price in the case of discount
        unitPrice = price / Double(quantity)
        
        let item = ReceiptItem(
            name: cleanProductName(currentLine),
            price: price,
            quantity: quantity,
            unitType: unitType,
            unitPrice: unitPrice,
            discount: discount
        )
        
        return (isProductDetails, item)
    }
        
    private func findItemsEndIndex(lines: [String], startIndex: Int) -> Int {
        let productEndPattern = ["Sum", "SUM", "Totalt", "TOTALT"]
        
        for i in startIndex..<lines.count {
            for keyword in productEndPattern {
                if i > startIndex &&
                    
                    lines[i].contains(keyword) {
                    return i - 1
                }
            }
        }
        
        return lines.count - 1
    }
    
    private func isPrice(_ text: String) -> Bool {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        for pattern in pricePatterns {
            if cleaned.range(of: pattern, options: .regularExpression) != nil {
                return true
            }
        }
        
        return false
    }
    
    private func extractPriceValue(_ text: String) -> Double {
        var price: String = ""
        
        if let priceRange = text.range(of: "\\d+[., ]\\d{2}", options: .regularExpression) {
            price = String(text[priceRange]).replacingOccurrences(of: "[, ]", with: ".")
        }
        
        return Double(price) ?? 0.0
    }
    
    private func parseDetailsLine(_ text: String) -> Bool {
        let patterns = ["kg", "stk", "kr/kg", "kr/stk", "antall"]
        return patterns.contains { text.contains($0) }
    }
    
    private func isDiscount(_ text: String) -> Bool {
        let patterns = ["Rabatt", "rabatt", "%", "(-", "Mixrabatt"]
        return patterns.contains { text.contains($0) }
    }
    
    private func cleanProductName(_ name: String) -> String {
        
        let cleanName = name
            .replacingOccurrences(of: "\\d+[.,]\\d{2}[A-Z]|\\d+[.,]\\d{2}", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            
        
        return cleanName.isEmpty ? "**" : cleanName
    }
    
    private func extractDate(from lines: [String]) -> String? {
        let datePattern = "\\d{2}\\.\\d{2}\\.\\d{4}"
        
        for line in lines {
            if let range = line.range(of: datePattern, options: .regularExpression) {
                return String(line[range])
            }
        }
        return nil
    }
}


