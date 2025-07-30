//
//  APIClient.swift
//  Kordiis
//
//  Created by Ignacio Arias on 16/07/2025.
//

import UIKit
import Combine

struct APIClient {

    static var environment: Environment {
        return .dev
//        #if DEV
//            return .dev
//        #else
//            return .prod
//        #endif
    }

    static var BASE_URL: String {
        return environment.rawValue
    }

    enum Environment: String {
        case dev = "https://kordiis.xanthops.com/api/v1/"
        case prod = "https://kordiis.com/api/v1/"
    }

}

protocol APIRequest {
    associatedtype ResponseType: Codable

    var method      : HTTPMethod        { get }
    var path        : String            { get }
    var headers     : [String : String] { get }
    var parameters  : [String : Any?]?  { get }
    var log         : Bool              { get }
}

extension APIRequest {
    var method        : HTTPMethod          { return .get }
    var parameters    : [String: Any?]?     { return nil }
    var headers       : [String: String]    { return [:] }
    var log           : Bool                { return true }

    func dispatch(completion: @escaping (Result<ResponseType, Error>) -> Void) {
        guard let url = URL(string: path.contains("http") ? path : APIClient.BASE_URL + path) else {
            completion(.failure(URLError(.badURL)))
            return
        }

        let params = parameters?.normalized ?? [:]
        var urlRequest: URLRequest

        if method == .get {
            var components = URLComponents(string: APIClient.BASE_URL + path)!
            if path.contains("http") {
                components = URLComponents(string: path)!
            }

            components.queryItems = params.compactMap { (key, value) in
                URLQueryItem(name: key, value: "\(value ?? "")")
            }

            urlRequest = URLRequest(url: components.url!)

        } else {
            urlRequest = URLRequest(url: url)
            urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: params, options: [])
        }

        urlRequest.httpMethod = method.rawValue

        var headers = self.headers
        headers["Content-Type"] = headers["Content-Type"] ?? "application/json"

        if let accessToken = User.current?.accessToken {
            headers["Authorization"] = "\(accessToken)"
        }

        urlRequest.allHTTPHeaderFields = headers

        #if DEBUG
//        print(headers)
        logRequest(params: params)
        #endif
        
        let task = URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(URLError(.badServerResponse)))
                    return
                }
                
                #if DEBUG
                self.logResponse(data: data ?? Data(), response: httpResponse)
                #endif
                
                guard 200...299 ~= httpResponse.statusCode else {
                    if let data = data {
                        let errorDecoder = JSONDecoder()
                        if let apiError = try? errorDecoder.decode(APIError.self, from: data) {
                            completion(.failure(apiError))
                        } else {
                            completion(.failure(URLError(.badServerResponse)))
                        }
                    } else {
                        completion(.failure(URLError(.badServerResponse)))
                    }
                    return
                }
                
                do {
                    if let data = data {
                        let decodedResponse = try JSONDecoder().decode(ResponseType.self, from: data)
                        completion(.success(decodedResponse))
                    } else {
                        completion(.failure(URLError(.badServerResponse)))
                    }
                } catch {
                    completion(.failure(error))
                }
            }
        }
        
        task.resume()
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
    case put = "PUT"
    case patch = "PATCH"
}

extension Dictionary where Key == String, Value == Any? {
    var normalized: [String: Any?] {
        var normalizedDictionary = [String: Any]()
        for (key, value) in self {
            if let _value = value, _value as? String != "" || !(_value is String) {
                normalizedDictionary[key] = _value
            }
        }
        return normalizedDictionary
    }
}

final class APIError: Error, Codable, Hashable {
    var code: String?
    var error: String?
    var message: [String]?
  
    var type: ErrorCode {
        ErrorCode(rawValue: code ?? "") ?? .generic
    }
    
    enum ErrorCode: String, CaseIterable {
        case generic                    = ""
        case expiredToken               = "UNAUTHORIZED"
        case usernameAlreadyRegistered  = "username already registered"
        case emailAlreadyRegistered     = "EMAIL_ALREADY_IN_USE"
        case usedTicket                 = "the ticket is used"
        case userNotFound               = "user not found"
        case wrongCredentials           = "WRONG_CREDENTIALS"
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(error)
    }
    
    static func == (lhs: APIError, rhs: APIError) -> Bool {
        lhs.error == rhs.error
    }
}

final class GenericResponse: Codable {
    var detail: String?
    var message: [String]?
    var statusCode: Int?
    var code: String?
}
