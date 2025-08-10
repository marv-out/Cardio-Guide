import SwiftUI

struct SearchView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Text("Search Content")
                    .font(.headline)
                
                Spacer()
            }
            .navigationTitle("Search")
        }
    }
}
