//
//  FavoritesViewController.swift
//  Term project
//
//  Created by Stacey A on 4/24/24.
//

import UIKit


class FavoritesViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    var favoriteMeals: [FavoriteMeal] = []
    var favoriteRecipes: [FavoriteMeal] = [] // Declare favoriteRecipes array
    private let favoritesKey = "FavoriteRecipes"
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        // The recipe page opens as a sheet on top of this one, so viewWillAppear
        // doesn't run when it closes. This keeps the list up to date instead.
        NotificationCenter.default.addObserver(self, selector: #selector(reloadFavorites), name: FavoriteManager.favoritesChanged, object: nil)
        reloadFavorites()
    }
    
    @objc private func reloadFavorites() {
        favoriteMeals = FavoriteManager.shared.fetchFavoriteMeals()
        tableView.reloadData()
    }

    
    func saveFavoriteRecipes() {
        if let favoritesData = try? JSONEncoder().encode(favoriteRecipes) {
            UserDefaults.standard.set(favoritesData, forKey: favoritesKey)
        }
    }
    
    @IBAction func resetButton(_ sender: Any) {
        // Show confirmation dialog
        print("Reset button tapped")
        // Show confirmation dialog
        let alertController = UIAlertController(title: "Reset Favorites", message: "Are you sure you want to reset your list?", preferredStyle: .alert)
        let yesAction = UIAlertAction(title: "Yes", style: .destructive) { _ in
            // Clear the list of favorite meals
            self.favoriteMeals.removeAll()
            // Save the empty list to UserDefaults
            FavoriteManager.shared.saveFavoriteMeals([])
            // Reload table view
            self.tableView.reloadData()
        }
        let noAction = UIAlertAction(title: "No", style: .cancel, handler: nil)
        alertController.addAction(yesAction)
        alertController.addAction(noAction)
        present(alertController, animated: true, completion: nil)
    }
}
    

    // Move the extension outside of the class body
// Inside FavoritesViewController

extension FavoritesViewController {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return favoriteMeals.count // Use favoriteMeals instead of favoriteRecipes
    }
   
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FavoriteMealCell", for: indexPath)
        
        let meal = favoriteMeals[indexPath.row] // Use favoriteMeals array
        cell.textLabel?.text = meal.name
        
        // Show a placeholder first, because the table reuses old cells
        cell.imageView?.image = UIImage(systemName: "fork.knife")
        
        // Load image if imageURL is available
        if let imageURL = meal.imageURL {
            UIImage.load(from: imageURL) { [weak self, weak tableView] image in
                // The list may have changed or scrolled while the image was loading
                guard let self = self,
                      indexPath.row < self.favoriteMeals.count,
                      self.favoriteMeals[indexPath.row].name == meal.name,
                      let visibleCell = tableView?.cellForRow(at: indexPath) else { return }
                visibleCell.imageView?.image = image
                visibleCell.setNeedsLayout()
            }
        }
        
        return cell
    }
}


// dont touch
extension FavoritesViewController {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "Details", sender: indexPath)
    }
}

// dont touch
// MARK: - Navigation
extension FavoritesViewController {
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "Details" {
            guard let indexPath = sender as? IndexPath else { return }
            let selectedMeal = favoriteMeals[indexPath.row]
            let destinationViewController = segue.destination as! RecipeInformation
            destinationViewController.mealName = selectedMeal.name
            destinationViewController.recipeImageURL = selectedMeal.imageURL
            destinationViewController.recipeDescription = selectedMeal.description
            destinationViewController.recipeIngredients = selectedMeal.ingredients ?? []
        }
        
        
    }
    
    
}

