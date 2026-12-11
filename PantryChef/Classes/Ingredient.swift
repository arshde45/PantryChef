
//
//  Ingredient.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Data class for one ingredient in a recipe.
//  Each object matches one row of the ingredients table in SQLite.
//

import UIKit

class Ingredient: NSObject {

    /// Database row ID (primary key) for the ingredient.
    var id : Int?

    /// ID of the recipe that this ingredient belongs to.
    var recipeID : Int?

    /// Name of the ingredient, e.g. "Tomatoes".
    var name : String?

    /// Amount of the ingredient needed, e.g. "4" or "500 ml".
    var amount : String?

    /// Fills all the ingredient fields using the data provided.
    func initWithData(theRow i:Int, theRecipeID r:Int, theName n:String, theAmount a:String)
    {
        id = i
        recipeID = r
        name = n
        amount = a
    }
}
