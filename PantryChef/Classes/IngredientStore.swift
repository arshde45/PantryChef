
//
//  IngredientStore.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Handles reading and inserting recipe
//  ingredients in the SQLite database.
//

import UIKit
import SQLite3

/// Handles database operations for recipe ingredients.
@MainActor
class IngredientStore: NSObject {

    /// Shared app delegate used to access the database path.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Returns all ingredients belonging to a specific recipe.
    func readIngredients(recipeID: Int) -> NSMutableArray
    {
        return readIngredientRows(recipeID: recipeID)
    }

    /// Returns all ingredients stored in the database.
    func readAllIngredients() -> NSMutableArray
    {
        return readIngredientRows(recipeID: nil)
    }

    /// Reads ingredient rows with an optional recipe ID filter.
    private func readIngredientRows(recipeID: Int?) -> NSMutableArray
    {
        let ingredients : NSMutableArray = NSMutableArray()
        var db : OpaquePointer? = nil

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            var queryStatementString : String = "select * from ingredients"

            // Only filter by recipe when a specific recipe is requested.
            if recipeID != nil {
                queryStatementString = "select * from ingredients where RecipeID = ?"
            }

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                if let selectedID = recipeID {
                    sqlite3_bind_int(queryStatement, 1, Int32(selectedID))
                }

                while sqlite3_step(queryStatement) == SQLITE_ROW {

                    let id : Int = Int(sqlite3_column_int(queryStatement, 0))
                    let recipe : Int = Int(sqlite3_column_int(queryStatement, 1))
                    let cname = sqlite3_column_text(queryStatement, 2)
                    let camount = sqlite3_column_text(queryStatement, 3)

                    // Empty database columns should not cause the app to crash.
                    let name = cname != nil ? String(cString: cname!) : ""
                    let amount = camount != nil ? String(cString: camount!) : ""

                    let ingredient : Ingredient = Ingredient.init()

                    ingredient.initWithData(
                        theRow: id,
                        theRecipeID: recipe,
                        theName: name,
                        theAmount: amount
                    )

                    ingredients.add(ingredient)
                }

                sqlite3_finalize(queryStatement)

            } else {
                print("SELECT ingredient statement could not be prepared.")
            }

        } else {
            print("Unable to open database.")
        }

        sqlite3_close(db)

        return ingredients
    }

    /// Inserts an ingredient and returns true if it was saved.
    func insertIngredient(ingredient: Ingredient) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = true

        // An ingredient must belong to a recipe and have a name.
        guard let recipeID = ingredient.recipeID,
              let name = ingredient.name,
              !name.isEmpty else {
            print("Ingredient information is missing.")
            return false
        }

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var insertStatement : OpaquePointer? = nil

            // NULL allows SQLite to generate the ingredient ID.
            let insertStatementString : String = "insert into ingredients values(NULL, ?, ?, ?)"

            if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {

                let nameStr = name as NSString
                let amountStr = (ingredient.amount ?? "") as NSString

                sqlite3_bind_int(insertStatement, 1, Int32(recipeID))
                sqlite3_bind_text(insertStatement, 2, nameStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 3, amountStr.utf8String, -1, nil)

                if sqlite3_step(insertStatement) == SQLITE_DONE {
                    print("Inserted ingredient row \(sqlite3_last_insert_rowid(db))")
                } else {
                    print("Could not insert ingredient row.")
                    returnCode = false
                }

                sqlite3_finalize(insertStatement)

                // Keep the strings alive until SQLite finishes using them.
                withExtendedLifetime(nameStr) {}
                withExtendedLifetime(amountStr) {}

            } else {
                print("INSERT ingredient statement could not be prepared.")
                returnCode = false
            }

        } else {
            print("Unable to open database.")
            returnCode = false
        }

        sqlite3_close(db)

        return returnCode
    }
    
    
    /// Removes a recipe and all its associated ingredients from SQLite.
    func deleteRecipeRecords(recipeID: Int) -> Bool
    {
        var db : OpaquePointer? = nil
        var returnCode : Bool = false

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            // Both deletions must succeed to avoid leaving
            // ingredients without a corresponding recipe.
            let query = """
                BEGIN TRANSACTION;
                DELETE FROM ingredients WHERE RecipeID = \(recipeID);
                DELETE FROM recipes WHERE ID = \(recipeID);
                COMMIT;
                """

            if sqlite3_exec(db, query, nil, nil, nil) == SQLITE_OK {
                returnCode = true
            } else {
                sqlite3_exec(db, "ROLLBACK;", nil, nil, nil)
                print("Could not remove incomplete recipe.")
            }

        } else {
            print("Unable to open database.")
        }

        sqlite3_close(db)

        return returnCode
    }

}
