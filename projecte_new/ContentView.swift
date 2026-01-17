import SwiftUI

struct Tile: Identifiable {
    let id = UUID()
    var color: Color
    var isRevealed: Bool = false
    var isMatched: Bool = false // Added to keep matched tiles visible
}

struct ContentView: View {
    private let gridSize = 3
    // We need 4 pairs (8 tiles) + 1 extra tile for a 3x3 grid
    private let palette: [Color] = [.red, .green, .blue, .orange]
    
    @State private var tiles: [Tile] = [] // Flattened array is easier for 3x3
    @State private var firstSelectionIndex: Int? = nil
    @State private var secondSelectionIndex: Int? = nil
    @State private var score: Int = 0
    @State private var isProcessing: Bool = false
    
    func resetGame() {
        var newColors: [Color] = []
        // Create 4 pairs
        for i in 0..<4 {
            newColors.append(palette[i])
            newColors.append(palette[i])
        }
        // Add the 9th tile (the odd one out)
        newColors.append(.purple)
        
        // Shuffle the colors
        newColors.shuffle()
        
        // Map to Tile objects
        tiles = newColors.map { Tile(color: $0) }
        
        firstSelectionIndex = nil
        secondSelectionIndex = nil
        score = 0
        isProcessing = false
    }
    
    func select(index: Int) {
        // Prevent clicking if processing, if tile is already revealed/matched, or clicking same tile
        if isProcessing || tiles[index].isRevealed || tiles[index].isMatched { return }
        
        tiles[index].isRevealed = true
        
        if let firstIndex = firstSelectionIndex {
            // Second selection made
            secondSelectionIndex = index
            isProcessing = true
            
            if tiles[firstIndex].color == tiles[index].color {
                // MATCH FOUND
                score += 1
                tiles[firstIndex].isMatched = true
                tiles[index].isMatched = true
                
                // Reset selection without hiding tiles
                firstSelectionIndex = nil
                secondSelectionIndex = nil
                isProcessing = false
            } else {
                // NO MATCH
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    tiles[firstIndex].isRevealed = false
                    tiles[index].isRevealed = false
                    firstSelectionIndex = nil
                    secondSelectionIndex = nil
                    isProcessing = false
                }
            }
        } else {
            // First selection made
            firstSelectionIndex = index
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            VStack {
                Text("Color Match — Basic")
                    .font(.largeTitle)
                    .bold()
                Text("Score: \(score)")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text("Match the colors before time runs out!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top)

            // Grid Layout
            let columns = Array(repeating: GridItem(.fixed(90), spacing: 10), count: gridSize)
            
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(0..<tiles.count, id: \.self) { index in
                        Button {
                            select(index: index)
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(tiles[index].isRevealed || tiles[index].isMatched ? tiles[index].color : Color.gray.opacity(0.3))
                                    .frame(width: 90, height: 90)
                                    .shadow(radius: 2)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: tiles[index].isRevealed)
                                if !tiles[index].isRevealed && !tiles[index].isMatched {
                                    Text("?")
                                        .font(.system(size: 30, weight: .bold))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(isProcessing)
                    }
                }
                .padding(16)
            }
            .padding(.horizontal)
            
            Spacer()
            
            Button(action: resetGame) {
                Text("New Game")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(15)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 30)
        }
        .onAppear {
            resetGame()
        }
    }
}

#Preview {
    ContentView()
}

