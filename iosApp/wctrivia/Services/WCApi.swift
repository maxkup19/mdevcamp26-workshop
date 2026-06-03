import Foundation
import Shared

enum WCApi {

	enum Error: Swift.Error {
		case invalidURL
	}

	private static let baseURLComponents = {
		var components = URLComponents()
		components.scheme = "https"
		components.host = "workshop-backend-smoky.vercel.app"
		components.path = "/api"
		return components
	}()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    static func main() async throws -> HomeData {
		var urlComponents = baseURLComponents
		urlComponents.path.append("/main")
		guard let url = urlComponents.url else {
			throw Error.invalidURL
		}
        let (data, _) = try await URLSession.shared.data(from: url)
        return try decoder.decode(HomeDataDTO.self, from: data).toShared()
    }

    static func detail(code: String) async throws -> CountryDetail {
		var urlComponents = baseURLComponents
		urlComponents.path.append("/detail")
		urlComponents.queryItems = [
			URLQueryItem(name: "code", value: code)
		]
		guard let url = urlComponents.url else {
			throw Error.invalidURL
		}

        let (data, _) = try await URLSession.shared.data(from: url)
        return try decoder.decode(CountryDetailDTO.self, from: data).toShared()
    }
}

// MARK: - Network DTOs
//
// The shared (KMP) domain models are not `Decodable`, so the iOS networking
// layer still decodes JSON into these private Swift DTOs and maps them onto
// the shared types. In Session 2 the whole networking stack moves to KMP and
// these go away.

private struct HomeDataDTO: Decodable {
	let header: String
	let title: String
	let subtitle: String
	let kickoff: Date
	let stadium: String
	let groups: [WcGroupDTO]

	func toShared() -> HomeData {
		HomeData(
			header: header,
			title: title,
			subtitle: subtitle,
			kickoffMs: Int64(kickoff.timeIntervalSince1970 * 1000),
			stadium: stadium,
			groups: groups.map { $0.toShared() }
		)
	}
}

private struct WcGroupDTO: Decodable {
	let name: String
	let countries: [CountryDTO]

	func toShared() -> WcGroup {
		WcGroup(name: name, countries: countries.map { $0.toShared() })
	}
}

private struct CountryDTO: Decodable {
	let code: String
	let name: String
	let ranking: Int
	let appearances: Int
	let flagUrl: String?

	func toShared() -> Country {
		Country(
			code: code,
			name: name,
			ranking: Int32(ranking),
			appearances: Int32(appearances),
			flagUrl: flagUrl
		)
	}
}

private struct GroupTeamDTO: Decodable {
	let name: String
	let flagUrl: String?

	func toShared() -> GroupTeam {
		GroupTeam(name: name, flagUrl: flagUrl)
	}
}

private struct CountryDetailDTO: Decodable {
	let group: String
	let code: String
	let name: String
	let nick: String
	let appearances: Int
	let best: String
	let ranking: Int
	let topScorer: String
	let star: String
	let moment: String
	let fact: String
	let groupCountries: [GroupTeamDTO]
	let flagUrl: String?

	func toShared() -> CountryDetail {
		CountryDetail(
			group: group,
			code: code,
			name: name,
			nick: nick,
			appearances: Int32(appearances),
			best: best,
			ranking: Int32(ranking),
			topScorer: topScorer,
			star: star,
			moment: moment,
			fact: fact,
			groupCountries: groupCountries.map { $0.toShared() },
			flagUrl: flagUrl
		)
	}
}
