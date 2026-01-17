import SwiftUI

enum GameLevel: Int {
    case level1 = 1
    case level2 = 2
    case level3 = 3
    case finished
}

struct ContentView: View {
    @State private var currentLevel: GameLevel = .level1

    var body: some View {
        switch currentLevel {
        case .level1:
            LevelOneView {
                currentLevel = .level2
            }

        case .level2:
            LevelTwoView {
                currentLevel = .level3
            }

        case .level3:
            LevelThreeView {
                currentLevel = .finished
            }

        case .finished:
            VStack(spacing: 20) {
                Text("🎉 You Win!")
                    .font(.largeTitle)
                    .bold()

                Button("Play Again") {
                    currentLevel = .level1
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

