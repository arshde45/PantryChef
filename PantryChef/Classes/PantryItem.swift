//
//  PantryItem.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: Data class for one item in the user's pantry.
//  Each object matches one row of the pantry table in SQLite.
//

import UIKit

class PantryItem: NSObject { 

    /// Database row ID (primary key), used to delete the right row.
    var id : Int?

    /// Item name, e.g. "Tomatoes".
    var name : String?

    /// How much of the item the user has.
    var quantity : Int?

    /// Unit for the quantity: pcs, g, kg or L.
    var unit : String?

    /// Expiry date stored as "yyyy-MM-dd" text, the same format as the database.
    var expiry : String?

    /// Fills every field at once, in the same initWithData style used in class.
    func initWithData(theRow i:Int, theName n:String, theQuantity q:Int, theUnit u:String, theExpiry e:String)
    {
        id = i
        name = n
        quantity = q
        unit = u
        expiry = e
    }

    /// Converts the stored expiry text into a Date so it can be compared with today.
    func expiryAsDate() -> Date?
    {
        let formatter = DateFormatter()
        // A fixed locale stops the phone's region settings from breaking the parse.
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: expiry ?? "")
    }

    /// Text shown under the item name, e.g. "Expires Dec 12, 2026".
    func expiryDisplayText() -> String
    {
        guard let date = expiryAsDate() else {
            return "No expiry date"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return "Expires " + formatter.string(from: date)
    }

    /// Text shown on the right of the row, e.g. "4 pcs".
    func quantityDisplayText() -> String
    {
        return "\(quantity ?? 0) \(unit ?? "")"
    }

    /// True when the item expires within the next 3 days.
    func isExpiringSoon() -> Bool
    {
        guard let date = expiryAsDate() else {
            return false
        }
        // 3 days gives the user time to actually cook it before it goes bad.
        let threeDaysFromNow = Date().addingTimeInterval(3 * 24 * 60 * 60)
        return date <= threeDaysFromNow
    }
}
