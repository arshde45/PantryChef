//
//  OnlineRecipeDetailViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Shows an online recipe's web page with a loading spinner and saves it to My Recipes.
//

import UIKit
import WebKit

class OnlineRecipeDetailViewController: UIViewController, WKNavigationDelegate {

    // MARK: - Fields

    /// Web view showing the recipe's source page.
    @IBOutlet var myWebView : WKWebView!

    /// Spinner shown while the page loads.
    @IBOutlet var spinner : UIActivityIndicatorView!

    /// The meal tapped on the Discover screen. Set by DiscoverViewController.
    var recipe : OnlineRecipe?

    /// Shared app delegate, where the saved recipe list lives.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    // MARK: - View Lifecycle

    /// Runs once when the screen opens: sets the title, adds Save and loads the page.
    override func viewDidLoad() {
        super.viewDidLoad()

        title = recipe?.name
        myWebView.navigationDelegate = self

        // Save sits in the navigation bar so it's always visible above the web page.
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(saveRecipe))

        if let url = recipe?.bestWebURL() {
            myWebView.load(URLRequest(url: url))
        }
    }

    // MARK: - Web View Methods

    /// Page started loading: show the spinner.
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        spinner.startAnimating()
    }

    /// Page finished loading: hide the spinner.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
    }

    /// Page failed to load: hide the spinner and explain why.
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        spinner.stopAnimating()
        showAlert(title: "Page didn't load", message: "Check your internet connection. You can still save the recipe.")
    }

    // MARK: - Saving

    /// Save button: copies the online recipe and its ingredients into My Recipes.
    @objc func saveRecipe()
    {
        guard let recipe = recipe else {
            return
        }

        let recipeStore = RecipeStore()
        let name = recipe.name ?? ""

        // Re-read first so the duplicate check sees every saved recipe.
        recipeStore.readRecipesFromDatabase()
        for case let saved as Recipe in mainDelegate.recipes {
            if (saved.name ?? "").lowercased() == name.lowercased() {
                showAlert(title: "Already saved", message: "\(name) is already in My Recipes.")
                return
            }
        }

        // The API uses \r\n line breaks, but My Recipes splits steps on \n.
        let steps = (recipe.instructions ?? "").replacingOccurrences(of: "\r\n", with: "\n")

        let newRecipe : Recipe = Recipe.init()
        // TheMealDB has no prep time or servings, so typical defaults are used.
        newRecipe.initWithData(theRow: 0, theName: name, theCategory: recipe.category ?? "", thePrepTime: 30, theServings: 4, theSteps: steps, theSourceURL: recipe.bestWebURL()?.absoluteString ?? "")

        let newID = recipeStore.insertRecipe(recipe: newRecipe)
        // insertRecipe returns -1 when the insert fails.
        if newID < 0 {
            showAlert(title: "Error", message: "Could not save the recipe.")
            return
        }

        // Ingredients go in their own table, linked by the new recipe's ID,
        // so What Can I Cook and Add Missing can use them.
        let ingredientStore = IngredientStore()
        for case let item as NSDictionary in recipe.ingredients {
            let ingredient : Ingredient = Ingredient.init()
            ingredient.initWithData(theRow: 0, theRecipeID: newID, theName: item["name"] as? String ?? "", theAmount: item["amount"] as? String ?? "")
            _ = ingredientStore.insertIngredient(ingredient: ingredient)
        }

        // Disable Save so the same recipe can't be added twice.
        navigationItem.rightBarButtonItem?.isEnabled = false
        showAlert(title: "Saved", message: "\(name) was added to My Recipes.")
    }

    /// Shows a simple alert with an OK button.
    func showAlert(title: String, message: String)
    {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }
    
}
