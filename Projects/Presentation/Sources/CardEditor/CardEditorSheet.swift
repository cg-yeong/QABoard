import SwiftUI

/// 카드를 추가하거나 고치는 시트. 추가 모드에서는 저장한 뒤 칸을 비워 다음 카드를 받는다.
struct CardEditorSheet: View {
    private enum Field {
        case question
        case answer
    }

    @State private var viewModel: CardEditorViewModel
    /// 입력 중인 질문·정답. 바뀔 때마다 ViewModel에 알린다.
    @State private var question: String
    @State private var answer: String
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss

    init(viewModel: CardEditorViewModel) {
        _viewModel = State(initialValue: viewModel)
        _question = State(initialValue: viewModel.uiState.question)
        _answer = State(initialValue: viewModel.uiState.answer)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(text: $question, axis: .vertical) { Text("질문", bundle: .module) }
                        .lineLimit(1...6)
                        .focused($focusedField, equals: .question)
                        .accessibilityIdentifier(AccessibilityID.CardEditor.questionField)
                } header: {
                    Text("질문", bundle: .module)
                }
                Section {
                    TextField(text: $answer, axis: .vertical) { Text("정답", bundle: .module) }
                        .lineLimit(1...6)
                        .focused($focusedField, equals: .answer)
                        .accessibilityIdentifier(AccessibilityID.CardEditor.answerField)
                } header: {
                    Text("정답", bundle: .module)
                } footer: {
                    addedCountText
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .onAppear { focusedField = .question }
            .onChange(of: question) { _, newValue in viewModel.updateQuestion(newValue) }
            .onChange(of: answer) { _, newValue in viewModel.updateAnswer(newValue) }
            .onChange(of: viewModel.uiState.addedCount) { startNextCard() }
            .onChange(of: viewModel.uiState.isFinished) { _, isFinished in if isFinished { dismiss() } }
            .alert(Text("카드를 저장하지 못했습니다.", bundle: .module), isPresented: isFailurePresented) {
                Button { viewModel.dismissFailure() } label: { Text("확인", bundle: .module) }
            }
        }
    }

    private var isAdding: Bool {
        if case .add = viewModel.mode { true } else { false }
    }

    private var navigationTitle: Text {
        isAdding ? Text("새 카드", bundle: .module) : Text("카드 수정", bundle: .module)
    }

    @ViewBuilder
    private var addedCountText: some View {
        if isAdding, viewModel.uiState.addedCount > 0 {
            Text("\(viewModel.uiState.addedCount)장 추가함", bundle: .module)
                .accessibilityIdentifier(AccessibilityID.CardEditor.addedCount)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button { viewModel.close() } label: { Text("닫기", bundle: .module) }
                .accessibilityIdentifier(AccessibilityID.CardEditor.closeButton)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button { Task { await viewModel.save() } } label: {
                isAdding ? Text("추가", bundle: .module) : Text("저장", bundle: .module)
            }
            .disabled(!viewModel.uiState.canSave)
            .accessibilityIdentifier(AccessibilityID.CardEditor.saveButton)
        }
    }

    /// 추가한 뒤 비워진 칸을 화면에도 반영하고 질문부터 다시 입력받는다.
    private func startNextCard() {
        question = viewModel.uiState.question
        answer = viewModel.uiState.answer
        focusedField = .question
    }

    private var isFailurePresented: Binding<Bool> {
        Binding(
            get: { viewModel.uiState.failure != nil },
            set: { isPresented in if !isPresented { viewModel.dismissFailure() } }
        )
    }
}
