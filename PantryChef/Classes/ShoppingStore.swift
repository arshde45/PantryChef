//
//  ShoppingStore.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Reads, adds, checks off and deletes shopping list items in the SQLite shopping table.
//

import UIKit
import SQLite3

// Every call comes from a screen and UIApplication must be used on the main thread.
@MainActor
class ShoppingStore: NSObject {

    /// Shared app delegate. Gives the database path and holds the shared shopping list.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Reads every shopping row into mainDelegate.shoppingItems, unchecked items first.
    func readShoppingFromDatabase()
    {
        // Clear first, or every reload would add duplicate rows.
        mainDelegate.shoppingItems.removeAllObjects()

        var db : OpaquePointer? = nil

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            // Sorting by Checked puts the things still to buy at the top.
            let queryStatementString : String = "select * from shopping order by Checked, ID"

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                while sqlite3_step(queryStatement) == SQLITE_ROW {
                    // col 0 = ID, 1 = Name, 2 = Quantity, 3 = Checked
                    let id : Int = Int(sqlite3_column_int(queryStatement, 0))
                    let cname = sqlite3_column_text(queryStatement, 1)
                    let cquantity = sqlite3_column_text(queryStatement, 2)
                    let checked : Bool = sqlite3_column_int(queryStatement, 3) == 1

                    // An empty column comes back as nil, so fall back to "" instead of crashing.
                    let name = cname != nil ? String(cString: cname!) : ""
                    let quantity = cquantity != nil ? String(cString: cquantity!) : ""

                    let item : ShoppingItem = ShoppingItem.init()
                    item.initWithData(theRow: id, theName: name, theQuantity: quantity, theChecked: checked)
                    mainDelegate.shoppingItems.add(item)
                }
                sqlite3_finalize(queryStatement)
            } else {
                print("SELECT statement could not be prepared")
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
        }
    }

    /// Inserts a new shopping item. Returns true if it worked.
    func insertShoppingItem(item : ShoppingItem) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var insertStatement : OpaquePointer? = nil
            // NULL for the ID lets SQLite pick the next number itself.
            let insertStatementString : String = "insert into shopping values(NULL, ?, ?, ?)"

            if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {

                // NSString keeps the text in memory until the insert runs.
                let nameStr = (item.name ?? "") as NSString
                let quantityStr = (item.quantity ?? "") as NSString

                sqlite3_bind_text(insertStatement, 1, nameStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 2, quantityStr.utf8String, -1, nil)
                // SQLite has no Bool type, so checked is saved as 1 or 0.
                sqlite3_bind_int(insertStatement, 3, item.checked ? 1 : 0)

                if sqlite3_step(insertStatement) == SQLITE_DONE {
                    print("Inserted shopping row \(sqlite3_last_insert_rowid(db))")
                } else {
                    print("Could not insert shopping row.")
                    returnCode = false
                }
                sqlite3_finalize(insertStatement)
            } else {
                print("INSERT statement could not be prepared.")
                returnCode = false
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
            returnCode = false
        }
        return returnCode
    }

    /// Saves whether one item is checked off. Returns true if it worked.
    func updateChecked(itemID : Int, checked : Bool) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var updateStatement : OpaquePointer? = nil
            let updateStatementString : String = "update shopping set Checked = ? where ID = ?"

            if sqlite3_prepare_v2(db, updateStatementString, -1, &updateStatement, nil) == SQLITE_OK {

                sqlite3_bind_int(updateStatement, 1, checked ? 1 : 0)
                sqlite3_bind_int(updateStatement, 2, Int32(itemID))

                if sqlite3_step(updateStatement) != SQLITE_DONE {
                    print("Could not update shopping row.")
                    returnCode = false
                }
                sqlite3_finalize(updateStatement)
            } else {
                print("UPDATE statement could not be prepared.")
                returnCode = false
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
            returnCode = false
        }
        return returnCode
    }

    /// Deletes one shopping item by its database ID. Returns true if it worked.
    func deleteShoppingItem(itemID : Int) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var deleteStatement : OpaquePointer? = nil
            // Deleting by ID so two items with the same name are never both removed.
            let deleteStatementString : String = "delete from shopping where ID = ?"

            if sqlite3_prepare_v2(db, deleteStatementString, -1, &deleteStatement, nil) == SQLITE_OK {

                sqlite3_bind_int(deleteStatement, 1, Int32(itemID))

                if sqlite3_step(deleteStatement) != SQLITE_DONE {
                    print("Could not delete shopping row.")
                    returnCode = false
                }
                sqlite3_finalize(deleteStatement)
            } else {
                print("DELETE statement could not be prepared.")
                returnCode = false
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
            returnCode = false
        }
        return returnCode
    }

    /// Deletes every item that is checked off. Returns true if it worked.
    func clearCheckedItems() -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var deleteStatement : OpaquePointer? = nil
            // One statement removes all bought items at once instead of looping row by row.
            let deleteStatementString : String = "delete from shopping where Checked = 1"

            if sqlite3_prepare_v2(db, deleteStatementString, -1, &deleteStatement, nil) == SQLITE_OK {

                if sqlite3_step(deleteStatement) != SQLITE_DONE {
                    print("Could not clear checked rows.")
                    returnCode = false
                }
                sqlite3_finalize(deleteStatement)
            } else {
                print("DELETE statement could not be prepared.")
                returnCode = false
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
            returnCode = false
        }
        return returnCode
    }

    /// Returns true if an item with this name is already on the list, ignoring upper/lower case.
    func itemExists(name : String) -> Bool
    {
        var db : OpaquePointer? = nil
        var found : Bool = false

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            // lower() on both sides makes "Butter" and "butter" count as the same item.
            let queryStatementString : String = "select count(*) from shopping where lower(Name) = lower(?)"

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                let nameStr = name as NSString
                sqlite3_bind_text(queryStatement, 1, nameStr.utf8String, -1, nil)

                if sqlite3_step(queryStatement) == SQLITE_ROW {
                    found = sqlite3_column_int(queryStatement, 0) > 0
                }
                sqlite3_finalize(queryStatement)
            } else {
                print("SELECT statement could not be prepared.")
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
        }
        return found
    }
}
