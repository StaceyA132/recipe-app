import Foundation
import FoundationModels

// The kinds of food the app knows swaps for. The AI only picks the group an
// ingredient belongs to. The swaps themselves are written here, so it can't make one up.
@available(iOS 26.0, *)
@Generable
enum FoodGroup {
    case poultry
    case beefOrLamb
    case pork
    case groundMeat
    case baconOrCuredMeat
    case whiteFish
    case oilyFish
    case shellfish
    case potato
    case carrotOrSweetRoot
    case crispGreenVegetable
    case leafyGreen
    case eggplantOrSquash
    case mushroom
    case onionFamily
    case tomato
    case softFreshHerb
    case woodyHerb
    case warmSweetSpice
    case hotChili
    case noodle
    case pasta
    case riceOrGrain
    case beansOrLentils
    case hardCheese
    case meltingCheese
    case softCheese
    case sugar
    case syrup
    case cookingOil
    case vinegar
    case stock
    case wine
    case nuts
    case nutButter
    // These have no swaps, but the AI needs somewhere to put them.
    // Without a fruit group, it sorted strawberries as herbs.
    case fruit
    case savorySpice
    case sauceOrPaste
    case breadOrBaking
    case somethingElse

    // More than three are listed because some get filtered out for each recipe
    var ideas: [SwapIdea] {
        switch self {
        case .poultry: [
            same("Turkey", "Leaner, so take care not to overcook it.", diet: .meat),
            same("Chicken", "Milder than most other poultry.", diet: .meat),
            same("Pork loin", "Mild too. Cut it to the same size and cook it through.", diet: .meat),
            same("Firm tofu", "A meat-free option. Press it dry and brown it first.")
        ]
        case .beefOrLamb: [
            same("Lamb", "Richer, with a stronger taste.", diet: .meat),
            same("Beef", "Milder than lamb.", diet: .meat),
            same("Pork shoulder", "Good for slow cooking, and milder.", diet: .meat),
            same("Portobello mushrooms", "A meat-free option. They need much less cooking time.")
        ]
        case .pork: [
            same("Chicken thighs", "Juicy and mild. Cook them all the way through.", diet: .meat),
            same("Turkey", "Leaner, so take care not to overcook it.", diet: .meat),
            same("Firm tofu", "A meat-free option. Press it dry and brown it first.")
        ]
        case .groundMeat: [
            same("Ground turkey", "Leaner and milder, so add a little more seasoning.", also: ["turkey mince", "minced turkey"], diet: .meat),
            same("Ground beef", "Richer and more savory.", also: ["beef mince", "minced beef"], diet: .meat),
            same("Cooked brown lentils", "A meat-free option. Add them near the end.", also: ["lentil"])
        ]
        case .baconOrCuredMeat: [
            same("Turkey bacon", "Leaner, so add a little oil to the pan.", diet: .meat),
            same("Smoked tofu", "A meat-free option that keeps the smoky taste.")
        ]
        case .whiteFish: [
            same("Cod", "Mild, with big flakes.", diet: .meat),
            same("Haddock", "Mild and slightly sweet.", diet: .meat),
            same("Tilapia", "Mild and thinner, so it cooks faster.", diet: .meat)
        ]
        case .oilyFish: [
            same("Trout", "Close to salmon, but a little more delicate.", diet: .meat),
            same("Salmon", "Rich, and easy to find.", diet: .meat),
            same("Mackerel", "A stronger, fishier taste.", diet: .meat)
        ]
        case .shellfish: [
            same("Shrimp", "Cooks in a few minutes. It's done when it turns pink.", also: ["prawn"], diet: .meat),
            same("Scallops", "Sweeter and softer. Don't overcook them.", diet: .meat),
            same("Firm white fish in chunks", "Milder. Stir gently so it doesn't break up.", diet: .meat)
        ]
        case .potato: [
            same("Sweet potatoes", "Sweeter, and they cook a little faster."),
            same("Parsnips", "Sweet and earthy."),
            same("Cauliflower", "Lighter. Add it later, because it cooks faster.")
        ]
        case .carrotOrSweetRoot: [
            same("Parsnips", "The closest match in sweetness and texture."),
            same("Carrots", "Sweet, and easy to find."),
            same("Sweet potatoes", "Sweeter and softer when cooked."),
            same("Zucchini", "Milder. If it's grated, squeeze out the water first.", also: ["courgette"])
        ]
        case .crispGreenVegetable: [
            same("Sugar snap peas", "Sweet and crunchy. Add them near the end.", also: ["snap pea"]),
            same("Broccoli", "Cut it small so it cooks in the same time."),
            same("Asparagus", "Cooks quickly, so add it near the end."),
            same("Green beans", "Mild, and they stay firm.")
        ]
        case .leafyGreen: [
            same("Spinach", "Soft and mild. It cooks in a minute or two."),
            same("Kale", "Tougher, so cook it a few minutes longer."),
            same("Swiss chard", "A little earthy. Cook the stems first.")
        ]
        case .eggplantOrSquash: [
            same("Zucchini", "Mild and quick to cook.", also: ["courgette"]),
            same("Eggplant", "Soaks up more sauce and oil.", also: ["aubergine"]),
            same("Mushrooms", "More savory, and they shrink as they cook.")
        ]
        case .mushroom: [
            same("Eggplant", "Soft, and it soaks up flavor well.", also: ["aubergine"]),
            same("Zucchini", "Milder and lighter.", also: ["courgette"])
        ]
        case .onionFamily: [
            same("Shallots", "Milder and a little sweeter."),
            same("Onion", "Stronger. Chop it finely."),
            same("Leeks", "Gentle and sweet. Wash them well.")
        ]
        case .tomato: [
            same("Cherry tomatoes", "Sweeter. Halve them so they cook down."),
            same("Passata", "Smoother. Good in cooked dishes, but not in salads.")
        ]
        case .softFreshHerb: [
            same("Basil", "Sweet and slightly peppery."),
            same("Cilantro", "Fresh and citrusy. Good in Asian and Mexican dishes.", also: ["coriander"]),
            same("Mint", "Cooler and stronger, so add it a little at a time."),
            same("Parsley", "Mild and fresh. Good in European dishes.")
        ]
        case .woodyHerb: [
            same("Thyme", "Gentle and earthy."),
            same("Oregano", "Bolder, with a slight bitterness."),
            idea("Rosemary", "half as much", "Strong and piney.")
        ]
        case .warmSweetSpice: [
            same("Cinnamon", "Sweet and warm."),
            idea("Allspice", "half as much", "Tastes like cinnamon, nutmeg and cloves together."),
            idea("Nutmeg", "half as much", "Strong and slightly nutty.")
        ]
        case .hotChili: [
            idea("Chili flakes", "a little at a time, to taste", "The heat builds as it cooks.", also: ["chilli flakes", "red pepper flakes"]),
            idea("Cayenne pepper", "a pinch at a time, to taste", "Hot, without much other flavor."),
            idea("Hot sauce", "a little at a time, to taste", "Adds some sourness too.")
        ]
        case .noodle: [
            same("Rice noodles", "Softer, and they need less cooking."),
            same("Udon noodles", "Thicker and chewier."),
            same("Spaghetti", "Firmer. Cook it separately, then add it.")
        ]
        case .pasta: [
            same("Another pasta shape", "Pick one of a similar size, and check the packet for the time."),
            same("Egg noodles", "Softer, and they cook faster.", diet: .dairyOrEgg)
        ]
        case .riceOrGrain: [
            same("Quinoa", "Nuttier, and ready in about 15 minutes."),
            same("Couscous", "Lighter. It only needs to soak for about 5 minutes."),
            same("Bulgur wheat", "Chewier, with a nutty taste."),
            same("Rice", "Mild and soft.")
        ]
        case .beansOrLentils: [
            same("Chickpeas", "Firm and nutty. Use canned ones to save time."),
            same("White beans", "Creamy and mild.", also: ["cannellini", "butter bean"]),
            same("Kidney beans", "Firm. Use canned ones, because raw ones must be boiled first.")
        ]
        case .hardCheese: [
            same("Parmesan", "Salty and nutty.", also: ["parmigiano"], diet: .meat),
            same("Grana Padano", "Milder than Parmesan.", diet: .meat),
            same("Pecorino", "Saltier, so add less salt to the dish.", diet: .meat),
            same("Mature cheddar", "Melts more, and it's less salty.", diet: .dairyOrEgg)
        ]
        case .meltingCheese: [
            same("Cheddar", "Sharper in taste.", diet: .dairyOrEgg),
            same("Mozzarella", "Milder and stretchier.", diet: .dairyOrEgg),
            same("Monterey Jack", "Mild, and it melts well.", diet: .dairyOrEgg),
            same("Gouda", "Creamy and a little sweet.", diet: .dairyOrEgg)
        ]
        case .softCheese: [
            same("Mascarpone", "Richer and less tangy. Works in frosting too.", diet: .dairyOrEgg),
            same("Cream cheese", "Tangy and thick.", diet: .dairyOrEgg),
            same("Ricotta", "Lighter and grainier, so blend it first.", diet: .dairyOrEgg)
        ]
        case .sugar: [
            same("Granulated sugar", "Blend it for a few seconds if you need it finer."),
            same("Light brown sugar", "Adds a caramel taste and a darker color."),
            same("Coconut sugar", "Less sweet, with a caramel taste.")
        ]
        case .syrup: [
            same("Maple syrup", "Thinner, with a caramel taste."),
            same("Honey", "Thick and floral.", diet: .dairyOrEgg),
            same("Agave syrup", "Mild and a little sweeter.")
        ]
        case .cookingOil: [
            same("Vegetable oil", "Has almost no taste."),
            same("Sunflower oil", "Has almost no taste."),
            same("Olive oil", "Adds a light fruity taste.")
        ]
        case .vinegar: [
            same("Apple cider vinegar", "A little fruity.", also: ["cider vinegar"]),
            same("White wine vinegar", "Light and sharp."),
            same("Rice vinegar", "Milder and slightly sweet.")
        ]
        case .stock: [
            same("Vegetable stock", "Lighter, and it works in most dishes."),
            same("Chicken stock", "Light but savory.", diet: .meat)
        ]
        case .wine: [
            same("Vegetable stock with a splash of vinegar", "The vinegar replaces the wine's sharpness.")
        ]
        case .nuts: [
            same("Almonds", "Mild and crunchy."),
            same("Walnuts", "Softer, and a little bitter."),
            same("Cashews", "Creamy and mild."),
            same("Pecans", "Sweeter and buttery.")
        ]
        case .nutButter: [
            same("Almond butter", "Milder, and a little thicker."),
            same("Cashew butter", "Creamier and sweeter."),
            same("Tahini", "Made from sesame, and more bitter.")
        ]
        case .fruit, .savorySpice, .sauceOrPaste, .breadOrBaking, .somethingElse: []
        }
    }

    private func same(_ name: String, _ note: String, also: [String] = [], diet: SwapIdea.Diet = .plant) -> SwapIdea {
        idea(name, "the same amount", note, also: also, diet: diet)
    }

    private func idea(_ name: String, _ amount: String, _ note: String, also: [String] = [], diet: SwapIdea.Diet = .plant) -> SwapIdea {
        SwapIdea(name: name, amount: amount, note: note, alsoCalled: also, diet: diet)
    }
}
