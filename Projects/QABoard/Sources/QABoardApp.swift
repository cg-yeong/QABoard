import Presentation
import SwiftUI

@main
struct QABoardApp: App {
    private let container: AppContainer

    init() {
        let storage = AppContainer.storage(for: ProcessInfo.processInfo.arguments)
        do {
            container = try AppContainer(storage: storage)
        } catch {
            fatalError("저장소를 열 수 없습니다: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            DeckListView(viewModel: container.makeDeckListViewModel()) { row in
                container.makeDeckDetailViewModel(deckID: row.id, title: row.displayTitle)
            }
        }
    }
}
