
import SwiftUI

struct MainTabView: View {

    let user: AppUser
    let onSignOut: () -> Void

    private let accentColor = Color(
        red: 23 / 255,
        green: 105 / 255,
        blue: 170 / 255
    )

    var body: some View {

        TabView {

            CatalogView()
                .tabItem {
                    Label("Каталог", systemImage: "car.side")
                }

            FavoritesView()
                .tabItem {
                    Label("Избранное", systemImage: "heart")
                }

            CreateAdView()
                .tabItem {
                    Label("Разместить", systemImage: "plus.circle")
                }

            ProfileView(
                user: user,
                onSignOut: onSignOut
            )
            .tabItem {
                Label("Профиль", systemImage: "person")
            }
        }
        .tint(accentColor)
    }
}
