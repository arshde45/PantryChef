//
//  ProductLookup.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: Looks up a product's name from its barcode number using
//  the free Open Food Facts database, so a scanned item doesn't need typing.
//

import UIKit

@MainActor
class ProductLookup: NSObject {

    /// Base address of the Open Food Facts product API.
    let baseURL : String = "https://world.openfoodfacts.org/api/v2/product/"

    /// Returns the product name for a barcode, or nil if it isn't found
    /// or the network fails.
    func findProductName(barcode : String) async -> String?
    {
        // Only ask for the one field we need, so the reply stays small.
        guard let url = URL(string: baseURL + barcode + ".json?fields=product_name") else {
            return nil
        }

        do {
            // await waits for the reply without freezing the screen.
            let (data, _) = try await URLSession.shared.data(from: url)

            // Same JSONSerialization approach as the week 11 weather sample.
            if let json = try JSONSerialization.jsonObject(with: data) as? NSDictionary,
               let product = json["product"] as? NSDictionary,
               let name = product["product_name"] as? String,
               !name.isEmpty {
                return name
            }
        } catch {
            print("Product lookup failed: \(error)")
        }
        return nil 
    }
}
