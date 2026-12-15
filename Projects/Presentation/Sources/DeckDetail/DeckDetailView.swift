import SwiftUI

/// Deck 상세 화면. Deck의 카드를 보여주고 추가·수정·삭제·순서 변경을 한다.
public struct DeckDetailView: View {
    @State private var viewModel: DeckDetailViewModel

    public init(viewModel: DeckDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            ForEach(viewModel.uiState.rows) { row in
                cardRow(row)
            }
            .onMove { source, destination in
                Task { await viewModel.move(fromOffsets: source, toOffset: destination) }
            }
        }
        .overlay { emptyState }
        .navigationTitle(Text(verbatim: viewModel.uiState.title))
        .toolbar { toolbarContent }
        .sheet(isPresented: isEditorPresented) { editorSheet }
        .alert(failureTitle, isPresented: isFailurePresented) {
            Button { viewModel.dismissFailure() } label: { Text("확인", bundle: .module) }
        }
        .task { await viewModel.load() }
    }

    // MARK: - 목록

    private func cardRow(_ row: DeckDetailUiState.Row) -> some View {
        Button { viewModel.startEditing(id: row.id) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(row.question)
                    .font(.headline)
                Text(row.answer)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .tint(.primary)
        .accessibilityIdentifier(AccessibilityID.DeckDetail.row(row.id))
        .swipeActions {
            Button { Task { await viewModel.delete(id: row.id) } } label: {
                Label { Text("삭제", bundle: .module) } icon: { Image(systemName: "trash") }
            }
            .tint(.red)
            .accessibilityIdentifier(AccessibilityID.DeckDetail.deleteButton)
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.uiState.rows.isEmpty {
            ContentUnavailableView {
                Label { Text("카드가 없습니다", bundle: .module) } icon: { Image(systemName: "rectangle.on.rectangle") }
            } description: {
                Text("+ 버튼을 눌러 첫 카드를 만들어 보세요.", bundle: .module)
            }
            .accessibilityIdentifier(AccessibilityID.DeckDetail.emptyState)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            EditButton()
                .accessibilityIdentifier(AccessibilityID.DeckDetail.editButton)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button { viewModel.startAdding() } label: {
                Label { Text("새 카드", bundle: .module) } icon: { Image(systemName: "plus") }
            }
            .accessibilityIdentifier(AccessibilityID.DeckDetail.addButton)
        }
    }

    // MARK: - 입력 시트

    private var isEditorPresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.editor != nil },
            set: { isPresented in
                if !isPresented { Task { await viewModel.editorDidClose() } }
            }
        )
    }

    @ViewBuilder
    private var editorSheet: some View {
        if let editorViewModel = viewModel.makeCardEditorViewModel() {
            CardEditorSheet(viewModel: editorViewModel)
        }
    }

    // MARK: - 실패 알림

    private var isFailurePresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.failure != nil },
            set: { isPresented in if !isPresented { viewModel.dismissFailure() } }
        )
    }

    private var failureTitle: Text {
        switch viewModel.uiState.failure {
        case .load: Text("카드를 불러오지 못했습니다.", bundle: .module)
        case .delete: Text("카드를 삭제하지 못했습니다.", bundle: .module)
        case .reorder: Text("카드 순서를 저장하지 못했습니다.", bundle: .module)
        case nil: Text(verbatim: "")
        }
    }
}
