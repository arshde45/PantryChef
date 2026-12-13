//
//  ShoppingListViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Shopping List tab. Add items, tap to check them off, swipe to delete and clear checked items.
//

import UIKit

class ShoppingListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {

    // MARK: - Fields

    /// Shared app delegate, where the shopping list lives.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Does all the SQLite work for the shopping table.
    let shoppingStore = ShoppingStore()

    /// Text field for the new item's name.
    @IBOutlet var tbItem : UITextField!

    /// Narrow text field for the new item's quantity.
    @IBOutlet var tbQuantity : UITextField!

    /// Green Add button next to the text fields.
    @IBOutlet var btnAdd : UIButton!

    /// Table listing the shopping items.
    @IBOutlet var myTableView : UITableView!

    /// Summary line, e.g. "3 items left · 2 checked".
    @IBOutlet var lblCount : UILabel!

    /// Button that removes every checked item.
    @IBOutlet var btnClear : UIButton!

    // MARK: - View Lifecycle

    /// Runs once when the screen is created. Hooks up the table and text fields.
    override func viewDidLoad() {
        super.viewDidLoad()

        myTableView.dataSource = self
        myTableView.delegate = self
        // Matches the 20 pt side margins in the Figma design.
        myTableView.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        // Scrolling the list hides the keyboard.
        myTableView.keyboardDismissMode = .onDrag

        tbItem.delegate = self
        tbQuantity.delegate = self
        styleTextField(tbItem)
        styleTextField(tbQuantity)
    }

    /// Runs every time the Shopping tab comes on screen.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Other screens (Recipe Detail) can add items, so reload every time.
        refreshShopping()
    }

    // MARK: - Helpers

    /// Gives a text field the gray rounded look from the Figma design.
    func styleTextField(_ textField: UITextField)
    {
        textField.borderStyle = .none
        textField.backgroundColor = UIColor.systemGray6
        textField.layer.cornerRadius = 10
        // An empty left view adds padding so the text doesn't touch the edge.
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        textField.leftViewMode = .always
    }

    /// Re-reads the list from SQLite, redraws the table and updates the count.
    func refreshShopping()
    {
        shoppingStore.readShoppingFromDatabase()
        // A quick cross-fade makes items moving to the bottom look smooth.
        UIView.transition(with: myTableView, duration: 0.25, options: .transitionCrossDissolve, animations: {
            self.myTableView.reloadData()
        }, completion: nil)
        updateCount()
    }

    /// Updates the "items left · checked" line and turns Clear Checked on or off.
    func updateCount()
    {
        var checkedCount = 0
        for case let item as ShoppingItem in mainDelegate.shoppingItems {
            if item.checked {
                checkedCount += 1
            }
        }
        let leftCount = mainDelegate.shoppingItems.count - checkedCount
        // "1 items" looks broken, so pick the right word.
        let word = leftCount == 1 ? "item" : "items"
        lblCount.text = "\(leftCount) \(word) left · \(checkedCount) checked"
        // Nothing to clear means the button should look disabled.
        btnClear.isEnabled = checkedCount > 0
    }

    /// Shows a simple alert with an OK button.
    func showAlert(title: String, message: String)
    {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }

    // MARK: - Actions

    /// Add button: checks the input, then saves the new item.
    @IBAction func addItem(sender: Any)
    {
        // Trimming stops "  " or "milk " from being saved as different items.
        let name = (tbItem.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let quantity = (tbQuantity.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if name.isEmpty {
            showAlert(title: "Missing item", message: "Type an item name first.")
            return
        }

        // Avoids having the same item on the list twice.
        if shoppingStore.itemExists(name: name) {
            showAlert(title: "Already on your list", message: "\(name) is already on your shopping list.")
            return
        }

        let item : ShoppingItem = ShoppingItem.init()
        // ID 0 is a placeholder; SQLite picks the real ID on insert.
        item.initWithData(theRow: 0, theName: name, theQuantity: quantity, theChecked: false)

        if shoppingStore.insertShoppingItem(item: item) {
            tbItem.text = ""
            tbQuantity.text = ""
            view.endEditing(true)
            refreshShopping()
        } else {
            showAlert(title: "Error", message: "Could not save the item.")
        }
    }

    /// Clear Checked button: deletes every checked item.
    @IBAction func clearChecked(sender: Any)
    {
        if shoppingStore.clearCheckedItems() {
            refreshShopping()
        } else {
            showAlert(title: "Error", message: "Could not clear checked items.")
        }
    }

    /// Where other screens return to with an unwind segue.
    @IBAction func unwindToShoppingListViewController(sender: UIStoryboardSegue)
    {
        refreshShopping()
    }

    // MARK: - Text Field Methods

    /// Return key: moves from item to quantity, then adds the item.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == tbItem {
            tbQuantity.becomeFirstResponder()
        } else {
            addItem(sender: textField)
        }
        return true
    }

    // MARK: - Table Methods

    /// Number of rows: one per shopping item.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return mainDelegate.shoppingItems.count
    }

    /// Row height, taken from the Figma design.
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }

    /// Fills each cell with one shopping item.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let tableCell = tableView.dequeueReusableCell(withIdentifier: "shoppingcell") as! ShoppingCell
        let item = mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
        tableCell.setItem(item)
        // The checkbox animation is the feedback, so the gray tap flash isn't needed.
        tableCell.selectionStyle = .none
        return tableCell
    }

    /// Tap a row to check or uncheck it, with a bounce on the checkbox.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
        let newValue = !item.checked

        // Save first, so the screen never shows something the database doesn't have.
        if !shoppingStore.updateChecked(itemID: item.id!, checked: newValue) {
            showAlert(title: "Error", message: "Could not update the item.")
            return
        }
        item.checked = newValue

        guard let cell = tableView.cellForRow(at: indexPath) as? ShoppingCell else {
            refreshShopping()
            return
        }

        cell.setItem(item)
        // Shrink the checkbox, then spring it back to full size.
        cell.imgCheck.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.45, initialSpringVelocity: 0.8, options: [], animations: {
            cell.imgCheck.transform = .identity
        }, completion: { _ in
            // Reload after the bounce so the item then moves to its sorted place.
            self.refreshShopping()
        })
    }

    /// Swipe left on a row to delete that item.
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete", handler: { ac, view, success in
            let item = self.mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
            // Only remove the row on screen if the database delete worked.
            if self.shoppingStore.deleteShoppingItem(itemID: item.id!) {
                self.mainDelegate.shoppingItems.removeObject(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                self.updateCount()
                success(true)
            } else {
                success(false)
            }
        })
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}
