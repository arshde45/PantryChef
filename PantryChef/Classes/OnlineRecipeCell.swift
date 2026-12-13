//
//  OnlineRecipeCell.swift
//  PantryChef
//
//  Author: Paviter Singh
//  Description: Table cell for one TheMealDB result, with a photo, the meal name and its category and cuisine.
//

import UIKit

class OnlineRecipeCell: UITableViewCell {

    /// Meal photo on the left of the row.
    @IBOutlet var imgThumb : UIImageView!

    /// Meal name.
    @IBOutlet var lblName : UILabel!

    /// Category and cuisine, e.g. "Chicken · Japanese".
    @IBOutlet var lblSubtitle : UILabel!

    /// Photo link this cell is currently showing, used to ignore late downloads.
    var imageLink : String = ""

    /// Rounds the photo corners once when the cell loads.
    override func awakeFromNib() {
        super.awakeFromNib()
        imgThumb.layer.cornerRadius = 10
        imgThumb.clipsToBounds = true
        imgThumb.contentMode = .scaleAspectFill
    }

    /// Fills the cell from one OnlineRecipe and downloads its photo.
    func setRecipe(_ recipe: OnlineRecipe)
    {
        lblName.text = recipe.name
        lblSubtitle.text = recipe.subtitleText()

        // Placeholder shows right away while the real photo downloads.
        imgThumb.image = UIImage(systemName: "photo")
        imgThumb.tintColor = UIColor.systemGray3

        let link = recipe.thumbnailURL ?? ""
        imageLink = link

        guard let url = URL(string: link) else {
            return
        }

        Task {
            if let result = try? await URLSession.shared.data(from: url), let image = UIImage(data: result.0) {
                // Cells are reused while scrolling, so only show the photo if this cell still wants it.
                if self.imageLink == link {
                    self.imgThumb.image = image
                }
            }
        }
    }
}
