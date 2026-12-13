//
//  DiscoverViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Discover screen. Searches TheMealDB online and lists the matching meals.
//

import UIKit

class DiscoverViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    // MARK: - Fields

    /// Search bar at the top of the screen.
    @IBOutlet var mySearchBar : UISearchBar!

    /// Table listing the search results.
    @IBOutlet var myTableView : UITableView!

    /// Spinner shown while waiting for TheMealDB.
    @IBOutlet var spinner : UIActivityIndicatorView!

    /// Message shown when there are no results or no internet.
    @IBOutlet var lblEmpty : UILabel!

    /// Does the web requests to TheMealDB.
    let apiClient = RecipeAPIClient()

    /// Current results, as OnlineRecipe objects.
    var results : NSArray = NSArray()

    /// The meal the user tapped, passed to the detail screen.
    var selectedRecipe : OnlineRecipe?

    // MARK: - View Lifecycle

    /// Runs once when the screen is created. Hooks up the table and search bar and loads starter results.
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Discover"
        myTableView.dataSource = self
        myTableView.delegate = self
        mySearchBar.delegate = self
        // Scrolling the results hides the keyboard.
        myTableView.keyboardDismissMode = .onDrag

        // Starter search, so the screen isn't empty the first time it opens.
        mySearchBar.text = "chicken"
        searchFor(keyword: "chicken")
    }

    // MARK: - Searching

    /// Asks TheMealDB for meals matching the keyword and shows them.
    func searchFor(keyword: String)
    {
        spinner.startAnimating()
        lblEmpty.isHidden = true

        // Task lets the request run without freezing the screen.
        Task {
            do {
                let found = try await apiClient.searchMeals(keyword: keyword)
                results = found
                myTableView.reloadData()
                lblEmpty.text = "No meals found for \"\(keyword)\"."
                lblEmpty.isHidden = found.count > 0
            } catch {
                // Most failures are no internet, so say that plainly.
                results = NSArray()
                myTableView.reloadData()
                lblEmpty.text = "Couldn't reach TheMealDB. Check your internet connection."
                lblEmpty.isHidden = false
            }
            spinner.stopAnimating()
        }
    }

    /// Search button on the keyboard: runs a new search.
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let keyword = (searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        // An empty search would return nothing useful.
        if keyword.isEmpty {
            return
        }
        searchBar.resignFirstResponder()
        searchFor(keyword: keyword)
    }

    // MARK: - Table Methods

    /// Number of rows: one per result.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return results.count
    }

    /// Row height, tall enough for the photo.
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 84
    }

    /// Fills each cell with one result.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let tableCell = tableView.dequeueReusableCell(withIdentifier: "onlinecell") as! OnlineRecipeCell
        let recipe = results[indexPath.row] as! OnlineRecipe
        tableCell.setRecipe(recipe)
        return tableCell
    }
    
    /// Tap a result to open its recipe page.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selectedRecipe = results[indexPath.row] as? OnlineRecipe
        performSegue(withIdentifier: "DiscoverSegueToDetail", sender: self)
    }

    /// Passes the tapped meal to the detail screen before it opens.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "DiscoverSegueToDetail", let detail = segue.destination as? OnlineRecipeDetailViewController {
            detail.recipe = selectedRecipe
        }
    }
}
