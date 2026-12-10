//
//  PantryCell.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: Custom table cell for the Pantry list. Shows the item
//  name, its expiry date and its quantity, matching the Figma design.
//

import UIKit

class PantryCell: UITableViewCell {

    /// Item name, e.g. "Tomatoes".
    @IBOutlet var lblName : UILabel!

    /// Expiry line under the name. Turns red when the item expires soon.
    @IBOutlet var lblExpiry : UILabel!

    /// Quantity on the right side, e.g. "4 pcs".
    @IBOutlet var lblQuantity : UILabel!

    /// Called when the cell loads from the storyboard. The storyboard does
    /// all the styling, so nothing extra is needed here.
    override func awakeFromNib() {
        super.awakeFromNib()
    }
} 
