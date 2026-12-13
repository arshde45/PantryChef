
//
//  RecipeMatcher.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Compares recipe ingredients with pantry
//  items and calculates the matching percentage.
//

import UIKit

/// Author: Savleen Kaur
/// Stores the matching result for one recipe.
class RecipeMatch: NSObject {

    /// Recipe associated with this matching result.
    var recipe : Recipe?

    /// Percentage of ingredients available in the pantry.
    var percent : Int = 0

    /// Names of ingredients that are not in the pantry.
    var missing : [String] = []

    /// Fills the matching result with the calculated data.
    func initWithData(theRecipe r:Recipe, thePercent p:Int, theMissing m:[String])
    {
        recipe = r
        percent = p
        missing = m
    }
}

/// Author: Savleen Kaur
/// Finds recipes that can be made using available pantry items.
@MainActor
class RecipeMatcher: NSObject {
    
    /// Converts ingredient names into a common format for comparison.
    func normalizeName(name: String) -> String
    {
        var result = name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // Tomatoes and tomato should be treated as the same ingredient.
        if result.hasSuffix("oes") {
            result = String(result.dropLast(2))
        } else if result.hasSuffix("s") && !result.hasSuffix("ss") {
            result = String(result.dropLast())
        }
        
        return result
    }
    
    /// Compares saved recipes with pantry items and returns ranked matches.
    func findMatches(pantryItems: NSArray, recipes: NSArray, ingredients: NSArray) -> [RecipeMatch]
    {
        let pantryNames : NSMutableDictionary = NSMutableDictionary()
        var matches : [RecipeMatch] = []
        
        // A dictionary allows ingredient names to be checked directly.
        for item in pantryItems {
            
            if let pantryItem = item as? PantryItem {
                
                let name = normalizeName(name: pantryItem.name ?? "")
                
                if !name.isEmpty {
                    pantryNames.setObject(true, forKey: name as NSString)
                }
            }
        }
        
        for item in recipes {
            
            if let recipe = item as? Recipe {
                
                let recipeID : Int? = recipe.id
                
                if recipeID == nil {
                    continue
                }
                
                var totalIngredients : Int = 0
                var availableIngredients : Int = 0
                var missingIngredients : [String] = []
                
                for entry in ingredients {
                    
                    if let ingredient = entry as? Ingredient {
                        
                        // Only compare ingredients belonging to this recipe.
                        if ingredient.recipeID == recipeID {
                            
                            totalIngredients += 1
                            
                            let name = normalizeName(name: ingredient.name ?? "")
                            
                            if pantryNames.object(forKey: name) != nil {
                                availableIngredients += 1
                            } else {
                                missingIngredients.append(ingredient.name ?? "")
                            }
                        }
                    }
                }
                
                // Include recipes with missing ingredients so users can
                // decide what to cook and add missing items to their shopping list.

                // Include recipes with missing ingredients so users can
                // decide what to cook and add missing items to their shopping list.
                if totalIngredients > 0 {

                    let percentage = Int(
                        (Double(availableIngredients) /
                         Double(totalIngredients) * 100).rounded()
                    )

                    let match = RecipeMatch.init()

                    match.initWithData(
                        theRecipe: recipe,
                        thePercent: percentage,
                        theMissing: missingIngredients
                    )

                    matches.append(match)
                }
            }
        }

        // Show recipes with the highest matching percentage first.
        matches.sort {
            $0.percent > $1.percent
        }

        return matches
    }
}
