//
//  RecipeAPIClient.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Calls TheMealDB REST API with URLSession and turns the JSON into OnlineRecipe objects.
//

import UIKit

class RecipeAPIClient: NSObject {

    /// Start of every TheMealDB request. "1" is the free test key the API provides.
    let baseURL : String = "https://www.themealdb.com/api/json/v1/1/"

    /// Searches TheMealDB by meal name and returns an NSArray of OnlineRecipe objects.
    func searchMeals(keyword: String) async throws -> NSArray
    {
        let results = NSMutableArray()

        // URLComponents encodes spaces and symbols, so "fried rice" still works.
        var components = URLComponents(string: baseURL + "search.php")
        components?.queryItems = [URLQueryItem(name: "s", value: keyword)]

        guard let url = components?.url else {
            return results
        }

        // await lets the screen stay responsive while the request runs.
        let (data, response) = try await URLSession.shared.data(from: url)

        // Anything other than 200 means the server had a problem.
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            throw URLError(.badServerResponse)
        }

        let json = try JSONSerialization.jsonObject(with: data) as? NSDictionary

        // "meals" is null when nothing matches, so return an empty list instead of crashing.
        guard let meals = json?["meals"] as? NSArray else {
            return results
        }

        for case let meal as NSDictionary in meals {
            let recipe : OnlineRecipe = OnlineRecipe.init()
            recipe.initWithDictionary(meal)
            results.add(recipe)
        }

        return results
    }
}
