//
//  RecipeStore.swift
//  PantryChef
//
//  Author: Abhishek Chauhan
//  Description: SQLite access for the recipes table: read all, insert, and find one recipe by ID.
//

import UIKit
import SQLite3

// UIApplication can only be used on the main thread, and every
// call to this class comes from a screen, so the class lives there too.
@MainActor
class RecipeStore: NSObject {

    /// Shared app delegate. Gives the database path and holds the shared recipe list.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Reads every recipe, in the order they were added, into mainDelegate.recipes.
    func readRecipesFromDatabase()
    {
        // Clear first, or every reload would add duplicate rows.
        mainDelegate.recipes.removeAllObjects()

        var db : OpaquePointer? = nil

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var queryStatement : OpaquePointer? = nil
            // Oldest first matches the order in the Figma design.
            let queryStatementString : String = "select * from recipes order by ID"

            if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {

                while sqlite3_step(queryStatement) == SQLITE_ROW {
                    // col 0 = ID, 1 = Name, 2 = Category, 3 = PrepTime,
                    // 4 = Servings, 5 = Steps, 6 = SourceURL
                    let id : Int = Int(sqlite3_column_int(queryStatement, 0))
                    let cname = sqlite3_column_text(queryStatement, 1)
                    let ccategory = sqlite3_column_text(queryStatement, 2)
                    let prepTime : Int = Int(sqlite3_column_int(queryStatement, 3))
                    let servings : Int = Int(sqlite3_column_int(queryStatement, 4))
                    let csteps = sqlite3_column_text(queryStatement, 5)
                    let curl = sqlite3_column_text(queryStatement, 6)

                    // An empty column comes back as nil, so fall back to "" instead of crashing.
                    let name = cname != nil ? String(cString: cname!) : ""
                    let category = ccategory != nil ? String(cString: ccategory!) : ""
                    let steps = csteps != nil ? String(cString: csteps!) : ""
                    let url = curl != nil ? String(cString: curl!) : ""

                    let recipe : Recipe = Recipe.init()
                    recipe.initWithData(theRow: id, theName: name, theCategory: category, thePrepTime: prepTime, theServings: servings, theSteps: steps, theSourceURL: url)
                    mainDelegate.recipes.add(recipe)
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

    /// Inserts a new recipe. Returns its new database ID, or -1 if it failed.
    /// Savleen's Add Recipe screen needs the ID to save its ingredients.
    func insertRecipe(recipe : Recipe) -> Int
    {
        var db : OpaquePointer? = nil
        var newID : Int = -1

        if sqlite3_open(mainDelegate.databasePath, &db) == SQLITE_OK {

            var insertStatement : OpaquePointer? = nil
            // NULL for the ID lets SQLite pick the next number itself.
            let insertStatementString : String = "insert into recipes values(NULL, ?, ?, ?, ?, ?, ?)"

            if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {

                // Cast to NSString so the text stays in memory until the insert runs.
                // Without this, later columns can overwrite earlier ones.
                let nameStr = (recipe.name ?? "") as NSString
                let categoryStr = (recipe.category ?? "") as NSString
                let stepsStr = (recipe.steps ?? "") as NSString
                let urlStr = (recipe.sourceURL ?? "") as NSString

                sqlite3_bind_text(insertStatement, 1, nameStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 2, categoryStr.utf8String, -1, nil)
                sqlite3_bind_int(insertStatement, 3, Int32(recipe.prepTime ?? 0))
                sqlite3_bind_int(insertStatement, 4, Int32(recipe.servings ?? 1))
                sqlite3_bind_text(insertStatement, 5, stepsStr.utf8String, -1, nil)
                sqlite3_bind_text(insertStatement, 6, urlStr.utf8String, -1, nil)

                if sqlite3_step(insertStatement) == SQLITE_DONE {
                    newID = Int(sqlite3_last_insert_rowid(db))
                    print("Inserted recipe row \(newID)")
                } else {
                    print("Could not insert recipe row.")
                }
                sqlite3_finalize(insertStatement)
            } else {
                print("INSERT statement could not be prepared.")
            }
            sqlite3_close(db)
        } else {
            print("Unable to open database.")
        }
        return newID
    }

    /// Finds a recipe in the loaded list by its ID, or nil if it isn't there.
    /// Used by Recipe Detail, which only gets the ID from mainDelegate.
    func findRecipe(recipeID : Int) -> Recipe?
    {
        for item in mainDelegate.recipes {
            let recipe = item as! Recipe
            if recipe.id == recipeID {
                return recipe
            }
        }
        return nil
    }
}
