//
//  RecipesByLetterViewController.swift
//  Term project
//
//  Created by Stacey A on 4/25/24.
//

import UIKit

class MealsByLetterViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    
    var startingLetter: String?
    var recipes: [Meal] = [] // Define recipes array
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return recipes.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ShowRecipesByLetter", for: indexPath)
        
        let recipe = recipes[indexPath.row]
        cell.textLabel?.text = recipe.strMeal
        
        return cell
    }
        
        override func viewDidLoad() {
            super.viewDidLoad()
            if let startingLetter = startingLetter {
                fetchRecipes(startingLetter: startingLetter)
            }
            tableView.dataSource = self
            tableView.delegate = self
        }
    
    // added this
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
            if segue.identifier == "ShowRecipeDetails" {
                if let indexPath = tableView.indexPathForSelectedRow {
                    let selectedMeal = recipes[indexPath.row]
                    let destinationViewController = segue.destination as! RecipeInformation
                    destinationViewController.mealName = selectedMeal.strMeal
                    destinationViewController.recipeImageURL = URL(string: selectedMeal.strMealThumb ?? "")
                    destinationViewController.recipeDescription = selectedMeal.strInstructions ?? "No instructions available."
                    destinationViewController.recipeIngredients = selectedMeal.ingredients
                }
            }
        }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "ShowRecipeDetails", sender: nil)
    }
    
    
        func fetchRecipes(startingLetter: String) {
            guard let url = URL(string: "https://www.themealdb.com/api/json/v1/1/search.php?f=\(startingLetter)")
            else {
                print("Invalid URL")
                return
            }
            
            URLSession.shared.dataTask(with: url) { [weak self] (data, response, error) in
                guard let data = data, error == nil else {
                    print("Error fetching data: \(error?.localizedDescription ?? "Unknown error")")
                    DispatchQueue.main.async {
                        self?.showMessage("Couldn't load meals. Check your internet connection.")
                    }
                    return
                }
                do {
                    let decoder = JSONDecoder()
                    let recipesData = try decoder.decode(RecipesData.self, from: data)
                    DispatchQueue.main.async {
                        guard let self = self else { return }
                        // Access the meals array from recipesData
                        self.recipes = recipesData.meals ?? []
                        self.tableView.reloadData()
                        if self.recipes.isEmpty {
                            self.showMessage("No meals start with \(startingLetter)")
                        }
                    }
                } catch {
                    print("Error decoding JSON: \(error)")
                    DispatchQueue.main.async {
                        self?.showMessage("Something went wrong loading these meals.")
                    }
                }
            }.resume()
        }
    
    // Shows a message in the middle of the empty list
    private func showMessage(_ message: String) {
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        tableView.backgroundView = label
    }
    
    @IBAction func tapped(_ sender: Any) {
        dismiss(animated: true, completion: nil)

    }
    
    }

