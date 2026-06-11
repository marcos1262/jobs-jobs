import Combine
import DomainModels
import Logic

public final class JobsListViewModel: ObservableObject {

    @Published public var state: UiState = .loading
    @Published public var navigationDestination: Job?
    @Published public var error: JobsListError? = nil

    private var cancellables = Set<AnyCancellable>()
    private let logic: JobsListLogic

    public init(logic: JobsListLogic) {
        self.logic = logic
        setupBindings()
        onPageLoaded()
    }

    public func onJobSelected(_ job: Job) {
        navigationDestination = job
    }

    public func onReachListEnd() {
        logic.onReachListEnd()
    }

    // MARK: Private methods

    private func setupBindings() {
        logic.$jobsList
            .sink(receiveValue: { [weak self] state in
                guard let state = state else { return }
                self?.state = .ready(state)
            })
            .store(in: &cancellables)
    }

    private func onPageLoaded() {
        logic.getJobsList()
            .handleEvents(receiveSubscription: { [weak self] _ in
                self?.state = .loading
            }, receiveCancel: { [weak self] in
                self?.state = .error(error: .notAvailable)
            })
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.state = .error(error: error)
                }
            }, receiveValue: { _ in })
            .store(in: &cancellables)
    }
}

// MARK: - State

public extension JobsListViewModel {

    enum UiState: Equatable {
        case loading
        case error(error: JobsListError)
        case ready(UiReadyState)
    }

    struct UiReadyState: Equatable {
        public let jobs: [Job]
        public let isMoreDataAvailable: Bool
        public let paginationState: UiPaginationState

        public init(jobs: [Job],
                    isMoreDataAvailable: Bool,
                    paginationState: UiPaginationState) {
            self.jobs = jobs
            self.isMoreDataAvailable = isMoreDataAvailable
            self.paginationState = paginationState
        }
    }

    enum UiPaginationState: Equatable {
        case loading
        case error
        case ready
    }
}
