//
//  RecipeDetailViewController.swift
//  PantryChef
//
//  Author: Abhishek Chauhan
//  Description: Recipe detail with photo, ingredients, numbered steps, source link, Add Missing to Shopping List and Read Aloud.
//

import UIKit
import AVFoundation

class RecipeDetailViewController: UIViewController, AVSpeechSynthesizerDelegate {

    // MARK: - Fields

    /// Shared app delegate. Holds the ID of the recipe that was tapped.
    let mainDelegate = UIApplication.shared.delegate as! AppDelegate

    /// Finds the recipe by its ID.
    let recipeStore = RecipeStore()
    
    /// Reads this recipe's ingredients (Savleen's class).
    let ingredientStore = IngredientStore()
    
    /// Reads the pantry so we can tell which ingredients the user already has.
    let pantryStore = PantryStore()

    /// The recipe being shown.
    var recipe : Recipe?

    /// Scrolls the whole screen, because long recipes don't fit on one page.
    @IBOutlet var myScrollView : UIScrollView!

    /// Holds every piece of the screen, top to bottom.
    let contentStack = UIStackView()

    /// Recipe photo, or a grey placeholder when there is none.
    let imgRecipe = UIImageView()

    /// Recipe name in large bold text.
    let lblTitle = UILabel()

    /// Info line, e.g. "Lunch · 2 servings · 15 min prep time".
    let lblMeta = UILabel()

    /// Ingredient rows (name on the left, amount on the right).
    let stkIngredients = UIStackView()

    /// Numbered step rows.
    let stkSteps = UIStackView()

    /// Opens the original recipe web page.
    let btnViewSource = UIButton(type: .system)

    /// Adds ingredients the pantry is missing to the shopping list.
    let btnAddMissing = UIButton(type: .system)
    
    /// Reads the recipe out loud (iOS text-to-speech, not covered in class).
    let speechSynthesizer = AVSpeechSynthesizer()

    // MARK: - View Lifecycle

    /// Builds the layout once when the screen is created.
    override func viewDidLoad() {
        super.viewDidLoad()
        // A big title would repeat the recipe name shown below it.
        navigationItem.largeTitleDisplayMode = .never
        buildLayout()
        // Lets this class hear when speaking finishes, to reset the button.
        speechSynthesizer.delegate = self
        updateSpeakButton(isSpeaking: false)
    }

    /// Stops reading when the user leaves the screen.
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Talking about a recipe that is no longer on screen would be confusing.
        speechSynthesizer.stopSpeaking(at: .immediate)
    }
    
    /// Fills the screen with the selected recipe every time it appears.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Look the recipe up fresh, in case the list was reloaded meanwhile.
        recipe = recipeStore.findRecipe(recipeID: mainDelegate.selectedRecipeID)
        showRecipe()
    }

    // MARK: - Layout

    /// Creates the stack of views inside the scroll view.
    func buildLayout()
    {
        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        myScrollView.addSubview(contentStack)

        // Pinning to the content guide lets it scroll up and down; the width
        // rule stops it scrolling sideways. 20 pt sides match the rest of the app.
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: myScrollView.contentLayoutGuide.topAnchor, constant: 8),
            contentStack.bottomAnchor.constraint(equalTo: myScrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            contentStack.leadingAnchor.constraint(equalTo: myScrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: myScrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: myScrollView.frameLayoutGuide.widthAnchor, constant: -40)
        ])

        // Photo box
        imgRecipe.backgroundColor = .secondarySystemBackground
        imgRecipe.layer.cornerRadius = 12
        imgRecipe.clipsToBounds = true
        imgRecipe.heightAnchor.constraint(equalToConstant: 180).isActive = true

        // Title and info line
        lblTitle.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        lblTitle.numberOfLines = 0
        lblMeta.font = UIFont.systemFont(ofSize: 13)
        lblMeta.textColor = .secondaryLabel
        lblMeta.numberOfLines = 0

        // Lists
        stkIngredients.axis = .vertical
        stkIngredients.spacing = 8
        stkSteps.axis = .vertical
        stkSteps.spacing = 10

        // Buttons
        var sourceConfig = UIButton.Configuration.gray()
        sourceConfig.title = "View Source"
        btnViewSource.configuration = sourceConfig
        btnViewSource.heightAnchor.constraint(equalToConstant: 50).isActive = true
        btnViewSource.addTarget(self, action: #selector(viewSource), for: .primaryActionTriggered)

        var missingConfig = UIButton.Configuration.filled()
        missingConfig.title = "Add Missing to Shopping List"
        btnAddMissing.configuration = missingConfig
        btnAddMissing.heightAnchor.constraint(equalToConstant: 50).isActive = true
        btnAddMissing.addTarget(self, action: #selector(addMissing), for: .primaryActionTriggered)

        // Top-to-bottom order, matching the Figma design.
        contentStack.addArrangedSubview(imgRecipe)
        contentStack.addArrangedSubview(lblTitle)
        contentStack.addArrangedSubview(lblMeta)
        contentStack.addArrangedSubview(makeHeader(text: "Ingredients"))
        contentStack.addArrangedSubview(stkIngredients)
        contentStack.addArrangedSubview(makeHeader(text: "Steps"))
        contentStack.addArrangedSubview(stkSteps)
        contentStack.addArrangedSubview(btnViewSource)
        contentStack.addArrangedSubview(btnAddMissing)

        // Extra space so the sections read as separate blocks.
        contentStack.setCustomSpacing(4, after: lblTitle)
        contentStack.setCustomSpacing(24, after: lblMeta)
        contentStack.setCustomSpacing(24, after: stkIngredients)
        contentStack.setCustomSpacing(24, after: stkSteps)
    }

    
    
    /// Makes a bold section heading such as "Ingredients".
    func makeHeader(text : String) -> UILabel
    {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        return label
    }

    /// Makes one ingredient row: name on the left, amount on the right.
    func makeIngredientRow(name : String, amount : String) -> UIView
    {
        let lblName = UILabel()
        lblName.text = name
        lblName.font = UIFont.systemFont(ofSize: 15)

        let lblAmount = UILabel()
        lblAmount.text = amount
        lblAmount.font = UIFont.systemFont(ofSize: 15)
        lblAmount.textColor = .secondaryLabel
        lblAmount.textAlignment = .right

        let row = UIStackView(arrangedSubviews: [lblName, lblAmount])
        row.axis = .horizontal
        row.distribution = .fill
        return row
    }

    /// Makes one numbered step row: green number, then wrapped text.
    func makeStepRow(number : Int, text : String) -> UIView
    {
        let lblNumber = UILabel()
        lblNumber.text = "\(number)."
        lblNumber.font = UIFont.boldSystemFont(ofSize: 15)
        lblNumber.textColor = UIColor(named: "AccentColor") ?? .systemGreen
        // Keeps the number column narrow so the text gets the space.
        lblNumber.setContentHuggingPriority(.required, for: .horizontal)
        // Never let long step text squeeze the number out of view.
        lblNumber.setContentCompressionResistancePriority(.required, for: .horizontal)

        let lblStep = UILabel()
        lblStep.text = text
        lblStep.font = UIFont.systemFont(ofSize: 15)
        lblStep.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [lblNumber, lblStep])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .top
        return row
    }

    /// Removes every row from a stack, so a reload doesn't add duplicates.
    func clearRows(stack : UIStackView)
    {
        for row in stack.arrangedSubviews {
            stack.removeArrangedSubview(row)
            row.removeFromSuperview()
        }
    }

    // MARK: - Showing the Recipe

    /// Puts the selected recipe's details on screen.
    func showRecipe()
    {
        guard let recipe = recipe else {
            lblTitle.text = "Recipe not found"
            return
        }

        lblTitle.text = recipe.name
        lblMeta.text = recipe.metadataText()
        showPhoto(recipeID: recipe.id ?? 0)
        showIngredients()

        clearRows(stack: stkSteps)
        let steps = recipe.stepsArray()
        for i in 0..<steps.count {
            stkSteps.addArrangedSubview(makeStepRow(number: i + 1, text: steps[i] as! String))
        }

        // No link means nothing to open.
        btnViewSource.isEnabled = !(recipe.sourceURL ?? "").isEmpty
    }

    /// Shows the saved photo if Add Recipe stored one, otherwise a placeholder icon.
    func showPhoto(recipeID : Int)
    {
        let documentsDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
        let photoPath = documentsDir.appending("/recipe_\(recipeID).jpg")

        if let photo = UIImage(contentsOfFile: photoPath) {
            imgRecipe.image = photo
            imgRecipe.contentMode = .scaleAspectFill
        } else {
            imgRecipe.image = UIImage(systemName: "photo")
            imgRecipe.tintColor = .tertiaryLabel
            // A small centred icon looks like a placeholder, not a stretched picture.
            imgRecipe.contentMode = .center
        }
    }
    /// Lists the recipe's ingredients, name on the left and amount on the right.
    func showIngredients()
    {
        clearRows(stack: stkIngredients)

        let ingredients = ingredientStore.readIngredients(recipeID: recipe?.id ?? 0)

        // A recipe saved without ingredients should say so, not show a blank gap.
        if ingredients.count == 0 {
            let lblEmpty = UILabel()
            lblEmpty.text = "No ingredients saved for this recipe."
            lblEmpty.font = UIFont.systemFont(ofSize: 15)
            lblEmpty.textColor = .secondaryLabel
            stkIngredients.addArrangedSubview(lblEmpty)
            return
        }

        for item in ingredients {
            let ingredient = item as! Ingredient
            stkIngredients.addArrangedSubview(makeIngredientRow(name: ingredient.name ?? "", amount: ingredient.amount ?? ""))
        }
    }

    // MARK: - Buttons

    /// Opens the original recipe page in the web view.
    @objc func viewSource()
    {
        performSegue(withIdentifier: "DetailSegueToSource", sender: self)
    }

    /// Returns the ingredients of this recipe that are not in the pantry.
    func findMissingIngredients() -> NSMutableArray
    {
        let missing = NSMutableArray()
        // Re-read the pantry so items just added on the Pantry tab are counted.
        pantryStore.readPantryFromDatabase()
        let ingredients = ingredientStore.readIngredients(recipeID: recipe?.id ?? 0)
        for item in ingredients {
            let ingredient = item as! Ingredient
            let ingName = (ingredient.name ?? "").lowercased()
            var found = false
            for p in mainDelegate.pantryItems {
                let pantryName = ((p as! PantryItem).name ?? "").lowercased()
                // Loose match so "Chicken" in the pantry covers "chicken breast".
                if !pantryName.isEmpty && (ingName.contains(pantryName) || pantryName.contains(ingName)) {
                    found = true
                    break
                }
            }
            if !found { missing.add(ingredient) }
        }
        return missing
    }

    /// Finds ingredients not in the pantry and adds them to Paviter's Shopping List.
    @objc func addMissing()
    {
        let missing = findMissingIngredients()
        // Nothing missing means the user can cook right away.
        if missing.count == 0 {
            showAlert(title: "All set", message: "You have everything for this recipe.")
            return
        }
        // Build a readable list of names for the alert.
        var names: [String] = []
        for item in missing {
            names.append((item as! Ingredient).name ?? "")
        }
        // Add each missing item to the Shopping List, skipping ones already on it.
        let shoppingStore = ShoppingStore()
        var added = 0
        for item in missing {
            let ing = item as! Ingredient
            // Skip duplicates so tapping twice doesn't add everything again.
            if shoppingStore.itemExists(name: ing.name ?? "") { continue }
            let newItem = ShoppingItem()
            newItem.initWithData(theRow: 0, theName: ing.name ?? "", theQuantity: ing.amount ?? "", theChecked: false)
            if shoppingStore.insertShoppingItem(item: newItem) { added += 1 }
        }
        // Tell the user what happened, including when everything was already on the list.
        if added == 0 {
            showAlert(title: "Already on your list", message: names.joined(separator: "\n"))
        } else {
            showAlert(title: "Added \(added) to Shopping List", message: names.joined(separator: "\n"))
        }
    }

    /// Shows a simple alert with an OK button.
    func showAlert(title : String, message : String)
    {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
        present(alertController, animated: true)
    }
    
    // MARK: - Read Aloud

    /// Shows a speaker icon, or a stop icon while reading.
    func updateSpeakButton(isSpeaking : Bool)
    {
        let iconName = isSpeaking ? "stop.circle" : "speaker.wave.2"
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: iconName), style: .plain, target: self, action: #selector(readAloud))
    }

    /// Starts reading the recipe out loud, or stops if it is already reading.
    @objc func readAloud()
    {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
            updateSpeakButton(isSpeaking: false)
            return
        }

        guard let recipe = recipe else {
            return
        }

        // Build one script: the name, then each step with its number, so the
        // listener knows where they are without looking at the screen.
        var script = "\(recipe.name ?? ""). "
        let steps = recipe.stepsArray()
        for i in 0..<steps.count {
            script += "Step \(i + 1). \(steps[i] as! String) "
        }

        // Playback mode makes the voice audible even when the silent switch is on.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)

        let utterance = AVSpeechUtterance(string: script)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate

        speechSynthesizer.speak(utterance)
        updateSpeakButton(isSpeaking: true)
    }

    /// Called by the synthesizer when it reaches the end of the recipe.
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        // The synthesizer reports from a background thread; buttons must change on the main one.
        Task { @MainActor in
            self.updateSpeakButton(isSpeaking: false)
        }
    }

    // MARK: - Navigation

    /// Gives the web view the recipe's own link before it opens.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "DetailSegueToSource" {
            let webScreen = segue.destination as! WebViewController
            webScreen.urlString = recipe?.sourceURL ?? "https://www.allrecipes.com"
            webScreen.title = "Source"
        }
    }
}
