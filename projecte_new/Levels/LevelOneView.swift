import SwiftUI

struct LevelOneView: View {
    var onComplete: () -> Void

    @State private var tiles: [Tile] = []
    @State private var firstIndex: Int? = nil
    @State private var matches = 0

    let colors: [Color] = [.red, .green, .blue, .orange]

    func setup() {
        var list = colors + colors
        list.append(.purple) // odd tile
        list.shuffle()
        tiles = list.map { Tile(color: $0) }
        matches = 0
    }

    func tap(_ index: Int) {
        guard !tiles[index].isMatched else { return }
        tiles[index].isRevealed = true

        if let first = firstIndex {
            if tiles[first].color == tiles[index].color {
                tiles[first].isMatched = true
                tiles[index].isMatched = true
                matches += 1
                if matches == 4 { onComplete() }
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
            Text("Level 1")
                .font(.largeTitle)

            LazyVGrid(columns: Array(repeating: .init(.fixed(80)), count: 3)) {
                ForEach(tiles.indices, id: \.self) { i in
                    Rectangle()
                        .fill(tiles[i].isRevealed || tiles[i].isMatched ? tiles[i].color : .gray)
                        .frame(width: 80, height: 80)
                        .onTapGesture { tap(i) }
                }
            }
        }
        .onAppear { setup() }
    }
}

