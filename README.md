<h1 align="center">Recipes</h1>

<p align="center"><strong>Find something to cook, then follow it step by step.</strong></p>

Recipes is an iPhone app for searching meals, browsing them from A to Z and saving the ones you like. I first built it as a term project in 2024 with UIKit, then rebuilt every screen in SwiftUI.

<p align="center">
  <img src="docs/screenshots/home.png" width="200" alt="Home screen with a search bar and six food photos">
  <img src="docs/screenshots/search.png" width="200" alt="Search results for curry, each with a photo">
  <img src="docs/screenshots/recipe.png" width="200" alt="Recipe page for Thai Green Curry">
  <img src="docs/screenshots/steps.png" width="200" alt="Ingredients with two ticked off, above numbered steps">
</p>
<p align="center">
  <img src="docs/screenshots/letters.png" width="200" alt="Grid of letters from A to Z">
  <img src="docs/screenshots/favorites.png" width="200" alt="Three saved recipes">
  <img src="docs/screenshots/home-dark.png" width="200" alt="Home screen in dark mode">
</p>

## What it does

- **Search** for a meal by name, or tap a photo to get started.
- **Browse** meals by their first letter.
- **Cook** with ingredients you can tick off and numbered steps.
- **Save** favorites, which stay on your phone after you close the app.
- **Light and dark mode**, matching your phone's setting.

## Problems I had to solve

**One incomplete recipe emptied the whole list.** The recipe database leaves some details blank, such as the country a meal comes from. The first version expected every detail, so one gap made the whole list fail. Now missing details are allowed, and the rest of the recipe still shows.

**Search results could arrive out of order.** A slow answer to an old search could replace the results for a newer one. Now each new search cancels the one before it, and the app waits for a short pause in typing before it asks the server.

**Ingredients come in 20 numbered slots.** The database sends `strIngredient1` to `strIngredient20`, with the amounts in 20 separate fields. The app pairs them up and skips the empty ones.

## Built with

| Part | Tool |
|---|---|
| Screens | SwiftUI |
| Recipes and photos | [TheMealDB](https://www.themealdb.com) API |
| Loading data | URLSession with async/await |
| Reading the data | Codable |
| Saving favorites | UserDefaults |

There are no third-party packages.

## Run it

You need a Mac with Xcode, and an iPhone or simulator with iOS 17.4 or later.

1. Clone this repository and open `Term project/Term project.xcodeproj`.
2. Pick an iPhone simulator at the top of Xcode.
3. Press **Command + R**.

To run it on your own iPhone, choose your team under **Signing & Capabilities** first.

## Project structure

```
Term project/Term project/
├── RecipeApp.swift          Starts the app and sets up the three tabs
├── HomeView.swift           Search and the photo tiles
├── BrowseView.swift         The A to Z grid and the meals for each letter
├── FavoritesView.swift      Saved recipes
├── RecipeDetailView.swift   Photo, ingredients and steps
├── RecipeRow.swift          One recipe in a list
├── RemoteImage.swift        Downloads photos and keeps them in memory
├── Recipe.swift             The recipe model, and how the data is read
├── MealAPI.swift            Asks TheMealDB for recipes
├── FavoritesStore.swift     Saves favorites on the phone
└── Theme.swift              Colors and fonts
```

## Credits

Recipes and recipe photos come from [TheMealDB](https://www.themealdb.com).
