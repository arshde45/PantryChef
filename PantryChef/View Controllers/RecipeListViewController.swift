//
//  RecipeListViewController.swift
//  PantryChef
//
//  Created by Abhishek Abhishek on 2026-12-10.
//
import UIKit

class RecipeListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    // MARK: - Fields

    /// Shared app delegate, where the recipe list and selected recipe ID live.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Does all the SQLite work for the recipes table.
    let recipeStore = RecipeStore()

    /// The recipes currently shown, after the search filter is applied.
    var filteredRecipes : NSMutableArray = NSMutableArray()

    /// Table listing the recipes.
    @IBOutlet var myTableView : UITableView!

    /// Search box above the list.
    @IBOutlet var mySearchBar : UISearchBar!

    /// Switch between My Recipes and Discover.
    @IBOutlet var segView : UISegmentedControl!

    /// Count under the table, e.g. "6 recipes".
    @IBOutlet var lblCount : UILabel!

    // MARK: - View Lifecycle

    /// Runs once when the screen is first created.
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    /// Runs every time the Recipes tab comes on screen.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Coming back from Discover should land on the list, not stay on Discover.
        segView.selectedSegmentIndex = 0
        refreshRecipes()
    }

    /// Reloads recipes from SQLite, keeping whatever is typed in the search box.
    func refreshRecipes()
    {
        recipeStore.readRecipesFromDatabase()
        applySearch(text: mySearchBar.text ?? "")
    }

    /// Fills filteredRecipes with the recipes whose name contains the text.
    func applySearch(text : String)
    {
        filteredRecipes.removeAllObjects()
        let searchText = text.trimmingCharacters(in: .whitespaces)

        for item in mainDelegate.recipes {
            let recipe = item as! Recipe
            // An empty search shows everything; otherwise ignore upper/lower case.
            if searchText.isEmpty || (recipe.name ?? "").localizedCaseInsensitiveContains(searchText) {
                filteredRecipes.add(recipe)
            }
        }

        myTableView.reloadData()
        updateCount()
    }

    /// Updates the count line under the table.
    func updateCount()
    {
        let count = filteredRecipes.count
        // "1 recipes" looks broken, so pick the right word.
        let word = count == 1 ? "recipe" : "recipes"
        lblCount.text = "\(count) \(word)"
    }

    /// Where Savleen's Add Recipe screen returns to after Cancel or Save.
    @IBAction func unwindToRecipeListViewController(sender : UIStoryboardSegue)
    {
        // A sheet closing doesn't trigger viewWillAppear on this screen,
        // so reload here to show the recipe that was just added.
        refreshRecipes()
    }

    // MARK: - Search Bar

    /// Filters the list on every keystroke.
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applySearch(text: searchText)
    }

    /// Closes the keyboard when the user taps Search.
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    // MARK: - My Recipes / Discover

    /// Opens the Discover web page when the second segment is picked.
    @IBAction func viewChanged(sender : UISegmentedControl)
    {
        if sender.selectedSegmentIndex == 1 {
            performSegue(withIdentifier: "ListSegueToDiscover", sender: self)
        }
    }

    // MARK: - Table Methods

    /// Number of rows: one per recipe that matches the search.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRecipes.count
    }

    /// Row height, taken from the Figma design (76 pt).
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 76
    }

    /// Fills each cell with one recipe.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let tableCell = tableView.dequeueReusableCell(withIdentifier: "recipecell") as? RecipeCell ?? RecipeCell(style: .default, reuseIdentifier: "recipecell")

        let recipe = filteredRecipes[indexPath.row] as! Recipe
        tableCell.lblName.text = recipe.name
        tableCell.lblDetail.text = recipe.listDetailText()
        tableCell.accessoryType = .disclosureIndicator

        return tableCell
    }
    
    
    /// Author: Savleen Kaur
    /// Allows the user to delete a recipe by swiping left.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete {

            let recipe = filteredRecipes[indexPath.row] as! Recipe

            guard let recipeID = recipe.id else {
                return
            }

            let ingredientStore = IngredientStore()

            // Remove both the recipe and its ingredients so
            // unused ingredient records are not left behind.
            if ingredientStore.deleteRecipeRecords(recipeID: recipeID) {

                let documentsDir = NSSearchPathForDirectoriesInDomains(
                    .documentDirectory,
                    .userDomainMask,
                    true
                )[0]

                let photoPath = documentsDir.appending("/recipe_\(recipeID).jpg")

                refreshRecipes()

                // Remove the photo because its recipe no longer exists.
                if FileManager.default.fileExists(atPath: photoPath) {

                    do {
                        try FileManager.default.removeItem(atPath: photoPath)
                    } catch {
                        let alert = UIAlertController(
                            title: "Photo Error",
                            message: "Recipe deleted, but its photo could not be removed.",
                            preferredStyle: .alert
                        )

                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        present(alert, animated: true)
                    }
                }

            } else {

                let alert = UIAlertController(
                    title: "Delete Error",
                    message: "The recipe could not be deleted.",
                    preferredStyle: .alert
                )

                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }
        }
    }


    /// Opens Recipe Detail for the tapped recipe.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let recipe = filteredRecipes[indexPath.row] as! Recipe
        // Detail reads the ID from the app delegate, so set it before moving.
        mainDelegate.selectedRecipeID = recipe.id!
        performSegue(withIdentifier: "ListSegueToDetail", sender: self)
    }
    /// Gives the web view its address and title before it opens.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ListSegueToDiscover" {
            let webScreen = segue.destination as! WebViewController
            webScreen.urlString = "https://www.allrecipes.com"
            webScreen.title = "Discover"
        }
    }
}
