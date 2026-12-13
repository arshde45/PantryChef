//
//  ShoppingListViewController.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Shopping List tab. Add items, tap to check them off, swipe to delete and clear checked items.
//

import UIKit

class ShoppingListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {

    let mainDelegate = UIApplication.shared.delegate as! AppDelegate
    let shoppingStore = ShoppingStore()

    @IBOutlet var tbItem : UITextField!
    @IBOutlet var tbQuantity : UITextField!
    @IBOutlet var btnAdd : UIButton!
    @IBOutlet var myTableView : UITableView!
    @IBOutlet var lblCount : UILabel!
    @IBOutlet var btnClear : UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        myTableView.dataSource = self
        myTableView.delegate = self
        myTableView.separatorInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        myTableView.keyboardDismissMode = .onDrag

        tbItem.delegate = self
        tbQuantity.delegate = self
        styleTextField(tbItem)
        styleTextField(tbQuantity)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshShopping()
    }

    func styleTextField(_ textField: UITextField)
    {
        textField.borderStyle = .none
        textField.backgroundColor = UIColor.systemGray6
        textField.layer.cornerRadius = 10
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        textField.leftViewMode = .always
    }

    func refreshShopping()
    {
        shoppingStore.readShoppingFromDatabase()
        UIView.transition(with: myTableView, duration: 0.25, options: .transitionCrossDissolve, animations: {
            self.myTableView.reloadData()
        }, completion: nil)
        updateCount()
    }

    func updateCount()
    {
        var checkedCount = 0
        for case let item as ShoppingItem in mainDelegate.shoppingItems {
            if item.checked {
                checkedCount += 1
            }
        }
        let leftCount = mainDelegate.shoppingItems.count - checkedCount
        let word = leftCount == 1 ? "item" : "items"
        lblCount.text = "\(leftCount) \(word) left · \(checkedCount) checked"
        btnClear.isEnabled = checkedCount > 0
    }

    func showAlert(title: String, message: String)
    {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true)
    }

    @IBAction func addItem(sender: Any)
    {
        let name = (tbItem.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let quantity = (tbQuantity.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if name.isEmpty {
            showAlert(title: "Missing item", message: "Type an item name first.")
            return
        }

        if shoppingStore.itemExists(name: name) {
            showAlert(title: "Already on your list", message: "\(name) is already on your shopping list.")
            return
        }

        let item : ShoppingItem = ShoppingItem.init()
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

    @IBAction func clearChecked(sender: Any)
    {
        if shoppingStore.clearCheckedItems() {
            refreshShopping()
        } else {
            showAlert(title: "Error", message: "Could not clear checked items.")
        }
    }

    @IBAction func unwindToShoppingListViewController(sender: UIStoryboardSegue)
    {
        refreshShopping()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == tbItem {
            tbQuantity.becomeFirstResponder()
        } else {
            addItem(sender: textField)
        }
        return true
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return mainDelegate.shoppingItems.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let tableCell = tableView.dequeueReusableCell(withIdentifier: "shoppingcell") as! ShoppingCell
        let item = mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
        tableCell.setItem(item)
        tableCell.selectionStyle = .none
        return tableCell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
        let newValue = !item.checked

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
        cell.imgCheck.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.35, delay: 0, usingSpringWithDamping: 0.45, initialSpringVelocity: 0.8, options: [], animations: {
            cell.imgCheck.transform = .identity
        }, completion: { _ in
            self.refreshShopping()
        })
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete", handler: { ac, view, success in
            let item = self.mainDelegate.shoppingItems[indexPath.row] as! ShoppingItem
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
