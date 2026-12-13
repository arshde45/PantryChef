
//
//  AddRecipeViewController.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Allows the user to create a recipe,
//  enter ingredients and cooking steps, and add a photo.
//

import UIKit
import PhotosUI

/// Manages the form used to add a new recipe.

class AddRecipeViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate, UITextFieldDelegate, UITextViewDelegate, PHPickerViewControllerDelegate {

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

    // MARK: - Fields

    /// Available preparation times in minutes.
    let prepTimes : [Int] = [
        5, 10, 15, 20, 25, 30,
        35, 40, 45, 50, 55, 60,
        65, 70, 75, 80, 85, 90,
        95, 100, 105, 110, 115, 120
    ]

    /// Stores the selected preparation time.
    var selectedPrepTime : Int = 15
    
    /// Stores the photo selected by the user.
    var selectedPhoto : UIImage?

    /// Prevents saving before the selected photo finishes loading.
    var isLoadingPhoto : Bool = false
    
    /// Displays an example of how to enter ingredients.
    let lblIngredientsHint = UILabel()

    /// Displays an example of how to enter cooking steps.
    let lblStepsHint = UILabel()

    // MARK: - View Lifecycle

    /// Configures the screen when it first loads.
    override func viewDidLoad()
    {
        super.viewDidLoad()

        navigationItem.title = "Add Recipe"
        navigationItem.largeTitleDisplayMode = .never

        pkrPrepTime.dataSource = self
        pkrPrepTime.delegate = self
        tbName.delegate = self

        // Provide default values so the form is ready to use.
        pkrPrepTime.selectRow(2, inComponent: 0, animated: false)
        segCategory.selectedSegmentIndex = 1
        sldServings.value = 4
        lblServings.text = "Servings: 4"

        // Keep the input fields consistent with the app design.
        tbName.layer.cornerRadius = 10
        tbName.clipsToBounds = true

        tvIngredients.layer.cornerRadius = 10
        tvIngredients.clipsToBounds = true

        tvSteps.layer.cornerRadius = 10
        tvSteps.clipsToBounds = true

        imgRecipePhoto.layer.cornerRadius = 10
        imgRecipePhoto.clipsToBounds = true
        
        
        // Provide examples so users know how to complete the form.
        tbName.placeholder = "e.g. Tomato Soup"

        tvIngredients.delegate = self
        tvSteps.delegate = self

        setupPlaceholder(
            label: lblIngredientsHint,
            textView: tvIngredients,
            message: "One ingredient per line:\n4 tomatoes\n1 onion\n500 ml vegetable stock"
        )

        setupPlaceholder(
            label: lblStepsHint,
            textView: tvSteps,
            message: "One cooking step per line:\nChop tomatoes and onion.\nAdd stock and simmer."
        )

    }

    // MARK: - Picker Methods

    /// Returns the number of columns in the picker.
    func numberOfComponents(in pickerView: UIPickerView) -> Int
    {
        return 1
    }

    /// Returns the number of available preparation times.
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int
    {
        return prepTimes.count
    }

    /// Displays the preparation time for each picker row.
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String?
    {
        return "\(prepTimes[row]) minutes"
    }

    /// Stores the preparation time selected by the user.
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int)
    {
        selectedPrepTime = prepTimes[row]
    }

    // MARK: - Actions

    /// Updates the number of servings when the slider moves.
    @IBAction func servingsChanged(_ sender: UISlider)
    {
        // Servings must be whole numbers.
        let servings = Int(sender.value.rounded())

        sender.value = Float(servings)
        lblServings.text = "Servings: \(servings)"
    }

    // MARK: - Keyboard

    /// Dismisses the keyboard when Return is pressed.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
    
    
    // MARK: - Database Fields

    /// Used to save new recipes to SQLite.
    let recipeStore = RecipeStore()

    /// Used to save the ingredients of a recipe.
    let ingredientStore = IngredientStore()

    /// Prevents duplicate saves if database recovery fails.
    var saveBlocked : Bool = false

    // MARK: - Saving

    /// Validates the form and saves the recipe and its ingredients.
    @IBAction func saveRecipe(_ sender: Any)
    {
        view.endEditing(true)
        
        // Wait until the selected photo is ready before saving.
        if isLoadingPhoto {
            showAlert(title: "Photo Loading",
                      message: "Please try saving again when the photo has loaded.")
            return
        }

        if saveBlocked {
            showAlert(title: "Save Error",
                      message: "Please close this form before trying again.")
            return
        }

        let name = (tbName.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let steps = tvSteps.text.trimmingCharacters(in: .whitespacesAndNewlines)

        if name.isEmpty {
            showAlert(title: "Missing Name",
                      message: "Please enter a recipe name.")
            return
        }

        let lines = tvIngredients.text.components(separatedBy: "\n")

        var ingredients : [Ingredient] = []

        // Validate every ingredient before writing anything to SQLite.
        for line in lines {

            let cleaned = line.trimmingCharacters(in: .whitespacesAndNewlines)

            if !cleaned.isEmpty {

                if let ingredient = parseIngredient(line: cleaned) {
                    ingredients.append(ingredient)
                } else {
                    showAlert(title: "Invalid Ingredient",
                              message: "Please enter an ingredient name for: \(cleaned)")
                    return
                }
            }
        }

        if ingredients.isEmpty {
            showAlert(title: "Missing Ingredients",
                      message: "Please enter at least one ingredient.")
            return
        }

        let category = segCategory.titleForSegment(at: segCategory.selectedSegmentIndex) ?? "Lunch"
        let servings = Int(sldServings.value.rounded())

        let recipe = Recipe.init()

        recipe.initWithData(
            theRow: 0,
            theName: name,
            theCategory: category,
            thePrepTime: selectedPrepTime,
            theServings: servings,
            theSteps: steps,
            theSourceURL: ""
        )

        // The recipe must be saved first because its ID
        // is needed to connect the ingredients to it.
        let newID = recipeStore.insertRecipe(recipe: recipe)

        if newID == -1 {
            showAlert(title: "Save Error",
                      message: "The recipe could not be saved.")
            return
        }

        for ingredient in ingredients {

            ingredient.recipeID = newID

            if !ingredientStore.insertIngredient(ingredient: ingredient) {

                // Remove an incomplete recipe if an ingredient fails to save.
                let removed = ingredientStore.deleteRecipeRecords(recipeID: newID)

                if removed {
                    showAlert(title: "Save Error",
                              message: "The recipe could not be saved. Please try again.")
                } else {
                    saveBlocked = true
                    showAlert(title: "Save Error",
                              message: "The recipe may be incomplete. Please close this form.")
                }

                return
            }
        }

        
        // Save the photo only after the recipe and ingredients
        // have been successfully inserted into the database.
        if !saveRecipePhoto(recipeID: newID) {

            let removed = ingredientStore.deleteRecipeRecords(recipeID: newID)

            if removed {
                showAlert(title: "Photo Error",
                          message: "The recipe photo could not be saved. Please try again.")
            } else {
                saveBlocked = true
                showAlert(title: "Save Error",
                          message: "The recipe may be incomplete. Please close this form.")
            }

            return
        }

        // The recipe list reloads when the unwind segue finishes.
        performSegue(withIdentifier: "AddRecipeSegueToList", sender: self)

    }

    /// Separates the ingredient amount from its name.
    func parseIngredient(line: String) -> Ingredient?
    {
        var words = line.components(separatedBy: .whitespaces)
        words = words.filter { !$0.isEmpty }

        var amount = ""

        let units = [
            "g", "kg", "ml", "l", "pcs", "pc",
            "tbsp", "tsp", "cup", "cups"
        ]

        // Quantities are stored separately so the matching
        // algorithm can compare ingredient names correctly.
        if let first = words.first {

            if Double(first) != nil {

                amount = first
                words.removeFirst()

                if let unit = words.first {

                    if units.contains(unit.lowercased()) {
                        amount += " " + unit
                        words.removeFirst()
                    }
                }
            }
        }

        let name = words.joined(separator: " ")

        if name.isEmpty {
            return nil
        }

        let formattedName = name.prefix(1).uppercased() + String(name.dropFirst())

        let ingredient = Ingredient.init()

        ingredient.initWithData(
            theRow: 0,
            theRecipeID: 0,
            theName: formattedName,
            theAmount: amount
        )

        return ingredient
    }

    // MARK: - Navigation

    /// Returns to the recipe list without saving the form.
    @IBAction func cancelRecipe(_ sender: Any)
    {
        view.endEditing(true)

        performSegue(withIdentifier: "AddRecipeSegueToList", sender: self)
    }

    // MARK: - Alerts

    /// Displays a message when the form cannot be saved.
    func showAlert(title: String, message: String)
    {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))

        present(alert, animated: true)
    }
    
    
    // MARK: - Additional Technology: PhotosUI (PHPicker)

    /// Opens the system photo picker to select a recipe photo.
    @IBAction func addPhoto(_ sender: Any)
    {
        if isLoadingPhoto {
            return
        }

        view.endEditing(true)

        var configuration = PHPickerConfiguration()

        // Only one image is needed for each recipe.
        configuration.filter = .images
        configuration.selectionLimit = 1

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self

        present(picker, animated: true)
    }

    /// Receives the photo selected through PHPicker.
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult])
    {
        // Keep the previous photo if the user cancels.
        guard let result = results.first else {
            picker.dismiss(animated: true)
            return
        }

        isLoadingPhoto = true

        picker.dismiss(animated: true) {

            // Photos are loaded asynchronously because they
            // may take time to become available.
            result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, error in

                let photo = object as? UIImage

                // UIKit components must be updated on the main thread.
                DispatchQueue.main.async {

                    guard let self = self else {
                        return
                    }

                    self.isLoadingPhoto = false

                    if let image = photo {

                        self.selectedPhoto = image
                        self.imgRecipePhoto.image = image
                        self.imgRecipePhoto.contentMode = .scaleAspectFill

                    } else {

                        self.showAlert(
                            title: "Photo Error",
                            message: "The selected photo could not be loaded."
                        )
                    }
                }
            }
        }
    }


    /// Saves the selected recipe photo to the Documents folder.
    func saveRecipePhoto(recipeID: Int) -> Bool
    {
        let documentsDir = NSSearchPathForDirectoriesInDomains(
            .documentDirectory,
            .userDomainMask,
            true
        )[0]

        let photoPath = documentsDir.appending("/recipe_\(recipeID).jpg")

        do {

            // Prevent an old photo from appearing if SQLite
            // reuses the ID of a previously deleted recipe.
            guard let photo = selectedPhoto else {

                if FileManager.default.fileExists(atPath: photoPath) {
                    try FileManager.default.removeItem(atPath: photoPath)
                }

                return true
            }

            guard let photoData = photo.jpegData(compressionQuality: 0.8) else {
                return false
            }

            try photoData.write(
                to: URL(fileURLWithPath: photoPath),
                options: .atomic
            )

            return true

        } catch {

            print("Could not save recipe photo: \(error)")
            return false
        }
    }


    
    // MARK: - Text View Placeholders

    /// Displays example text inside an empty text view.
    func setupPlaceholder(label: UILabel, textView: UITextView, message: String)
    {
        label.text = message
        label.font = textView.font
        label.textColor = .placeholderText
        label.numberOfLines = 0
        label.isUserInteractionEnabled = false
        label.translatesAutoresizingMaskIntoConstraints = false

        // Keep example text separate from the user's input
        // so it is never written to the database.
        textView.addSubview(label)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(
                equalTo: textView.frameLayoutGuide.topAnchor,
                constant: 8
            ),
            label.leadingAnchor.constraint(
                equalTo: textView.frameLayoutGuide.leadingAnchor,
                constant: 5
            ),
            label.trailingAnchor.constraint(
                equalTo: textView.frameLayoutGuide.trailingAnchor,
                constant: -5
            )
        ])

        label.isHidden = !textView.text.isEmpty
    }

    /// Shows or hides the examples when the user changes the text.
    func textViewDidChange(_ textView: UITextView)
    {
        lblIngredientsHint.isHidden = !tvIngredients.text.isEmpty
        lblStepsHint.isHidden = !tvSteps.text.isEmpty
    }


}
