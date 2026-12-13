
//
//  WhatCanICookViewController.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Displays recipes ranked by how many
//  of their ingredients are available in the pantry.
//

import UIKit

/// Displays and manages the recipe matching screen.
class WhatCanICookViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    // MARK: - Fields

    /// Shared app delegate containing pantry items and recipes.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Used to read pantry items from SQLite.
    let pantryStore = PantryStore()

    /// Used to read saved recipes from SQLite.
    let recipeStore = RecipeStore()

    /// Used to read recipe ingredients from SQLite.
    let ingredientStore = IngredientStore()

    /// Calculates the matching percentage for each recipe.
    let recipeMatcher = RecipeMatcher()

    /// Holds the matching results in descending percentage order.
    var matches : [RecipeMatch] = []

    /// Table displaying the matching recipes.
    @IBOutlet var myTableView : UITableView!

    // MARK: - View Lifecycle

    
    /// Runs when the screen is first loaded.
    override func viewDidLoad()
    {
        super.viewDidLoad()

        // Keep the heading consistent with the other app screens.
        navigationItem.title = "What Can I Cook?"
        navigationItem.largeTitleDisplayMode = .always

        myTableView.dataSource = self
        myTableView.delegate = self
    }


    /// Runs every time the screen becomes visible.
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)

        // Refresh the results in case the user changed
        // their pantry items or saved recipes.
        refreshMatches()
    }

    /// Reloads the database information and calculates new matches.
    func refreshMatches()
    {
        pantryStore.readPantryFromDatabase()
        recipeStore.readRecipesFromDatabase()

        let ingredients = ingredientStore.readAllIngredients()

        matches = recipeMatcher.findMatches(
            pantryItems: mainDelegate.pantryItems,
            recipes: mainDelegate.recipes,
            ingredients: ingredients
        )

        myTableView.reloadData()
    }

    // MARK: - Table Methods

    /// Returns the number of matching recipes.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return matches.count
    }

    /// Provides enough space for the recipe and missing ingredients.
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return 100
    }

    
    /// Displays the matching information for one recipe.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let tableCell = tableView.dequeueReusableCell(withIdentifier: "matchcell") as? MatchCell ?? MatchCell(style: .default, reuseIdentifier: "matchcell")

        let match = matches[indexPath.row]

        tableCell.lblName.text = match.recipe?.name

        let category = match.recipe?.category ?? ""
        let prepTime = match.recipe?.prepTime ?? 0

        tableCell.lblDetail.text = "\(category) · \(prepTime) min"
        tableCell.lblPercent.text = "\(match.percent)%"

        // Red indicates that none of the required ingredients are available.
        if match.percent == 0 {

            tableCell.lblPercent.textColor = .systemRed
            tableCell.lblPercent.backgroundColor =
                UIColor.systemRed.withAlphaComponent(0.12)

        } else {

            tableCell.lblPercent.textColor = .systemGreen
            tableCell.lblPercent.backgroundColor =
                UIColor.systemGreen.withAlphaComponent(0.12)
        }

        // Green indicates that no additional ingredients are needed.
        if match.missing.isEmpty {

            tableCell.lblAvailability.text = "All ingredients in your pantry"
            tableCell.lblAvailability.textColor = .systemGreen

        } else {

            tableCell.lblAvailability.text = "Missing: " + match.missing.joined(separator: ", ")
            tableCell.lblAvailability.textColor = .secondaryLabel
        }

        tableCell.accessoryType = .disclosureIndicator

        return tableCell
    }

    /// Opens the detail screen for the selected recipe.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        tableView.deselectRow(at: indexPath, animated: true)

        // The shared ID tells Recipe Detail which recipe to display.
        if let recipeID = matches[indexPath.row].recipe?.id {

            mainDelegate.selectedRecipeID = recipeID

            performSegue(withIdentifier: "MatchSegueToRecipeDetail", sender: self)
        }
    }
}
