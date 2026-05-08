//
//  ContentView.swift
//  MyRecipes — Séance 2, exercice 2.3
//
//  Galerie scrollable de RecipeCardView.
//  Affiche les 5 recettes de MockData.
//

import SwiftUI

struct ContentView: View {

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // En-tête
                VStack(alignment: .leading, spacing: 4) {
                    Text("MyRecipes")
                        .font(.system(size: 36, weight: .bold, design: .rounded))

                    Text("\(MockData.sample.count) recettes à explorer")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.top, 24)

                // Galerie de cartes
                VStack(spacing: 16) {
                    ForEach(MockData.sample) { recipe in
                        RecipeCardView(recipe: recipe)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    ContentView()
}

#Preview("Mode sombre") {
    ContentView()
        .preferredColorScheme(.dark)
}
