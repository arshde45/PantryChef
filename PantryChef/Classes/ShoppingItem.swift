//
//  ShoppingItem.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Data class for one item on the shopping list, matching one row of the shopping table.
//

import UIKit

class ShoppingItem: NSObject {

    var id : Int?
    var name : String?
    var quantity : String?
    var checked : Bool = false

    func initWithData(theRow i: Int, theName n: String, theQuantity q: String, theChecked c: Bool)
    {
        id = i
        name = n
        quantity = q
        checked = c
    }
}
