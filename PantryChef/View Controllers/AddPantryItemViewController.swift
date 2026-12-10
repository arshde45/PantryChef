//
//  AddPantryItemViewController.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: The Add Pantry Item screen. Lets the user enter an item's
//  name, quantity, unit and expiry date, then saves it to SQLite and
//  returns to the Pantry list.
//
import VisionKit
import UIKit

class AddPantryItemViewController: UIViewController, UITextFieldDelegate, DataScannerViewControllerDelegate {

    // MARK: - Fields

    /// Does the SQLite insert for the new item.
    let pantryStore = PantryStore()

    /// Text box for the item name.
    @IBOutlet var tbName : UITextField!

    /// Slider that picks the quantity.
    @IBOutlet var sldQuantity : UISlider!

    /// Label above the slider, e.g. "Quantity: 4".
    @IBOutlet var lblQuantity : UILabel!

    /// Smallest value, shown under the left end of the slider.
    @IBOutlet var lblMin : UILabel!

    /// Largest value, shown under the right end of the slider.
    @IBOutlet var lblMax : UILabel!

    /// Unit choice: pcs, g, kg or L.
    @IBOutlet var segUnit : UISegmentedControl!

    /// Expiry date picker.
    @IBOutlet var dpExpiry : UIDatePicker!

    /// The units, in the same order as the segments on screen.
    let units : NSArray = ["pcs", "g", "kg", "L"]

    /// The largest quantity that makes sense for each unit. Grams need a
    /// much bigger range than pieces, so one fixed slider range won't do.
    let unitMaxValues : NSDictionary = ["pcs" : 20, "g" : 1000, "kg" : 10, "L" : 10]
    
    /// Turns a scanned barcode number into a product name.
    let productLookup = ProductLookup()

    /// Stops one scan from being handled twice while the camera closes.
    var hasScanned : Bool = false

    // MARK: - View Lifecycle

    /// Sets up the form when the screen first loads.
    override func viewDidLoad() {
        super.viewDidLoad()

        // Lets the Return key close the keyboard (see textFieldShouldReturn).
        tbName.delegate = self

        // Food that has already expired shouldn't be added to the pantry.
        dpExpiry.minimumDate = Date()

        updateSliderRange()
    }

    // MARK: - Form Controls

    /// Called when the user picks a different unit.
    @IBAction func unitChanged(sender : UISegmentedControl)
    {
        updateSliderRange()
    }

    /// Called as the user drags the quantity slider.
    @IBAction func quantityChanged(sender : UISlider)
    {
        updateQuantityLabel()
    }

    /// Fits the slider's range to the chosen unit, using unitMaxValues.
    func updateSliderRange()
    {
        let unit = units[segUnit.selectedSegmentIndex] as! String
        let maxValue = unitMaxValues[unit] as! Int

        sldQuantity.minimumValue = 1
        sldQuantity.maximumValue = Float(maxValue)

        // Switching from g to pcs could leave the thumb past the new end.
        if sldQuantity.value > Float(maxValue) {
            sldQuantity.value = Float(maxValue)
        }

        lblMin.text = "1"
        lblMax.text = "\(maxValue)"
        updateQuantityLabel()
    }

    /// Shows the slider's current value as a whole number.
    func updateQuantityLabel()
    {
        // A slider gives decimals like 3.7; quantities are whole numbers.
        lblQuantity.text = "Quantity: \(Int(sldQuantity.value.rounded()))"
    }

    /// Closes the keyboard when the user taps Return.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        return textField.resignFirstResponder()
    }
    
    // MARK: - Barcode Scanning

    /// Opens the camera barcode scanner.
    @IBAction func scanBarcode(sender : Any)
    {
        // The scanner needs a real camera. The Simulator and iPhones
        // older than the XS can't run it, so explain instead of crashing.
        guard DataScannerViewController.isSupported, DataScannerViewController.isAvailable else {
            showAlert(title: "Scanner unavailable", message: "Barcode scanning needs a real iPhone (XS or newer) with camera access allowed.")
            return
        }

        hasScanned = false
        let scanner = DataScannerViewController(recognizedDataTypes: [.barcode()], qualityLevel: .balanced, isHighlightingEnabled: true)
        scanner.delegate = self

        present(scanner, animated: true) {
            try? scanner.startScanning()
        }
    }

    /// Called when the camera spots new items. Uses the first barcode found.
    func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {

        // The scanner can report the same barcode several times a second.
        if hasScanned {
            return
        }

        for item in addedItems {
            if case .barcode(let barcode) = item, let code = barcode.payloadStringValue {
                hasScanned = true
                dataScanner.stopScanning()
                // Look the product up only once the camera has closed, so
                // any alert has a screen to appear on.
                dataScanner.dismiss(animated: true) {
                    self.lookUpProduct(barcode: code)
                }
                return
            }
        }
    }

    /// Fills the name box with the product's name from Open Food Facts.
    func lookUpProduct(barcode : String)
    {
        tbName.text = ""
        tbName.placeholder = "Looking up product…"

        Task {
            let name = await productLookup.findProductName(barcode: barcode)

            if let name = name {
                tbName.text = name
            } else {
                showAlert(title: "Product not found", message: "Barcode \(barcode) isn't in the product database. Please type the name.")
            }
            tbName.placeholder = "e.g. Tomatoes"
        }
    }
    

    // MARK: - Saving

    /// Checks the form, saves the item to SQLite and goes back to the list.
    @IBAction func saveItem(sender : Any)
    {
        let name = tbName.text?.trimmingCharacters(in: .whitespaces) ?? ""

        // A blank row in the pantry would be confusing, so stop here.
        if name.isEmpty {
            showAlert(title: "Missing name", message: "Please enter an item name.")
            return
        }

        // Store the date in the same text format as the rest of the database.
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let expiry = formatter.string(from: dpExpiry.date)

        let unit = units[segUnit.selectedSegmentIndex] as! String
        let quantity = Int(sldQuantity.value.rounded())

        let item : PantryItem = PantryItem.init()
        // Row 0 is a placeholder: SQLite gives the real ID on insert.
        item.initWithData(theRow: 0, theName: name, theQuantity: quantity, theUnit: unit, theExpiry: expiry)

        if pantryStore.insertPantryItem(item: item) {
            performSegue(withIdentifier: "AddSegueToPantry", sender: self)
        } else {
            showAlert(title: "Save failed", message: "The item could not be saved. Please try again.")
        }
    }
    /// Clears every field so the user can start the form over.
    @IBAction func clearForm(sender : Any)
    {
        tbName.text = ""

        // Go back to the first unit (pcs) so the slider range matches it again.
        segUnit.selectedSegmentIndex = 0
        sldQuantity.value = 1
        updateSliderRange()

        dpExpiry.date = Date()

        // Hide the keyboard in case the user was typing a name.
        tbName.resignFirstResponder()
    } 

    /// Shows a simple alert with an OK button.
    func showAlert(title : String, message : String)
    {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .cancel, handler: nil)
        alertController.addAction(okAction)
        present(alertController, animated: true)
    }
} 
