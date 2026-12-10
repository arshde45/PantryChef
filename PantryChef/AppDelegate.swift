//
//  AppDelegate.swift
//  PantryChef
//
//  Author: Arshdeep Singh
//  Description: Manages the app lifecycle and acts as the shared data hub
//  for PantryChef. On first launch it copies the bundled SQLite database
//  into the phone's Documents folder, and it holds the shared lists that
//  every screen reads from (pantry, recipes, shopping list).
//

import UIKit
import SQLite3

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - Fields

    /// The main app window (kept for compatibility with the older app lifecycle).
    var window: UIWindow?

    /// File name of the SQLite database bundled inside the app.
    var databaseName : String? = "PantryChef.db"

    /// Full path to the writable copy of the database at ~/Documents/PantryChef.db.
    var databasePath : String?

    /// Shared list of PantryItem objects. Filled by PantryStore (Arshdeep Singh).
    var pantryItems : NSMutableArray = NSMutableArray()

    /// Shared list of Recipe objects. Filled by RecipeStore (Abhishek Chauhan).
    var recipes : NSMutableArray = NSMutableArray()

    /// Shared list of ShoppingItem objects. Filled by ShoppingStore (Paviter Singh).
    var shoppingItems : NSMutableArray = NSMutableArray()

    /// ID of the recipe the user last tapped, so Recipe Detail and
    /// the web view know which recipe to show.
    var selectedRecipeID : Int = 0

    // MARK: - App Lifecycle

    /// Runs once when the app launches. Works out where the database
    /// lives on the phone and makes sure a writable copy exists.
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // The copy inside the app bundle is read-only, so all reads and
        // writes have to go to a copy in the Documents folder instead.
        let documentPaths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)

        // ~/Documents is always at index 0
        let documentsDir = documentPaths[0]
        databasePath = documentsDir.appending("/" + databaseName!)

        checkAndCreateDatabase()

        // Data is NOT loaded here on purpose. Each screen reloads its own
        // table through its Store class in viewWillAppear, so the lists
        // are always fresh after another screen adds or deletes something.
        return true
    }

    // MARK: - Database Setup

    /// Copies PantryChef.db from the app bundle into ~/Documents the first
    /// time the app runs. Does nothing on later launches.
    func checkAndCreateDatabase()
    {
        let fileManager = FileManager.default

        // If the copy already exists, keep it. Overwriting it would wipe
        // everything the user added since the first launch.
        if fileManager.fileExists(atPath: databasePath!)
        {
            return
        }

        // First launch: find the bundled copy and copy it somewhere writable.
        let databasePathFromApp = Bundle.main.resourcePath?.appending("/" + databaseName!)

        do {
            try fileManager.copyItem(atPath: databasePathFromApp!, toPath: databasePath!)
            print("Database copied to \(databasePath!)")
        } catch {
            // Printing the error instead of crashing makes a missing or
            // un-bundled .db file easy to spot in the console.
            print("Could not copy database: \(error)")
        }
    }

    // MARK: - UISceneSession Lifecycle

    /// Called when a new scene (window) is being created. Uses the default
    /// configuration from Info.plist.
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    /// Called when the user closes a scene from the app switcher. PantryChef
    /// keeps nothing per scene, so there is nothing to clean up.
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
    }
}
