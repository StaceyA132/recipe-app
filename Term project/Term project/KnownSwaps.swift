import Foundation

// Swaps for specific common ingredients. These are used before the AI is asked,
// because they're instant and work on every iPhone.
enum KnownSwaps {
    static func ideas(for ingredient: String, in recipe: Recipe) -> [SwapIdea] {
        let words = Self.words(in: ingredient)
        let text = " " + words.joined(separator: " ")

        // Only match the end of the text, so "2 eggs" matches but "egg noodles" doesn't.
        // The longest match wins, so "coconut milk" isn't treated as "milk".
        let matches = all.filter { entry in
            entry.names.contains { text.hasSuffix(" " + $0) }
        }
        let best = matches.max { longestMatch($0, in: text) < longestMatch($1, in: text) }
        guard let best else { return [] }

        // "peanut butter" ends in "butter", but it's a different food
        if words.contains(where: { best.exceptAfter.contains($0) }) { return [] }
        // Applesauce replaces eggs in a cake, but not in an omelette
        if best.onlyInDesserts && recipe.category != "Dessert" { return [] }
        return best.ideas
    }

    // Basics that nothing else can replace
    static func hasNoSwap(_ ingredient: String) -> Bool {
        let words = Self.words(in: ingredient)
        // Ground pepper is a basic, but red pepper and cayenne pepper are other foods
        if words.last == "pepper" { return words.allSatisfy { !otherPeppers.contains($0) } }
        let text = " " + words.joined(separator: " ")
        return basics.contains { text.hasSuffix(" " + $0) }
    }

    private static let basics = [
        "flour", "salt", "water",
        "baking powder", "baking soda", "bicarbonate of soda", "yeast", "curry paste"
    ]

    private static let otherPeppers: Set<String> = [
        "red", "green", "yellow", "orange", "bell", "sweet", "cayenne", "chili", "chilli", "jalapeno", "romano", "scotch"
    ]

    // Just the words, without amounts or symbols
    private static func words(in ingredient: String) -> [String] {
        ingredient.lowercased()
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
    }

    private struct Entry {
        let names: [String]
        var exceptAfter: Set<String> = []
        var onlyInDesserts = false
        let ideas: [SwapIdea]
    }

    private static func longestMatch(_ entry: Entry, in text: String) -> Int {
        entry.names.filter { text.hasSuffix(" " + $0) }.map(\.count).max() ?? 0
    }

    private static let plantFoods: Set<String> = [
        "peanut", "almond", "cashew", "nut", "cocoa", "soy", "soya", "oat", "rice", "coconut", "apple", "vegan"
    ]

    private static let all: [Entry] = [
        Entry(names: ["egg", "eggs"], onlyInDesserts: true, ideas: [
            SwapIdea(name: "Unsweetened applesauce", amount: "60 g for each egg", note: "Keeps a cake moist, but makes it a little denser."),
            SwapIdea(name: "Mashed banana", amount: "60 g for each egg", note: "Works the same way, but you'll taste the banana."),
            SwapIdea(name: "Ground flaxseed", amount: "1 tbsp mixed with 3 tbsp water for each egg", note: "Let it sit for 5 minutes to thicken. Adds a nutty taste.")
        ]),
        Entry(names: ["egg noodle", "egg noodles"], ideas: [
            SwapIdea(name: "Rice noodles", amount: "the same amount", note: "Softer, and they need less cooking."),
            SwapIdea(name: "Udon noodles", amount: "the same amount", note: "Thicker and chewier."),
            SwapIdea(name: "Spaghetti", amount: "the same amount", note: "Firmer. Cook it separately, then add it.")
        ]),
        Entry(names: ["butter"], exceptAfter: plantFoods, ideas: [
            SwapIdea(name: "Margarine", amount: "the same amount", note: "The closest match. Use a block, not a soft spread, for baking."),
            SwapIdea(name: "Coconut oil", amount: "the same amount", note: "Adds a light coconut taste unless it's refined."),
            SwapIdea(name: "Vegetable oil", amount: "three quarters as much", note: "Good for frying and moist cakes, but not for pastry.")
        ]),
        Entry(names: ["milk"], exceptAfter: plantFoods.union(["condensed", "evaporated", "powdered"]), ideas: [
            SwapIdea(name: "Oat milk", amount: "the same amount", note: "Mild and creamy, so it changes the taste the least."),
            SwapIdea(name: "Soy milk", amount: "the same amount", note: "Works well in baking. Choose an unsweetened one.")
        ]),
        Entry(names: ["buttermilk"], ideas: [
            SwapIdea(name: "Milk with lemon juice", amount: "1 tbsp lemon juice for every 240 ml milk", note: "Let it stand for 5 minutes before using it.", diet: .dairyOrEgg),
            SwapIdea(name: "Plain yogurt thinned with milk", amount: "3 parts yogurt to 1 part milk", note: "Just as tangy, and a little thicker.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["double cream", "heavy cream", "whipping cream"], exceptAfter: plantFoods, ideas: [
            SwapIdea(name: "Coconut cream", amount: "the same amount", note: "Just as rich, with a coconut taste."),
            SwapIdea(name: "Evaporated milk", amount: "the same amount", note: "Lighter. Good in sauces, but it won't whip as well.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["sour cream"], ideas: [
            SwapIdea(name: "Plain Greek yogurt", amount: "the same amount", note: "Just as tangy. Add it off the heat so it doesn't split.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["coconut milk"], ideas: [
            SwapIdea(name: "Coconut cream and water", amount: "half cream, half water", note: "The closest match."),
            SwapIdea(name: "Unsweetened oat cream", amount: "the same amount", note: "Creamy, but without the coconut taste.")
        ]),
        Entry(names: ["garlic", "garlic clove", "garlic cloves"], ideas: [
            SwapIdea(name: "Garlic powder", amount: "1/8 tsp for each clove", note: "Milder than fresh. Add it with the liquid so it doesn't burn."),
            SwapIdea(name: "Shallot", amount: "1 small one for every 2 cloves", note: "Sweeter and gentler than garlic.")
        ]),
        Entry(names: ["fish sauce"], ideas: [
            SwapIdea(name: "Soy sauce", amount: "the same amount", note: "Salty and savory, but without the fishy depth."),
            SwapIdea(name: "Soy sauce with lime juice", amount: "the same amount, mostly soy sauce", note: "The lime brings back some of the sharpness.")
        ]),
        Entry(names: ["soy sauce"], ideas: [
            SwapIdea(name: "Tamari", amount: "the same amount", note: "Tastes almost the same."),
            SwapIdea(name: "Coconut aminos", amount: "the same amount", note: "Sweeter and less salty, so taste before serving.")
        ]),
        Entry(names: ["lemon juice"], ideas: [
            SwapIdea(name: "Lime juice", amount: "the same amount", note: "Just as sharp, with a slightly different flavor."),
            SwapIdea(name: "White wine vinegar", amount: "half as much", note: "Sharper than lemon and less fruity.")
        ]),
        Entry(names: ["honey"], ideas: [
            SwapIdea(name: "Maple syrup", amount: "the same amount", note: "A little thinner, with a caramel taste.")
        ]),
        Entry(names: ["icing sugar", "powdered sugar", "confectioners sugar"], ideas: [
            SwapIdea(name: "Granulated sugar, blended to a powder", amount: "the same amount", note: "Add 1 tsp cornstarch for every 100 g to stop it clumping.")
        ]),
        Entry(names: ["yogurt", "yoghurt"], exceptAfter: plantFoods, ideas: [
            SwapIdea(name: "Sour cream", amount: "the same amount", note: "Richer, and just as tangy.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["peanut butter"], ideas: [
            SwapIdea(name: "Almond butter", amount: "the same amount", note: "Milder, and a little thicker."),
            SwapIdea(name: "Cashew butter", amount: "the same amount", note: "Creamier and sweeter."),
            SwapIdea(name: "Tahini", amount: "the same amount", note: "Made from sesame, and more bitter.")
        ]),
        Entry(names: ["spring onion", "spring onions", "scallion", "scallions", "green onions"], ideas: [
            SwapIdea(name: "Chives", amount: "the same amount", note: "Milder. Add them at the end."),
            SwapIdea(name: "Shallots", amount: "half as much", note: "Stronger, so slice them very thinly."),
            SwapIdea(name: "Leeks", amount: "the same amount", note: "Gentle and sweet. Slice them thinly and cook them.")
        ]),
        Entry(names: ["aubergine", "aubergines", "eggplant", "eggplants"], ideas: [
            SwapIdea(name: "Zucchini", amount: "the same amount", note: "Milder, and quicker to cook.", alsoCalled: ["courgette"]),
            SwapIdea(name: "Mushrooms", amount: "the same amount", note: "More savory, and they shrink as they cook.")
        ]),
        Entry(names: ["cumin", "cumin seeds"], ideas: [
            SwapIdea(name: "Ground coriander", amount: "the same amount", note: "Milder and more citrusy."),
            SwapIdea(name: "Chili powder", amount: "half as much", note: "Usually has some cumin in it, but adds heat.")
        ]),
        Entry(names: ["ginger"], exceptAfter: ["ground", "dried", "powdered"], ideas: [
            SwapIdea(name: "Ground ginger", amount: "1/4 tsp for every 1 tbsp fresh", note: "Warmer and less sharp than fresh."),
            SwapIdea(name: "Galangal", amount: "the same amount", note: "Sharper and more citrusy. Common in Thai cooking.")
        ]),
        Entry(names: ["turmeric"], ideas: [
            SwapIdea(name: "Mild curry powder", amount: "the same amount", note: "Keeps the yellow color, but adds other spices.")
        ]),
        Entry(names: ["cayenne pepper", "cayenne"], ideas: [
            SwapIdea(name: "Chili flakes", amount: "a little at a time, to taste", note: "The heat builds as it cooks.", alsoCalled: ["chilli flakes", "red pepper flakes"]),
            SwapIdea(name: "Hot sauce", amount: "a little at a time, to taste", note: "Adds some sourness too.")
        ]),
        Entry(names: ["oregano"], ideas: [
            SwapIdea(name: "Marjoram", amount: "the same amount", note: "A close match, but sweeter and milder."),
            SwapIdea(name: "Thyme", amount: "the same amount", note: "Gentler and more earthy.")
        ]),
        Entry(names: ["worcestershire sauce"], ideas: [
            SwapIdea(name: "Soy sauce", amount: "the same amount", note: "Just as savory, but saltier and less tangy.")
        ]),
        Entry(names: ["mozzarella", "mozzarella cheese"], ideas: [
            SwapIdea(name: "Monterey Jack", amount: "the same amount", note: "Mild, and it melts well.", diet: .dairyOrEgg),
            SwapIdea(name: "Mild cheddar", amount: "the same amount", note: "Sharper, and it stretches less.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["swiss cheese", "gruyere", "gruyère", "emmental"], ideas: [
            SwapIdea(name: "Gouda", amount: "the same amount", note: "Creamy and a little sweet. It melts well.", diet: .dairyOrEgg),
            SwapIdea(name: "Provolone", amount: "the same amount", note: "Mild, and it melts well.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["feta", "feta cheese"], ideas: [
            SwapIdea(name: "Goat cheese", amount: "the same amount", note: "Just as tangy, but creamier.", diet: .dairyOrEgg)
        ]),
        Entry(names: ["breadcrumbs", "bread crumbs"], ideas: [
            SwapIdea(name: "Crushed crackers", amount: "the same amount", note: "Already salty, so add less salt."),
            SwapIdea(name: "Rolled oats", amount: "the same amount", note: "Blend them for a finer texture.")
        ]),
        Entry(names: ["cornstarch", "cornflour", "corn flour"], ideas: [
            SwapIdea(name: "Plain flour", amount: "twice as much", note: "Cook it a few minutes longer. The sauce will be less clear."),
            SwapIdea(name: "Potato starch", amount: "the same amount", note: "Thickens quickly, so add it near the end.")
        ]),
        Entry(names: ["self raising flour", "self rising flour"], ideas: [
            SwapIdea(name: "Plain flour with baking powder", amount: "2 tsp baking powder for every 150 g flour", note: "Whisk them together well first.")
        ])
    ]
}
