//
//  Recipe.swift
//  PantryChef
//
//  Author: Abhishek Chauhan
//  Description: Data class for one recipe row (name, category, prep time, servings, steps, source URL).
//

import UIKit

class Recipe: NSObject {

    /// Database row ID (primary key). Ingredients link to it by RecipeID.
    var id : Int?

    /// Recipe name, e.g. "Tomato Soup".
    var name : String?

    /// Meal type: Breakfast, Lunch, Dinner or Dessert.
    var category : String?

    /// Preparation time in minutes.
    var prepTime : Int?

    /// How many people the recipe serves.
    var servings : Int?

    /// All steps in one block of text, one step per line.
    var steps : String?

    /// Web page for the original recipe, opened by "View Source".
    var sourceURL : String?

    /// Fills every field at once, in the same initWithData style used in class.
    func initWithData(theRow i:Int, theName n:String, theCategory c:String, thePrepTime p:Int, theServings s:Int, theSteps st:String, theSourceURL u:String)
    {
        id = i
        name = n
        category = c
        prepTime = p
        servings = s
        steps = st
        sourceURL = u
    }

    /// Short line under the name in lists, e.g. "Lunch · 15 min".
    func listDetailText() -> String
    {
        return "\(category ?? "") · \(prepTime ?? 0) min"
    }

    /// Longer line on the detail screen, e.g. "Lunch · 2 servings · 15 min prep time".
    func metadataText() -> String
    {
        // "1 servings" reads wrong, so pick the right word.
        let servingWord = servings == 1 ? "serving" : "servings"
        return "\(category ?? "") · \(servings ?? 0) \(servingWord) · \(prepTime ?? 0) min prep time"
    }

    /// The steps split into separate lines, with blank lines removed.
    func stepsArray() -> NSArray
    {
        let lines = (steps ?? "").components(separatedBy: "\n")
        // People often leave an empty line at the end of a text box.
        let cleaned = lines.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return cleaned as NSArray
    }
}
