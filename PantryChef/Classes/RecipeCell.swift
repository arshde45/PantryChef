//
//  RecipeCell.swift
//  PantryChef
//
//  Created by Abhishek Abhishek on 2026-12-10.
//

import UIKit

class RecipeCell: UITableViewCell {

    /// Recipe name, e.g. "Pasta".
    @IBOutlet var lblName : UILabel!

    /// Category and prep time, e.g. "Lunch · 15 min".
    @IBOutlet var lblDetail : UILabel!

    /// Called when the cell loads from the storyboard. The storyboard does
    /// all the styling, so nothing extra is needed here.
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}
