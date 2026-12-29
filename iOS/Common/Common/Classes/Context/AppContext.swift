//
//  AppContext.swift
//  AgoraEntScenarios
//
//  Created by wushengtao on 2022/10/18.
//

import Foundation
import FirebaseCore

@objc public class AppContext: NSObject {
    @objc public static let shared: AppContext = .init()
    
    public let termsOfServiceUrl: String = "https://www.agora.io/en/terms-of-service/"
    public let privacyUrl: String = "https://www.agora.io/en/privacy-policy/"
    public var latencyDataReportPageBaseUrl: String {
        if _baseServerUrl.contains("staging") {
            return "https://staging-convoai-global.la3.agoralab.co/reports/"
        }
        if _baseServerUrl.contains("dev") {
            return "https://dev-convoai-global.la3.agoralab.co/reports/"
        }
        if _baseServerUrl.contains("test") {
            return "https://testing-convoai-global.la3.agoralab.co/reports/"
        }
        return "https://conversational-ai.agora.io/reports/"
    }
    public let personalReportInfoUrl: String = "https://fullapp.oss-cn-beijing.aliyuncs.com/convoai/personal_info/manifest-dev/ConvoAI/index.html"
    public let sharedInfoUrl: String = "https://fullapp.oss-cn-beijing.aliyuncs.com/convoai/libraries.html"
    public let logoffUrl: String = "https://console.shengwang.cn/settings/security"
    
    public let isGlobal = true
    private var _isOpenSource: Bool = false
    private var _appId: String = ""
    private var _certificate: String = ""
    private var _baseServerUrl: String = ""
    private var _environments: [[String : String]] = []
    
    private var _basicAuthKey: String = ""
    private var _basicAuthSecret: String = ""
    private var _llmUrl: String = ""
    private var _llmApiKey: String = ""
    private var _llmSystemMessages: [[String: Any]] = []
    private var _llmParams: [String: Any] = [:]
    private var _ttsVendor: String = ""
    private var _ttsParams: [String: Any] = [:]
    private var firebaseIsStarted: Bool = false
    
    public var isAgreeLicense: Bool = false {
        willSet {
            if !newValue {
                return
            }
            
            if firebaseIsStarted {
                return
            }
            
            setupFirebase()
        }
    }
    
    override init() {
        super.init()
        if UserCenter.shared.isLogin() {
            setupFirebase()
        }
    }
    
    @objc public var appId: String {
        get { return _appId }
        set { _appId = newValue }
    }
    
    @objc public var certificate: String {
        get { return _certificate }
        set { _certificate = newValue }
    }
    
    @objc public var baseServerUrl: String {
        get { return _baseServerUrl }
        set { _baseServerUrl = newValue }
    }
    
    public func toolboxRequestURL(_ path: String) -> String {
        return ToolboxURL.join(baseServerUrl, path)
    }

    @objc public var environments: [[String : String]] {
        get { return _environments }
    }
    
    private func setupFirebase() {
#if DEBUG
        print("debug mode")
#else
        FirebaseApp.configure()
        firebaseIsStarted = true
#endif
    }
    
    public func loadInnerEnvironment() {
        if let bundlePath = Bundle.main.path(forResource: "Common", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath),
           let environmentsPath = bundle.path(forResource: "dev_env_config", ofType: "json"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: environmentsPath)),
           let environments = try? JSONDecoder().decode([String: [[String: String]]].self, from: data) {
            _environments = environments["global"] ?? []
            if (appId.isEmpty) {
                if let matchingEnvironment = _environments.first(where: { $0["toolbox_server_host"] == _baseServerUrl }) {
                    _appId = matchingEnvironment["rtc_app_id"] ?? ""
                    _certificate = matchingEnvironment["rtc_app_certificate"] ?? ""
                    _baseServerUrl = matchingEnvironment["toolbox_server_host"] ?? ""
                } else {
                    _appId = _environments.first?["rtc_app_id"] ?? ""
                    _certificate = _environments.first?["rtc_app_certificate"] ?? ""
                    _baseServerUrl = _environments.first?["toolbox_server_host"] ?? ""
                }
            }
        }
    }
    
    public func loadLocalPreset() -> Data? {
        if let bundlePath = Bundle.main.path(forResource: "Common", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath),
           let localPresetPath = bundle.path(forResource: "local_preset", ofType: "json"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: localPresetPath)) {
            return data
        }
        
        return nil
    }
    
    @objc public var basicAuthKey: String {
        get { return _basicAuthKey }
        set { _basicAuthKey = newValue }
    }
    
    @objc public var basicAuthSecret: String {
        get { return _basicAuthSecret }
        set { _basicAuthSecret = newValue }
    }
    
    @objc public var llmUrl: String {
        get { return _llmUrl }
        set { _llmUrl = newValue }
    }
    
    @objc public var llmApiKey: String {
        get { return _llmApiKey }
        set { _llmApiKey = newValue }
    }
    
    @objc public var llmSystemMessages: [[String: Any]] {
        get { return _llmSystemMessages }
        set { _llmSystemMessages = newValue }
    }
    
    @objc public var llmParams: [String: Any] {
        get { return _llmParams }
        set { _llmParams = newValue }
    }
    
    @objc public var ttsVendor: String {
        get { return _ttsVendor }
        set { _ttsVendor = newValue }
    }
    
    @objc public var ttsParams: [String: Any] {
        get { return _ttsParams }
        set { _ttsParams = newValue }
    }
    
    @objc public var isOpenSource: Bool {
        get { return _isOpenSource }
        set { _isOpenSource = newValue }
    }
    
}
