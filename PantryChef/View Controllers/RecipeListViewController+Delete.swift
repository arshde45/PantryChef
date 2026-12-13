//
//  RecipeListViewController+Delete.swift
//  PantryChef
//
//  Author: Savleen Kaur
//  Description: Adds swipe-to-delete to the recipe list, removing the recipe, its ingredients and its photo.
//

import UIKit

extension RecipeListViewController {

    /// Allows the user to delete a recipe by swiping left.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete {

            let recipe = filteredRecipes[indexPath.row] as! Recipe

            guard let recipeID = recipe.id else {
                return
            }

            let ingredientStore = IngredientStore()

            // Remove both the recipe and its ingredients so
            // unused ingredient records are not left behind.
            if ingredientStore.deleteRecipeRecords(recipeID: recipeID) {

                let documentsDir = NSSearchPathForDirectoriesInDomains(
                    .documentDirectory,
                    .userDomainMask,
                    true
                )[0]

                let photoPath = documentsDir.appending("/recipe_\(recipeID).jpg")

                refreshRecipes()

                // Remove the photo because its recipe no longer exists.
                if FileManager.default.fileExists(atPath: photoPath) {

                    do {
                        try FileManager.default.removeItem(atPath: photoPath)
                    } catch {
                        let alert = UIAlertController(
                            title: "Photo Error",
                            message: "Recipe deleted, but its photo could not be removed.",
                            preferredStyle: .alert
                        )

                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        present(alert, animated: true)
                    }
                }

            } else {

                let alert = UIAlertController(
                    title: "Delete Error",
                    message: "The recipe could not be deleted.",
                    preferredStyle: .alert
                )

                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }
        }
    }
}
