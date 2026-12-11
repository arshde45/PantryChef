
//
//  MatchCell.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Custom table view cell for displaying
//  recipe matching results.
//

import UIKit

/// Displays the matching information for one recipe.
class MatchCell: UITableViewCell {

    /// Displays the name of the recipe.
    @IBOutlet var lblName : UILabel!

    /// Displays the recipe category and preparation time.
    @IBOutlet var lblDetail : UILabel!

    /// Displays the ingredient matching percentage.
    @IBOutlet var lblPercent : UILabel!

    /// Displays missing ingredients or full availability.
    @IBOutlet var lblAvailability : UILabel!

    /// Sets up the appearance of the cell when it loads.
    override func awakeFromNib()
    {
        super.awakeFromNib()

        // Make the percentage stand out from the recipe details.
        lblPercent.layer.cornerRadius = 8
        lblPercent.clipsToBounds = true

        lblPercent.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
        lblPercent.textColor = UIColor.systemGreen
    }
}
