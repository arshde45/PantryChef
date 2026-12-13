//
//  OnlineRecipe.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Data class for one recipe from TheMealDB web API, built from its JSON dictionary.
//

import UIKit

class OnlineRecipe: NSObject {

    /// TheMealDB's ID for the meal, e.g. "52772".
    var mealID : String?

    /// Meal name, e.g. "Teriyaki Chicken Casserole".
    var name : String?

    /// Category from the API, e.g. "Chicken" or "Dessert".
    var category : String?

    /// Cuisine from the API, e.g. "Japanese".
    var area : String?

    /// Full cooking instructions as one block of text.
    var instructions : String?

    /// Link to the meal's photo.
    var thumbnailURL : String?

    /// Link to the original recipe website, if the API has one.
    var sourceURL : String?

    /// Link to a YouTube video, if the API has one.
    var youtubeURL : String?

    /// Ingredients as NSDictionary objects with "name" and "amount" keys.
    var ingredients : NSMutableArray = NSMutableArray()

    /// Fills the text fields at once, in the initWithData style used in class.
    func initWithData(theID i: String, theName n: String, theCategory c: String, theArea a: String, theInstructions ins: String, theThumbnail t: String, theSource s: String, theYoutube y: String)
    {
        mealID = i
        name = n
        category = c
        area = a
        instructions = ins
        thumbnailURL = t
        sourceURL = s
        youtubeURL = y
    }

    /// Fills the object from one "meal" dictionary in TheMealDB's JSON.
    func initWithDictionary(_ meal: NSDictionary)
    {
        // Missing fields come back as null, so each one falls back to "".
        initWithData(theID: meal["idMeal"] as? String ?? "",
                     theName: meal["strMeal"] as? String ?? "",
                     theCategory: meal["strCategory"] as? String ?? "",
                     theArea: meal["strArea"] as? String ?? "",
                     theInstructions: meal["strInstructions"] as? String ?? "",
                     theThumbnail: meal["strMealThumb"] as? String ?? "",
                     theSource: meal["strSource"] as? String ?? "",
                     theYoutube: meal["strYoutube"] as? String ?? "")

        ingredients.removeAllObjects()

        // The API sends up to 20 numbered ingredient/measure pairs instead of an array.
        for i in 1...20 {
            let ingredientName = (meal["strIngredient\(i)"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let amount = (meal["strMeasure\(i)"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

            // Unused slots are empty strings, so skip them.
            if !ingredientName.isEmpty {
                let ingredient : NSDictionary = ["name": ingredientName, "amount": amount]
                ingredients.add(ingredient)
            }
        }
    }

    /// Line shown under the name in the results list, e.g. "Chicken · Japanese".
    func subtitleText() -> String
    {
        return "\(category ?? "") · \(area ?? "")"
    }

    /// Best web page to show for this recipe: the source site, then YouTube, then TheMealDB's own page.
    func bestWebURL() -> URL?
    {
        let candidates : NSArray = [sourceURL ?? "", youtubeURL ?? ""]

        for case let link as String in candidates {
            if link.isEmpty {
                continue
            }
            // iOS blocks plain http pages, so upgrade old links to https.
            let secureLink = link.hasPrefix("http://") ? "https://" + link.dropFirst(7) : link
            if let url = URL(string: secureLink) {
                return url
            }
        }

        // Every meal has a page on TheMealDB, so this always works as a last resort.
        return URL(string: "https://www.themealdb.com/meal/\(mealID ?? "")")
    }
}
