# Séance 3 — Exercices pas à pas

À la fin de cette séance, l'écran d'accueil de **MyRecipes** sera transformé : la simple galerie de cartes scrollables (séance 2) devient une **vraie liste filtrable**, avec un store partagé qui mémorise les favoris et une barre de recherche native iOS.

Trois exercices, un fil rouge :

```
Séance 2 : ScrollView statique → Séance 3 : List + Store + Recherche
```

---

## Sommaire

| Étape | Titre | Durée | Ce que vous allez produire |
|-------|-------|-------|----------------------------|
| Prérequis | Vérifier le projet | 5 min | Le projet de la séance 2 fonctionnel |
| 3.1 | Liste de recettes | 45 min | Une `List` avec `swipeActions` favori |
| 3.2 | RecipeStore observable | 30 min | Une `class @Observable` partagée |
| 3.3 | Barre de recherche | 45 min | `.searchable()` + filtrage par titre + ingrédient |
| FAQ | Problèmes courants | — | Solutions aux blocages |

---

## Prérequis — Vérifier votre projet

Avant de commencer, vous devez avoir :

1. Le projet **MyRecipes** de la séance 2 qui compile et lance.
2. Les fichiers : `Recipe.swift`, `MockData.swift`, `RecipeCardView.swift`, `ContentView.swift`.
3. La galerie de cartes (5 recettes scrollables) qui s'affiche correctement.

Si quelque chose manque, récupérez-le dans `Code/Seance_02/` du dépôt du cours.

> **Vérifier que tout compile** : `Cmd + B`. Si « Build Succeeded », vous êtes prêt·e.

---

# Exercice 3.1 — Liste de recettes

> ⏱ **45 minutes** • Objectif : remplacer le `ScrollView` par une vraie `List` SwiftUI, avec un swipe action pour marquer les favoris.

## Ce qu'on va construire

```
┌────────────────────────┐
│  Recettes              │
│ ─────────────────────  │
│  ┌──── Carte 1 ──┐ ♥   │ ← swipe-able : favori
│  │              │      │
│  └──────────────┘      │
│  ┌──── Carte 2 ──┐     │
│  │              │      │
│  └──────────────┘      │
└────────────────────────┘
```

## Étape 1.1 — Créer le fichier RecipeListView

1. Clic droit sur le projet → **New File…** → **SwiftUI View**.
2. Nommez-le `RecipeListView`.
3. Remplacez tout son contenu par :

```swift
import SwiftUI

struct RecipeListView: View {
    var body: some View {
        Text("Liste à venir")
    }
}

#Preview {
    RecipeListView()
}
```

## Étape 1.2 — Remplacer Text par une List minimale

Remplacez `Text("Liste à venir")` par :

```swift
var body: some View {
    List(MockData.sample) { recipe in
        Text(recipe.title)
    }
}
```

Lancez la Preview. Vous voyez les 5 titres de recettes affichés dans une liste avec séparateurs.

**À comprendre** :
- `List(MockData.sample) { recipe in ... }` : SwiftUI itère automatiquement sur la collection.
- Cela fonctionne parce que `Recipe` est conforme à `Identifiable` (grâce à `var id: UUID`).
- Chaque ligne reçoit le style natif iOS (séparateur, padding, swipe).

## Étape 1.3 — Afficher RecipeCardView au lieu de Text

Remplacez `Text(recipe.title)` par :

```swift
List(MockData.sample) { recipe in
    RecipeCardView(recipe: recipe)
}
```

Vous voyez maintenant les cartes dans la liste, mais avec des marges peu agréables et des séparateurs entre cartes.

## Étape 1.4 — Régler les marges et séparateurs

Une carte `RecipeCardView` a déjà son propre fond et son ombre. On veut donc retirer les séparateurs et les marges natives de `List`.

Remplacez la liste par :

```swift
var body: some View {
    List {
        ForEach(MockData.sample) { recipe in
            RecipeCardView(recipe: recipe)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(
                    top: 8, leading: 16, bottom: 8, trailing: 16
                ))
                .listRowBackground(Color(.systemGroupedBackground))
        }
    }
    .listStyle(.plain)
    .background(Color(.systemGroupedBackground))
}
```

**À comprendre** :
- `List { ForEach { ... } }` est plus flexible que `List(items) { ... }` : on peut ajouter des modifiers sur chaque ligne.
- `.listRowSeparator(.hidden)` enlève les séparateurs.
- `.listRowInsets()` règle les marges autour de chaque carte.
- `.listRowBackground()` met du gris derrière (sinon les ombres ne se voient pas).
- `.listStyle(.plain)` enlève les coins arrondis et les marges automatiques d'iOS.

Lancez la Preview : c'est plus joli, les cartes ressortent et on peut scroller.

## Étape 1.5 — Ajouter un swipeAction favori

Toujours dans le `ForEach`, ajoutez avant la fermeture `}` :

```swift
.swipeActions(edge: .leading, allowsFullSwipe: true) {
    Button {
        print("Favori : \(recipe.title)")
    } label: {
        Label("Favori", systemImage: "heart")
    }
    .tint(.pink)
}
```

Lancez la Preview en mode simulateur (`Cmd + R`). Faites un swipe **de gauche à droite** sur une carte. Un bouton rose « Favori » apparaît.

**À comprendre** :
- `.swipeActions(edge: .leading)` : les boutons apparaissent quand on swipe DE la gauche vers la droite.
- `.tint(.pink)` change la couleur du bouton.
- `allowsFullSwipe: true` : un swipe long déclenche directement l'action sans devoir relâcher.
- `print` est temporaire — on remplacera par `store.toggleFavorite()` à l'exercice 3.2.

## Étape 1.6 — Embarquer dans ContentView

Ouvrez `ContentView.swift` et remplacez son `body` par :

```swift
var body: some View {
    RecipeListView()
}
```

Lancez `Cmd + R`. La liste s'affiche dans le simulateur, vous pouvez scroller, swiper.

## ✅ Critères de validation 3.1

- [ ] `RecipeListView.swift` compile sans erreur.
- [ ] La liste affiche les 5 cartes de `MockData.sample`.
- [ ] Pas de séparateurs entre cartes, juste un fond gris.
- [ ] Un swipe gauche → droite révèle le bouton « Favori » rose.
- [ ] La Preview fonctionne en Light et Dark mode.

---

# Exercice 3.2 — RecipeStore observable

> ⏱ **30 minutes** • Objectif : créer une class `@Observable` qui détient toutes les recettes, et la partager entre les vues. C'est la base d'une vraie architecture SwiftUI.

## Pourquoi un store ?

Aujourd'hui, `MockData.sample` est figé. Si l'utilisateur clique sur le cœur, on ne sait pas où mémoriser ce changement. Solution : créer une **source de vérité unique** (un store) que toutes les vues lisent et modifient.

```
        ┌─────────────────────┐
        │   RecipeStore       │ ← @Observable
        │  ┌───────────────┐  │
        │  │ recipes: [..] │  │
        │  └───────────────┘  │
        └──────────┬──────────┘
                   │
          ┌────────┴────────┐
          ▼                 ▼
   RecipeListView   RecipeDetailView (S4)
```

## Étape 2.1 — Créer le fichier RecipeStore

1. Clic droit sur le projet → **New File…** → **Swift File** (pas SwiftUI View).
2. Nommez-le `RecipeStore`.
3. Remplacez le contenu par :

```swift
import Foundation
import Observation

@Observable
final class RecipeStore {

    var recipes: [Recipe]

    init(recipes: [Recipe] = MockData.sample) {
        self.recipes = recipes
    }
}
```

**À comprendre** :
- `@Observable` est un macro Swift moderne (iOS 17+). Il transforme la class en source observable.
- `final class` : on empêche l'héritage. Bonne pratique pour les stores.
- `init(recipes: [Recipe] = MockData.sample)` : si on appelle `RecipeStore()` sans argument, on récupère les 5 recettes de démo. Pratique pour la Preview.

## Étape 2.2 — Ajouter une méthode toggleFavorite

Toujours dans `RecipeStore`, ajoutez une méthode :

```swift
func toggleFavorite(_ id: UUID) {
    guard let index = recipes.firstIndex(where: { $0.id == id }) else { return }
    recipes[index].isFavorite.toggle()
}
```

**À comprendre** :
- On retrouve l'index de la recette dans le tableau via son `id`.
- `recipes[index].isFavorite.toggle()` modifie la recette dans le tableau. SwiftUI le détecte automatiquement.
- Le `guard let ... else { return }` est plus propre qu'un `if let` imbriqué.

## Étape 2.3 — Faire posséder le store par ContentView

Ouvrez `ContentView.swift`. Remplacez son contenu par :

```swift
import SwiftUI

struct ContentView: View {
    @State private var store = RecipeStore()

    var body: some View {
        RecipeListView(store: store)
    }
}

#Preview {
    ContentView()
}
```

**À comprendre** :
- `@State private var store = RecipeStore()` : `ContentView` POSSÈDE l'instance.
- On la passe en paramètre à `RecipeListView`.
- `@State` sur un objet `@Observable` est la nouvelle façon recommandée (depuis iOS 17). Avant, on utilisait `@StateObject`.

## Étape 2.4 — Recevoir le store dans RecipeListView

Dans `RecipeListView.swift`, ajoutez une property en haut :

```swift
struct RecipeListView: View {
    @Bindable var store: RecipeStore   // ← AJOUTER

    var body: some View {
        List {
            ForEach(store.recipes) { recipe in   // ← changer MockData.sample par store.recipes
                RecipeCardView(recipe: recipe)
                    .listRowSeparator(.hidden)
                    // ... reste inchangé
            }
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
    }
}
```

**À comprendre** :
- `@Bindable var store: RecipeStore` : permet d'utiliser `$store.xxx` plus tard pour la recherche (3.3).
- `store.recipes` à la place de `MockData.sample` : on lit la donnée VIVANTE depuis le store.

**Mettre à jour la Preview** :

```swift
#Preview {
    RecipeListView(store: RecipeStore())
}
```

## Étape 2.5 — Brancher le swipe action sur le store

Dans `RecipeListView`, remplacez le `print` du swipeAction par un vrai appel :

```swift
.swipeActions(edge: .leading, allowsFullSwipe: true) {
    Button {
        store.toggleFavorite(recipe.id)
    } label: {
        Label(recipe.isFavorite ? "Retirer" : "Favori",
              systemImage: recipe.isFavorite ? "heart.slash" : "heart")
    }
    .tint(.pink)
}
```

**À comprendre** :
- L'icône et le label changent en fonction de l'état actuel (`recipe.isFavorite`).
- `store.toggleFavorite(recipe.id)` est appelé directement dans la closure du Button.
- SwiftUI détecte le changement, redessine la liste, et le bouton s'inverse.

## Étape 2.6 — (Optionnel) Indicateur visuel sur les cartes favorites

Toujours dans le `ForEach` de `RecipeListView`, ajoutez un overlay sur la carte :

```swift
.overlay(alignment: .topTrailing) {
    if recipe.isFavorite {
        Image(systemName: "heart.fill")
            .foregroundStyle(.pink)
            .padding(8)
            .background(.thinMaterial, in: Circle())
            .padding(12)
    }
}
```

Maintenant, après un swipe favori, un cœur rose apparaît dans le coin supérieur droit de la carte.

## Étape 2.7 — Tester l'enchaînement

Lancez (`Cmd + R`) et :

1. Faites un swipe gauche-droite sur la « Tarte aux pommes ».
2. Cliquez sur « Favori ».
3. Un cœur rose doit apparaître sur la carte.
4. Refaire un swipe → maintenant le bouton dit « Retirer ».

## ✅ Critères de validation 3.2

- [ ] `RecipeStore.swift` existe avec `@Observable` + `final class`.
- [ ] `ContentView` détient le store via `@State private var store = RecipeStore()`.
- [ ] `RecipeListView` reçoit le store via `@Bindable var store`.
- [ ] Le swipe action appelle `store.toggleFavorite(recipe.id)`.
- [ ] Le cœur s'affiche / se retire sur les cartes favorisées.

---

# Exercice 3.3 — Barre de recherche fonctionnelle

> ⏱ **45 minutes** • Objectif : ajouter une vraie barre de recherche iOS qui filtre la liste par titre ET par ingrédient, avec un état vide propre.

## Étape 3.1 — Ajouter la query au store

Ouvrez `RecipeStore.swift`. Ajoutez une property :

```swift
@Observable
final class RecipeStore {
    var recipes: [Recipe]
    var query: String = ""        // ← AJOUTER

    init(recipes: [Recipe] = MockData.sample) {
        self.recipes = recipes
    }

    func toggleFavorite(_ id: UUID) {
        guard let index = recipes.firstIndex(where: { $0.id == id }) else { return }
        recipes[index].isFavorite.toggle()
    }
}
```

## Étape 3.2 — Computed property `filtered`

Ajoutez après `toggleFavorite`, dans la même class :

```swift
var filtered: [Recipe] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return recipes }

    return recipes.filter { recipe in
        recipe.title.localizedCaseInsensitiveContains(trimmed)
        ||
        recipe.ingredients.contains { ingredient in
            ingredient.name.localizedCaseInsensitiveContains(trimmed)
        }
    }
}
```

**À comprendre** :
- Une **computed property** est recalculée à chaque accès. Pas de cache, pas de désynchronisation.
- `trimmingCharacters(in: .whitespacesAndNewlines)` enlève les espaces parasites.
- `localizedCaseInsensitiveContains` ignore la casse ET les accents.
- Le `||` fait que la recherche matche soit le titre, soit n'importe quel ingrédient.

## Étape 3.3 — Wrapper la List dans une NavigationStack

Dans `RecipeListView`, entourez votre `List` par une `NavigationStack` :

```swift
var body: some View {
    NavigationStack {                          // ← AJOUTER
        List {
            ForEach(store.filtered) { recipe in   // ← store.recipes → store.filtered
                // ... inchangé ...
            }
        }
        .listStyle(.plain)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Recettes")            // ← AJOUTER
    }                                           // ← FERMER
}
```

**À comprendre** :
- `.searchable()` ne fonctionne QUE dans une `NavigationStack` (ou `NavigationSplitView`).
- `navigationTitle` ajoute le grand titre « Recettes » en haut.
- `store.filtered` au lieu de `store.recipes` : on affiche maintenant la liste filtrée.

## Étape 3.4 — Ajouter .searchable

Toujours dans la `NavigationStack`, après le `.navigationTitle`, ajoutez :

```swift
.searchable(
    text: $store.query,
    placement: .navigationBarDrawer(displayMode: .always),
    prompt: "Rechercher une recette ou un ingrédient"
)
```

**À comprendre** :
- `text: $store.query` : le `$` crée un Binding sur la propriété `query` du store. Quand l'utilisateur tape, `query` change automatiquement.
- `.navigationBarDrawer(displayMode: .always)` : la barre est toujours visible, même quand on scrolle. Sans ce paramètre, elle se cache au scroll vers le bas.
- `prompt:` est le placeholder grisé dans la barre.

Lancez la Preview : une barre de recherche apparaît sous le titre. Tapez « pomme » → seule la tarte aux pommes reste visible. Tapez « champignon » → seul le risotto reste.

## Étape 3.5 — État vide quand aucun résultat

Si l'utilisateur cherche quelque chose qui n'existe pas, la liste devient vide. iOS 17+ fournit une vue dédiée pour ça : `ContentUnavailableView`.

Ajoutez en bas du `body`, juste après `.searchable(...)` :

```swift
.overlay {
    if store.filtered.isEmpty {
        ContentUnavailableView.search(text: store.query)
    }
}
```

**À comprendre** :
- `.overlay { ... }` superpose une vue par-dessus.
- `ContentUnavailableView.search(text:)` est le format officiel iOS pour « aucun résultat ». Elle reprend automatiquement le texte de la requête.
- Si `store.query` est vide, on n'a pas vraiment besoin de l'overlay car la liste affiche tout.

Vous pouvez préciser :

```swift
.overlay {
    if store.filtered.isEmpty && !store.query.isEmpty {
        ContentUnavailableView.search(text: store.query)
    }
}
```

## Étape 3.6 — Tester la recherche dans le simulateur

Lancez (`Cmd + R`) et essayez :

1. Tapez « pomme » → la tarte aux pommes apparaît.
2. Tapez « POMME » → même résultat (insensible à la casse).
3. Tapez « pommée » → même résultat (insensible aux accents grâce à `localized…`).
4. Tapez « zzz » → écran « Aucun résultat ».
5. Effacez la requête → toutes les recettes reviennent.

## Étape 3.7 — Code final attendu (extraits)

`RecipeStore.swift` :

```swift
import Foundation
import Observation

@Observable
final class RecipeStore {
    var recipes: [Recipe]
    var query: String = ""

    init(recipes: [Recipe] = MockData.sample) {
        self.recipes = recipes
    }

    var filtered: [Recipe] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return recipes }
        return recipes.filter { recipe in
            recipe.title.localizedCaseInsensitiveContains(trimmed)
            ||
            recipe.ingredients.contains { ingredient in
                ingredient.name.localizedCaseInsensitiveContains(trimmed)
            }
        }
    }

    func toggleFavorite(_ id: UUID) {
        guard let index = recipes.firstIndex(where: { $0.id == id }) else { return }
        recipes[index].isFavorite.toggle()
    }
}
```

`RecipeListView.swift` (structure complète) :

```swift
import SwiftUI

struct RecipeListView: View {
    @Bindable var store: RecipeStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.filtered) { recipe in
                    RecipeCardView(recipe: recipe)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16,
                                                  bottom: 8, trailing: 16))
                        .listRowBackground(Color(.systemGroupedBackground))
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                store.toggleFavorite(recipe.id)
                            } label: {
                                Label(recipe.isFavorite ? "Retirer" : "Favori",
                                      systemImage: recipe.isFavorite
                                                   ? "heart.slash" : "heart")
                            }
                            .tint(.pink)
                        }
                        .overlay(alignment: .topTrailing) {
                            if recipe.isFavorite {
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(.pink)
                                    .padding(8)
                                    .background(.thinMaterial, in: Circle())
                                    .padding(12)
                            }
                        }
                }
            }
            .listStyle(.plain)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Recettes")
            .searchable(text: $store.query,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Rechercher une recette ou un ingrédient")
            .overlay {
                if store.filtered.isEmpty && !store.query.isEmpty {
                    ContentUnavailableView.search(text: store.query)
                }
            }
        }
    }
}

#Preview {
    RecipeListView(store: RecipeStore())
}
```

## ✅ Critères de validation 3.3

- [ ] `RecipeStore` a maintenant `var query: String` et `var filtered: [Recipe]`.
- [ ] `RecipeListView` est wrappé dans `NavigationStack` avec un `navigationTitle`.
- [ ] Une barre de recherche apparaît sous le titre.
- [ ] La recherche est insensible à la casse et aux accents.
- [ ] La recherche matche le titre OU le nom des ingrédients.
- [ ] Quand aucun résultat n'est trouvé, on voit `ContentUnavailableView.search`.

---

# Bonus — Pour les plus rapides

## Bonus A — Section « Favoris » en haut

Faire en sorte que les recettes favorites apparaissent toutes en haut, dans une section séparée. Indice : utiliser `Section` dans la `List`.

```swift
List {
    Section("Favoris") {
        ForEach(store.filtered.filter(\.isFavorite)) { recipe in
            // …
        }
    }
    Section("Toutes") {
        ForEach(store.filtered.filter { !$0.isFavorite }) { recipe in
            // …
        }
    }
}
```

## Bonus B — Compteur dynamique

Sous le `navigationTitle`, afficher « 5 recettes / 12 » qui change avec le filtrage. Indice : utiliser `.toolbar` avec un `ToolbarItem(placement: .principal)` qui contient un `VStack` avec titre + sous-titre.

## Bonus C — Trier par durée

Ajouter un menu dans la toolbar qui propose « Par titre » / « Par durée » / « Par difficulté ». Stocker l'ordre choisi dans une property `@State` de `RecipeListView`, puis trier `filtered` avant de l'afficher.

## Bonus D — Persistance simple en UserDefaults

Quand on ferme et rouvre l'app, les favoris sont perdus. Fix temporaire : sauvegarder les `id` des recettes favorites dans `UserDefaults`, et les restaurer dans l'`init` du store. (Solution propre en séance 6 avec SwiftData.)

---

# FAQ — Problèmes courants

### « Cannot find type 'RecipeStore' in scope »

`RecipeStore.swift` n'est pas dans la cible. Cliquez dessus, ouvrez le File Inspector (panneau de droite), et cochez `MyRecipes` sous **Target Membership**.

### « .searchable() doesn't appear »

`.searchable()` ne fonctionne QUE si la `List` est entourée d'une `NavigationStack`. Vérifiez que vous avez bien wrappé.

### « La barre de recherche disparaît au scroll »

Par défaut iOS la cache. Pour la rendre permanente : `.searchable(text: $store.query, placement: .navigationBarDrawer(displayMode: .always), ...)`.

### « Le swipeAction ne s'affiche pas »

Vérifiez que vous swipez DEPUIS le bord de l'écran (et pas au milieu de la carte). Un swipe court depuis le bord gauche révèle le bouton ; un swipe long déclenche directement l'action.

### « ContentUnavailableView est introuvable »

C'est un type ajouté en iOS 17. Vérifiez la version cible du projet : Project → Build Settings → iOS Deployment Target → 17.0 minimum.

### « Le cœur ne s'inverse pas immédiatement »

Vérifiez que vous appelez `store.toggleFavorite(recipe.id)` et non pas une mutation locale d'une copie. La modification doit se faire SUR le store, pas sur la variable `recipe` capturée par le `ForEach`.

### « ForEach me dit que la collection a changé d'identifiants »

Probablement parce que `Recipe` n'est pas correctement `Identifiable`, ou parce que vous créez de nouveaux `UUID` à chaque accès. Le `id: UUID = UUID()` doit être stocké dans le `struct` (pas recalculé).

---

# Pour aller plus loin

À la fin de cette séance, vous savez :

- Manipuler `@State` (état local) et `@Binding` (état partagé).
- Créer une class `@Observable` et l'utiliser via `@State` + `@Bindable`.
- Afficher une collection avec `List` + `ForEach` + `Identifiable`.
- Ajouter des actions de swipe natives iOS.
- Mettre en place une recherche fonctionnelle avec `.searchable()` en une ligne.
- Calculer du contenu filtré à la volée via une computed property.
- Gérer l'état vide avec `ContentUnavailableView`.

**Préparation pour la séance 4** : pensez à ce qui se passe quand on tape sur une carte. Aujourd'hui rien ne se passe. La séance 4 introduit la **navigation** : tap → vue détail.

Préparez aussi votre maquette mentale d'une « vue détail » : que voulez-vous afficher pour une recette quand on l'ouvre ? Image plein écran ? Liste d'ingrédients ? Étapes de préparation numérotées ?

Bon travail ! 🎉
