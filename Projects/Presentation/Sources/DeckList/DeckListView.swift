import SwiftUI

/// Deck 목록 화면. 앱의 첫 화면이다.
public struct DeckListView: View {
    @State private var viewModel: DeckListViewModel
    private let makeDeckDetailViewModel: (DeckListUiState.Row) -> DeckDetailViewModel

    /// - Parameter makeDeckDetailViewModel: 행을 눌러 들어갈 Deck 상세 화면의 ViewModel을 만든다.
    public init(
        viewModel: DeckListViewModel,
        makeDeckDetailViewModel: @escaping (DeckListUiState.Row) -> DeckDetailViewModel
    ) {
        _viewModel = State(initialValue: viewModel)
        self.makeDeckDetailViewModel = makeDeckDetailViewModel
    }

    public var body: some View {
        NavigationStack {
            List(viewModel.uiState.rows) { row in
                NavigationLink(value: row) { Text(row.displayTitle) }
                    .accessibilityIdentifier(AccessibilityID.DeckList.row(row.id))
                    .swipeActions { rowActions(for: row) }
            }
            .navigationDestination(for: DeckListUiState.Row.self) { row in
                DeckDetailView(viewModel: makeDeckDetailViewModel(row))
            }
            .overlay { emptyState }
            .navigationTitle(Text("문제모음", bundle: .module))
            .toolbar { addButton }
            .sheet(isPresented: isEditorPresented) { editorSheet }
            .confirmationDialog(
                Text("‘\(viewModel.uiState.pendingDeletion?.displayTitle ?? "")’ 문제모음을 삭제할까요?", bundle: .module),
                isPresented: isDeletionPending,
                titleVisibility: .visible,
                presenting: viewModel.uiState.pendingDeletion
            ) { row in
                deletionActions(for: row)
            } message: { _ in
                Text("카드와 학습 기록도 함께 삭제되며 되돌릴 수 없습니다.", bundle: .module)
            }
            .alert(failureTitle, isPresented: isFailurePresented) {
                Button { viewModel.dismissFailure() } label: { Text("확인", bundle: .module) }
            }
            .task { await viewModel.load() }
        }
    }

    // MARK: - 목록

    @ViewBuilder
    private func rowActions(for row: DeckListUiState.Row) -> some View {
        Button { viewModel.requestDelete(id: row.id) } label: {
            Label { Text("삭제", bundle: .module) } icon: { Image(systemName: "trash") }
        }
        .tint(.red)
        .accessibilityIdentifier(AccessibilityID.DeckList.deleteButton)

        Button { viewModel.startRenaming(id: row.id) } label: {
            Label { Text("이름 바꾸기", bundle: .module) } icon: { Image(systemName: "pencil") }
        }
        .tint(.orange)
        .accessibilityIdentifier(AccessibilityID.DeckList.renameButton)
    }

    @ViewBuilder
    private var emptyState: some View {
        if viewModel.uiState.rows.isEmpty {
            ContentUnavailableView {
                Label { Text("문제모음이 없습니다", bundle: .module) } icon: { Image(systemName: "rectangle.stack") }
            } description: {
                Text("+ 버튼을 눌러 첫 문제모음을 만들어 보세요.", bundle: .module)
            }
            .accessibilityIdentifier(AccessibilityID.DeckList.emptyState)
        }
    }

    private var addButton: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button { viewModel.startCreating() } label: {
                Label { Text("새 문제모음", bundle: .module) } icon: { Image(systemName: "plus") }
            }
            .accessibilityIdentifier(AccessibilityID.DeckList.addButton)
        }
    }

    // MARK: - 입력 시트

    private var isEditorPresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.editor != nil },
            set: { isPresented in if !isPresented { viewModel.cancelEditor() } }
        )
    }

    @ViewBuilder
    private var editorSheet: some View {
        if let editor = viewModel.uiState.editor {
            DeckEditorSheet(
                editor: editor,
                onTitleChange: viewModel.updateEditorTitle,
                onSave: { Task { await viewModel.saveEditor() } },
                onCancel: viewModel.cancelEditor
            )
        }
    }

    // MARK: - 삭제 확인

    private var isDeletionPending: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.pendingDeletion != nil },
            set: { isPresented in if !isPresented { viewModel.cancelDelete() } }
        )
    }

    @ViewBuilder
    private func deletionActions(for row: DeckListUiState.Row) -> some View {
        Button(role: .destructive) { Task { await viewModel.confirmDelete(id: row.id) } } label: {
            Text("삭제", bundle: .module)
        }
        .accessibilityIdentifier(AccessibilityID.DeckList.confirmDeleteButton)

        Button(role: .cancel) { viewModel.cancelDelete() } label: { Text("취소", bundle: .module) }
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
        case .load: Text("문제모음을 불러오지 못했습니다.", bundle: .module)
        case .save: Text("문제모음을 저장하지 못했습니다.", bundle: .module)
        case .delete: Text("문제모음을 삭제하지 못했습니다.", bundle: .module)
        case nil: Text(verbatim: "")
        }
    }
}
