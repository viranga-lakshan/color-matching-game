import SwiftUI
internal import Combine

struct LevelThreeView: View {
    var onComplete: () -> Void

    @State private var tiles: [Tile] = []
    @State private var firstIndex: Int? = nil
    @State private var matches = 0
    @State private var timeLeft = 60

    let colors: [Color] = [.red,.green,.blue,.orange,.purple,.pink,.yellow,.teal]

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    func setup() {
        tiles = (colors + colors).shuffled().map { Tile(color: $0) }
        matches = 0
        timeLeft = 60
    }

    func tap(_ index: Int) {
        guard timeLeft > 0, !tiles[index].isMatched else { return }
        tiles[index].isRevealed = true

        if let first = firstIndex {
            if tiles[first].color == tiles[index].color {
                tiles[first].isMatched = true
                tiles[index].isMatched = true
                matches += 1
                if matches == 8 { onComplete() }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    tiles[first].isRevealed = false
                    tiles[index].isRevealed = false
                }
            }
            firstIndex = nil
        } else {
            firstIndex = index
        }
    }

    var body: some View {
        VStack {
            Text("Level 3 ⏱ \(timeLeft)")
                .font(.largeTitle)

            LazyVGrid(columns: Array(repeating: .init(.fixed(70)), count: 4)) {
                ForEach(tiles.indices, id: \.self) { i in
                    Rectangle()
                        .fill(tiles[i].isRevealed || tiles[i].isMatched ? tiles[i].color : .gray)
                        .frame(width: 70, height: 70)
                        .onTapGesture { tap(i) }
                }
            }
        }
        .onAppear { setup() }
        .onReceive(timer) { _ in
            if timeLeft > 0 { timeLeft -= 1 }
        }
    }
}

