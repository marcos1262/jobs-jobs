import SwiftUI
import DomainModels
import UIComponents
import ViewModels

struct JobsListPage: View {

    private let listUiState: JobsListViewModel.UiState
    private let onItemTapped: ((Job) -> Void)?
    private let onAboutThisAppSelected: (() -> Void)?
    private let onReachListEnd: (() -> Void)?

    init(listUiState: JobsListViewModel.UiState,
         onItemTapped: ((Job) -> Void)? = nil,
         onAboutThisAppSelected: (() -> Void)? = nil,
         onReachListEnd: (() -> Void)? = nil) {
        self.listUiState = listUiState
        self.onItemTapped = onItemTapped
        self.onAboutThisAppSelected = onAboutThisAppSelected
        self.onReachListEnd = onReachListEnd
    }

    var body: some View {
        switch listUiState {
        case .loading:
            ProgressIndicator(isLoading: true)
        case .error:
            EmptyView()
        case .ready(let state):
            JobsListView(state: state,
                         onItemTapped: onItemTapped,
                         onAboutThisAppSelected: onAboutThisAppSelected,
                         onReachListEnd: onReachListEnd)
        }
    }
}

struct JobListPage_Previews: PreviewProvider {
    static var previews: some View {
        let jobs = [
            Job(title: "iOS Engineer"),
            Job(title: "Data Scientist"),
            Job(title: "Product Designer")
        ]
        let state = JobsListViewModel.UiReadyState(jobs: jobs,
                                                   isMoreDataAvailable: true,
                                                   paginationState: .loading)
        JobsListPage(listUiState: .ready(state))
    }
}
