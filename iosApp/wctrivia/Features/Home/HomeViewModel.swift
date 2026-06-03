import Foundation
import Combine
import Shared

@MainActor
final class HomeViewModel: ObservableObject {

	enum ViewState {
		case content(HomeData)
		case error(String)
		case loading
	}

	@Published private(set) var viewState: ViewState = .loading

    func load() async {
		guard case .loading = viewState else { return }
        do {
			viewState = .content(try await WCApi.main())
        } catch {
			viewState = .error(error.localizedDescription)
        }
    }

    func reload() async {
		viewState = .loading
        await load()
    }
}
