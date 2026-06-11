import SwiftUI
import Utils
import DomainModels
import UIComponents
import ViewModels

struct JobsListView: View {

    private let state: JobsListViewModel.UiReadyState

    private let onItemTapped: ((Job) -> Void)?
    private let onAboutThisAppSelected: (() -> Void)?
    private let onReachListEnd: (() -> Void)?

    init(state: JobsListViewModel.UiReadyState,
         onItemTapped: ((Job) -> Void)? = nil,
         onAboutThisAppSelected: (() -> Void)? = nil,
         onReachListEnd: (() -> Void)? = nil) {
        self.state = state
        self.onItemTapped = onItemTapped
        self.onAboutThisAppSelected = onAboutThisAppSelected
        self.onReachListEnd = onReachListEnd
    }

    var lastRowView: some View {
        Group {
            switch state.paginationState {
            case .loading:
                ProgressView()
            case .ready:
                EmptyView()
            case .error:
                Text("Error on loading more items")
            }
        }
        .frame(height: 50)
        .onAppear {
            onReachListEnd?()
        }
    }

    var body: some View {
        List {
            ForEach(state.jobs, id: \.self) { job in
                Text(job.title).onTapGesture {
                    onItemTapped?(job)
                }
            }
        }
        .listStyle(.grouped)
        .navigationBarTitle("Jobs")
        .toolbar {
            Button(action: {
                onAboutThisAppSelected?()
            }) {
                Image(systemName: "info.circle")
            }
        }
        if state.isMoreDataAvailable {
            lastRowView
        }
    }
}

struct JobsListView_Previews: PreviewProvider {
    static var previews: some View {
        let jobs = [
            Job(title: "iOS Engineer"),
            Job(title: "Data Scientist"),
            Job(title: "Product Designer")
        ]
        let state = JobsListViewModel.UiReadyState(jobs: jobs,
                                                   isMoreDataAvailable: true,
                                                   paginationState: .loading)
        return JobsListView(state: state)
            .environment(\.locale, .init(identifier: "es"))
    }
}
