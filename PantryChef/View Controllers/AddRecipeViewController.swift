
//
//  AddRecipeViewController.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Allows the user to create a recipe,
//  enter ingredients and cooking steps, and add a photo.
//

import UIKit

/// Manages the form used to add a new recipe.
class AddRecipeViewController: UIViewController {

    // MARK: - Outlets

    /// Text field for entering the recipe name.
    @IBOutlet var tbName : UITextField!

    /// Text view for entering ingredients, one per line.
    @IBOutlet var tvIngredients : UITextView!

    /// Text view for entering cooking steps.
    @IBOutlet var tvSteps : UITextView!

    /// Allows the user to select a recipe category.
    @IBOutlet var segCategory : UISegmentedControl!

    /// Allows the user to select the number of servings.
    @IBOutlet var sldServings : UISlider!

    /// Displays the selected number of servings.
    @IBOutlet var lblServings : UILabel!

    /// Allows the user to select the preparation time.
    @IBOutlet var pkrPrepTime : UIPickerView!

    /// Displays the selected recipe photo.
    @IBOutlet var imgRecipePhoto : UIImageView!

    // MARK: - View Lifecycle

    /// Configures the screen when it first loads.
    override func viewDidLoad()
    {
        super.viewDidLoad()

        // Use a smaller title to leave more space for the form.
        navigationItem.title = "Add Recipe"
        navigationItem.largeTitleDisplayMode = .never
    }
}
