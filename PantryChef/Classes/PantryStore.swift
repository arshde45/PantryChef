//
//  PantryStore.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: Handles all SQLite work for the pantry table:
//  reading items, adding new ones and deleting them.
//

import UIKit
import SQLite3

// UIApplication can only be used on the main thread, and every
// call to this class comes from a screen, so the class lives there too.
@MainActor
class PantryStore: NSObject {

    /// Shared app delegate. Gives the database path and holds the shared pantry list.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Reads every pantry row, soonest expiry first, into mainDelegate.pantryItems.
    func readPantryFromDatabase()
    {
        // Clear first, or every reload would add duplicate rows.
        mainDelegate.pantryItems.removeAllObjects()

        var db : OpaquePointer? = nil

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            // Sorting in SQL puts the food that needs using first at the top.
            let queryStatementString : String = "select * from pantry order by Expiry"

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                while sqlite3_step(queryStatement) == SQLITE_ROW {
                    // col 0 = ID, 1 = Name, 2 = Quantity, 3 = Unit, 4 = Expiry
                    let id : Int = Int(sqlite3_column_int(queryStatement, 0))
                    let cname = sqlite3_column_text(queryStatement, 1)
                    let quantity : Int = Int(sqlite3_column_int(queryStatement, 2))
                    let cunit = sqlite3_column_text(queryStatement, 3)
                    let cexpiry = sqlite3_column_text(queryStatement, 4)

                    // An empty column comes back as nil, so fall back to "" instead of crashing.
                    let name = cname != nil ? String(cString: cname!) : ""
                    let unit = cunit != nil ? String(cString: cunit!) : ""
                    let expiry = cexpiry != nil ? String(cString: cexpiry!) : ""

                    let item : PantryItem = PantryItem.init()
                    item.initWithData(theRow: id, theName: name, theQuantity: quantity, theUnit: unit, theExpiry: expiry)
                    mainDelegate.pantryItems.add(item)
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

    /// Inserts a new pantry item. Returns true if it worked.
    func insertPantryItem(item : PantryItem) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var insertStatement : OpaquePointer? = nil
            // NULL for the ID lets SQLite pick the next number itself.
            let insertStatementString : String = "insert into pantry values(NULL, ?, ?, ?, ?)"

            if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {

                // Cast to NSString so the text stays in memory until the insert runs.
                // Without this, later columns can overwrite earlier ones.
                let nameStr = item.name! as NSString
                let unitStr = item.unit! as NSString
                let expiryStr = item.expiry! as NSString

                sqlite3_bind_text(insertStatement, 1, nameStr.utf8String, -1, nil)
                sqlite3_bind_int(insertStatement, 2, Int32(item.quantity!))
                sqlite3_bind_text(insertStatement, 3, unitStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 4, expiryStr.utf8String, -1, nil)

                if sqlite3_step(insertStatement) == SQLITE_DONE {
                    print("Inserted pantry row \(sqlite3_last_insert_rowid(db))")
                } else {
                    print("Could not insert pantry row.")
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

    /// Deletes one pantry item by its database ID. Returns true if it worked.
    func deletePantryItem(itemID : Int) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var deleteStatement : OpaquePointer? = nil
            // Deleting by ID instead of by name, so two items with the same name aren't both removed.
            let deleteStatementString : String = "delete from pantry where ID = ?"

            if sqlite3_prepare_v2(db, deleteStatementString, -1, &deleteStatement, nil) == SQLITE_OK {

                sqlite3_bind_int(deleteStatement, 1, Int32(itemID))

                if sqlite3_step(deleteStatement) != SQLITE_DONE {
                    print("Could not delete pantry row.")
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
}
