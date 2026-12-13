//
//  ShoppingCell.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Custom table cell for the Shopping List showing a checkbox, the item name and its quantity.
//

import UIKit

class ShoppingCell: UITableViewCell {

    @IBOutlet var lblName : UILabel!
    @IBOutlet var lblQuantity : UILabel!
    @IBOutlet var imgCheck : UIImageView!

    func setItem(_ item: ShoppingItem)
    {
        let name = item.name ?? ""
        let green = UIColor(named: "AccentColor") ?? UIColor.systemGreen

        if item.checked {
            imgCheck.image = UIImage(systemName: "checkmark.square.fill")
            imgCheck.tintColor = green
            lblName.attributedText = NSAttributedString(string: name, attributes: [
                .strikethroughStyle: NSUnderlineStyle.single.rawValue,
                .foregroundColor: UIColor.secondaryLabel
            ])
        } else {
            imgCheck.image = UIImage(systemName: "square")
            imgCheck.tintColor = UIColor.systemGray3
            lblName.attributedText = NSAttributedString(string: name, attributes: [
                .foregroundColor: UIColor.label
            ])
        }

        lblQuantity.text = item.quantity
    }
}
