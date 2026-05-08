//
//  HelloView.swift
//  MyRecipes — Séance 2, exercice 2.1
//
//  Vue d'accueil simple : icône + titres + bouton.
//  Sert d'échauffement aux fondamentaux SwiftUI.
//

import SwiftUI

struct HelloView: View {

    var body: some View {
        VStack(spacing: 24) {

            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            Text("Bienvenue dans MyRecipes")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)

            Text("Découvrez et partagez vos recettes préférées")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button("Continuer") { }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .padding()
    }
}

#Preview {
    HelloView()
}

#Preview("Mode sombre") {
    HelloView()
        .preferredColorScheme(.dark)
}
