//
//  LogsManager.swift
//  testSwiftUIminiApp
//
//  Created by Kateryna Gumenna on 04/12/2026.
//

import Foundation
import os.log

typealias LM = LogsManager

class LogsManager {
    static func log(
        _ type: CustomLogType,
        data: Any,
        error: Error? = nil,
        module: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        let logType: OSLogType = type.osLogType == .info ? .default : type.osLogType
        
        let shortFileName = URL(string: module)?.lastPathComponent ?? "---"
        let functionName = function.replacingOccurrences(of: "()", with: "")
        let lineName = String(line)
        let category = "\(shortFileName) - \(functionName) - line \(lineName)"
        
        let logger = Logger(subsystem: "testSwiftUIminiApp", category: category)
        logger.log(level: logType, "\n \(type.osLogType.icon, privacy: .public)  \(String(describing: data), privacy: .public) \n\n ")
        
        let userInfo: [String : Any] = [
            "AppModule" : "\(shortFileName)",
            "AppFunction" : "\(functionName)",
            "AppLine" : "\(lineName)",
            "AppInfo": "\(data)"
        ]
        
        if let error {
            CrashlyticsManager.sendLog(error: error, userInfo: userInfo)
        }
        
        if type == .error && error == nil {
            let error = NSError(domain: category, code: 0, userInfo: userInfo) as Error
            CrashlyticsManager.sendLog(error: error, userInfo: userInfo)
        }
    }
    
}

fileprivate extension OSLogType {
    var icon: String {
        switch self {
        case .info: "ℹ️"
        case .error: "⚠️"
        case .debug: "🐞"
        case .fault: "🔥"
        default: "ℹ️"
        }
    }
}

enum CustomLogType {
    case info
    case error
    case debug
    
    var osLogType: OSLogType {
        switch self {
        case .info: .info
        case .error: .error
        case .debug: .debug
        }
    }
}
