//
//  ShoppingCell.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Custom table cell for the Shopping List showing a checkbox, the item name and its quantity.
//

import UIKit

class ShoppingCell: UITableViewCell {

    /// Item name. Gets a gray strikethrough once checked off.
    @IBOutlet var lblName : UILabel!

    /// Quantity on the right side of the row, e.g. "250 g".
    @IBOutlet var lblQuantity : UILabel!

    /// Checkbox image: an empty square, or a green checkmark square when checked.
    @IBOutlet var imgCheck : UIImageView!

    /// Fills the cell from one ShoppingItem and styles it for checked or unchecked.
    func setItem(_ item: ShoppingItem)
    {
        let name = item.name ?? ""
        // Uses the app's AccentColor so the checkbox matches the rest of PantryChef.
        let green = UIColor(named: "AccentColor") ?? UIColor.systemGreen

        if item.checked {
            imgCheck.image = UIImage(systemName: "checkmark.square.fill")
            imgCheck.tintColor = green
            // Strikethrough shows at a glance which items are already in the cart.
            lblName.attributedText = NSAttributedString(string: name, attributes: [
                .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                .foregroundColor: UIColor.secondaryLabel
            ])
        } else {
            imgCheck.image = UIImage(systemName: "square")
            imgCheck.tintColor = UIColor.systemGray3
            // Cells are reused, so the strikethrough must be removed here too.
            lblName.attributedText = NSAttributedString(string: name, attributes: [
                .foregroundColor: UIColor.label
            ])
        }

        lblQuantity.text = item.quantity
    }
}
