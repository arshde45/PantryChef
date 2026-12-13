//
//  ShoppingItem.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Data class for one item on the shopping list, matching one row of the shopping table.
//

import UIKit

class ShoppingItem: NSObject {

    /// Database row ID (primary key), used to update or delete the right row.
    var id : Int?

    /// Item name, e.g. "Butter".
    var name : String?

    /// Free-text amount, e.g. "250 g" or "2 pcs".
    var quantity : String?

    /// True once the user has checked the item off. Stored as 0 or 1 in SQLite.
    var checked : Bool = false

    /// Fills every field at once, in the initWithData style used in class.
    func initWithData(theRow i: Int, theName n: String, theQuantity q: String, theChecked c: Bool)
    {
        id = i
        name = n
        quantity = q
        checked = c
    }
}
