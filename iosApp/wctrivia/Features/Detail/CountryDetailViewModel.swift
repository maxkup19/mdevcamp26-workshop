import Foundation
import Combine
import Shared

@MainActor
final class CountryDetailViewModel: ObservableObject {

	enum ViewState {
		case content(CountryDetail)
		case error(String)
		case loading
	}

	@Published private(set) var viewState: ViewState = .loading

    func load(code: String) async {
		guard case .loading = viewState else { return }
        do {
			viewState = .content(try await WCApi.detail(code: code))
        } catch {
			viewState = .error(error.localizedDescription)
        }
    }
}
