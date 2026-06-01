import Foundation

class ApiService: ObservableObject {
    static let shared = ApiService()
    private let baseUrl = "http://localhost:3000/api"
    
    private init() {}
    
    private func fetch<T: Decodable>(endpoint: String, params: [String: String]? = nil) async throws -> T {
        var components = URLComponents(string: baseUrl + endpoint)
        if let params = params {
            components?.queryItems = params.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        
        guard let url = components?.url else {
            throw ApiError.invalidUrl
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, 
              (200...299).contains(httpResponse.statusCode) else {
            throw ApiError.invalidResponse
        }
        
        let apiResponse = try JSONDecoder().decode(ApiResponse<T>.self, from: data)
        
        guard apiResponse.success else {
            throw ApiError.apiError(apiResponse.error ?? "Unknown error")
        }
        
        guard let resultData = apiResponse.data else {
            throw ApiError.noData
        }
        
        return resultData
    }
    
    func getSites() async throws -> [Site] {
        let rawSites: [[String: Any]] = try await fetch(endpoint: "/sites")
        return rawSites.compactMap { dict in
            guard let index = dict["index"] as? Int,
                  let name = dict["name"] as? String,
                  let domain = dict["domain"] as? String else {
                return nil
            }
            return Site(index: index, name: name, domain: domain)
        }
    }
    
    func getHomeData(site: Int = 0) async throws -> [HomeSection] {
        let rawSections: [[String: Any]] = try await fetch(endpoint: "/home", params: ["site": String(site)])
        return rawSections.compactMap { dict in
            guard let title = dict["title"] as? String,
                  let hasMore = dict["hasMore"] as? Bool,
                  let dataType = dict["dataType"] as? String,
                  let vodItemType = dict["vodItemType"] as? String,
                  let items = dict["items"] as? [[String: Any]] else {
                return nil
            }
            
            let vodItems = items.compactMap { itemDict in
                guard let title = itemDict["title"] as? String,
                      let url = itemDict["url"] as? String,
                      let img = itemDict["img"] as? String else {
                    return nil
                }
                return VodItem(
                    title: title,
                    url: url,
                    img: img,
                    episodes: itemDict["episodes"] as? String,
                    tags: nil
                )
            }
            
            return HomeSection(
                title: title,
                hasMore: hasMore,
                more: dict["more"] as? String,
                dataType: dataType,
                vodItemType: vodItemType,
                items: vodItems
            )
        }
    }
    
    func search(keyword: String, page: Int = 1, site: Int = 0) async throws -> [VodItem] {
        let rawItems: [[String: Any]] = try await fetch(
            endpoint: "/search", 
            params: ["keyword": keyword, "page": String(page), "site": String(site)]
        )
        
        return rawItems.compactMap { dict in
            guard let title = dict["title"] as? String,
                  let url = dict["url"] as? String,
                  let img = dict["img"] as? String else {
                return nil
            }
            return VodItem(title: title, url: url, img: img, episodes: nil, tags: nil)
        }
    }
    
    func getDetails(url: String, site: Int = 0) async throws -> VodDetails {
        let dict: [String: Any] = try await fetch(endpoint: "/details", params: ["url": url, "site": String(site)])
        
        guard let title = dict["title"] as? String,
              let img = dict["img"] as? String,
              let url = dict["url"] as? String,
              let tagTitles = dict["tagTitles"] as? [String],
              let tagUrls = dict["tagUrls"] as? [String],
              let updateTime = dict["updateTime"] as? String,
              let score = dict["score"] as? String,
              let introduction = dict["introduction"] as? String,
              let dramasListRaw = dict["dramasList"] as? [[String: Any]],
              let recommendListRaw = dict["recommendList"] as? [[String: Any]] else {
            throw ApiError.parseError
        }
        
        let dramasList = dramasListRaw.compactMap { dramaDict in
            guard let listTitle = dramaDict["listTitle"] as? String,
                  let dramasItemListRaw = dramaDict["dramasItemList"] as? [[String: Any]] else {
                return nil
            }
            
            let dramasItemList = dramasItemListRaw.compactMap { itemDict in
                guard let index = itemDict["index"] as? Int,
                      let title = itemDict["title"] as? String,
                      let url = itemDict["url"] as? String,
                      let selected = itemDict["selected"] as? Bool else {
                    return nil
                }
                return DramaItem(index: index, title: title, url: url, selected: selected)
            }
            
            return DramaList(listTitle: listTitle, dramasItemList: dramasItemList)
        }
        
        let recommendList = recommendListRaw.compactMap { recDict in
            guard let title = recDict["title"] as? String,
                  let img = recDict["img"] as? String,
                  let url = recDict["url"] as? String else {
                return nil
            }
            return RecommendItem(title: title, img: img, url: url)
        }
        
        return VodDetails(
            title: title,
            img: img,
            url: url,
            tagTitles: tagTitles,
            tagUrls: tagUrls,
            updateTime: updateTime,
            score: score,
            introduction: introduction,
            dramasList: dramasList,
            recommendList: recommendList
        )
    }
    
    func getPlayUrl(url: String, site: Int = 0) async throws -> [PlayUrl] {
        let rawItems: [[String: Any]] = try await fetch(endpoint: "/playurl", params: ["url": url, "site": String(site)])
        
        return rawItems.compactMap { dict in
            guard let url = dict["url"] as? String,
                  let type = dict["type"] as? String else {
                return nil
            }
            return PlayUrl(url: url, type: type)
        }
    }
    
    func getClassificationOptions(site: Int = 0) async throws -> [ClassificationOption] {
        let rawOptions: [[String: Any]] = try await fetch(endpoint: "/classification", params: ["site": String(site)])
        
        return rawOptions.compactMap { dict in
            guard let classificationTitle = dict["classificationTitle"] as? String,
                  let multipleChoices = dict["multipleChoices"] as? Bool,
                  let index = dict["index"] as? Int,
                  let itemListRaw = dict["itemList"] as? [[String: Any]] else {
                return nil
            }
            
            let itemList = itemListRaw.compactMap { itemDict in
                guard let title = itemDict["title"] as? String,
                      let value = itemDict["value"] as? String,
                      let isAll = itemDict["isAll"] as? Bool else {
                    return nil
                }
                return ClassificationItem(title: title, value: value, isAll: isAll)
            }
            
            return ClassificationOption(
                classificationTitle: classificationTitle,
                multipleChoices: multipleChoices,
                index: index,
                itemList: itemList
            )
        }
    }
    
    func getClassificationList(params: [String], site: Int = 0) async throws -> [VodItem] {
        let paramsJson = try JSONSerialization.data(withJSONObject: params)
        let paramsString = String(data: paramsJson, encoding: .utf8)
        
        let rawItems: [[String: Any]] = try await fetch(
            endpoint: "/classification/list", 
            params: ["params": paramsString ?? "", "site": String(site)]
        )
        
        return rawItems.compactMap { dict in
            guard let title = dict["title"] as? String,
                  let url = dict["url"] as? String,
                  let img = dict["img"] as? String else {
                return nil
            }
            return VodItem(
                title: title,
                url: url,
                img: img,
                episodes: nil,
                tags: dict["tags"] as? [String]
            )
        }
    }
}

enum ApiError: LocalizedError {
    case invalidUrl
    case invalidResponse
    case noData
    case parseError
    case apiError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidUrl: return "Invalid URL"
        case .invalidResponse: return "Invalid response"
        case .noData: return "No data"
        case .parseError: return "Parse error"
        case .apiError(let message): return message
        }
    }
}
