//
//  ShoppingStore.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Reads, adds, checks off and deletes shopping list items in the SQLite shopping table.
//

import UIKit
import SQLite3

@MainActor
class ShoppingStore: NSObject {

    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    func readShoppingFromDatabase()
    {
        mainDelegate.shoppingItems.removeAllObjects()

        var db : OpaquePointer? = nil

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            let queryStatementString : String = "select * from shopping order by Checked, ID"

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                while sqlite3_step(queryStatement) == SQLITE_ROW {
                    let id : Int = Int(sqlite3_column_int(queryStatement, 0))
                    let cname = sqlite3_column_text(queryStatement, 1)
                    let cquantity = sqlite3_column_text(queryStatement, 2)
                    let checked : Bool = sqlite3_column_int(queryStatement, 3) == 1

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

    func insertShoppingItem(item : ShoppingItem) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var insertStatement : OpaquePointer? = nil
            let insertStatementString : String = "insert into shopping values(NULL, ?, ?, ?)"

            if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {

                let nameStr = (item.name ?? "") as NSString
                let quantityStr = (item.quantity ?? "") as NSString

                sqlite3_bind_text(insertStatement, 1, nameStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 2, quantityStr.utf8String, -1, nil)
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

    func deleteShoppingItem(itemID : Int) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var deleteStatement : OpaquePointer? = nil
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

    func clearCheckedItems() -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var deleteStatement : OpaquePointer? = nil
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

    func itemExists(name : String) -> Bool
    {
        var db : OpaquePointer? = nil
        var found : Bool = false

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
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
