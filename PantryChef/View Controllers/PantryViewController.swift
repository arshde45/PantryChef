//
//  PantryViewController.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: The Pantry tab. Lists everything in the user's pantry,
//  soonest expiry first, marks items about to expire in red, and lets
//  the user swipe to delete or open the Add Pantry Item screen.
//

import UIKit

class PantryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    // MARK: - Fields

    /// Shared app delegate, where the pantry list lives.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Does all the SQLite work for the pantry table.
    let pantryStore = PantryStore()

    /// Table listing the pantry items.
    @IBOutlet var myTableView : UITableView!

    /// Summary under the table, e.g. "6 items · Sorted by expiry date".
    @IBOutlet var lblSummary : UILabel!

    // MARK: - View Lifecycle

    /// Runs once when the screen is first created.
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    /// Runs every time the Pantry tab comes on screen.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Tab screens stay in memory, so viewDidLoad only runs once.
        // Reloading here means new items always show up.
        refreshPantry()
    }

    /// Reloads items from SQLite, then redraws the table and the summary.
    func refreshPantry()
    {
        pantryStore.readPantryFromDatabase()
        myTableView.reloadData()
        updateSummary()
    }

    /// Updates the item count line under the table.
    func updateSummary()
    {
        let count = mainDelegate.pantryItems.count
        // "1 items" looks broken, so pick the right word.
        let word = count == 1 ? "item" : "items"
        lblSummary.text = "\(count) \(word) · Sorted by expiry date"
    }

    /// Where Add Pantry Item returns to when the user taps Cancel or Save.
    @IBAction func unwindToPantryViewController(sender : UIStoryboardSegue)
    {
        // A sheet closing doesn't trigger viewWillAppear on this screen,
        // so reload here to show the item that was just saved.
        refreshPantry()
    }

    // MARK: - Table Methods

    /// Number of rows: one per pantry item.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return mainDelegate.pantryItems.count
    }

    /// Row height, taken from the Figma design (77 pt).
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 77
    }

    /// Fills each cell with one pantry item.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let tableCell = tableView.dequeueReusableCell(withIdentifier: "pantrycell") as? PantryCell ?? PantryCell(style: .default, reuseIdentifier: "pantrycell")

        let item = mainDelegate.pantryItems[indexPath.row] as! PantryItem

        tableCell.lblName.text = item.name
        tableCell.lblExpiry.text = item.expiryDisplayText()
        tableCell.lblQuantity.text = item.quantityDisplayText()

        // Red pulls the eye to food that should be used first,
        // which is the main point of this screen.
        tableCell.lblExpiry.textColor = item.isExpiringSoon() ? .systemRed : .secondaryLabel

        // Tapping a row does nothing, so the grey tap flash would be misleading.
        tableCell.selectionStyle = .none

        return tableCell
    }

    /// Swipe left on a row to delete that item.
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let deleteAction = UIContextualAction(style: .destructive, title: "Delete", handler:
        { ac, view, success in
            let item = self.mainDelegate.pantryItems[indexPath.row] as! PantryItem

            // Only remove the row on screen if the database delete worked,
            // so the screen never shows something different from what's saved.
            if self.pantryStore.deletePantryItem(itemID: item.id!) {
                self.mainDelegate.pantryItems.removeObject(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                self.updateSummary()
                success(true)
            } else {
                success(false)
            }
        })

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

