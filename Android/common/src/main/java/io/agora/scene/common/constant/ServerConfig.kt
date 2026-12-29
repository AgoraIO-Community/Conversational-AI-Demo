package io.agora.scene.common.constant

import com.google.gson.annotations.SerializedName
import io.agora.scene.common.net.ApiManager
import io.agora.scene.common.net.ToolboxUrl

data class EnvConfig(
    @SerializedName("env_name")
    var envName: String = "",
    @SerializedName("toolbox_server_host")
    var toolboxServerHost: String = "",
    @SerializedName("rtc_app_id")
    var rtcAppId: String = "",
    @SerializedName("rtc_app_certificate")
    var rtcAppCertificate: String = ""
)

object ServerConfig {

    private const val CONVOAI_REPORT_PROD = "https://conversational-ai.agora.io/"
    private const val CONVOAI_REPORT_STAGING = "https://staging-convoai-global.la3.agoralab.co/"
    private const val CONVOAI_REPORT_DEV = "https://dev-convoai-global.la3.agoralab.co/"
    private const val CONVOAI_REPORT_TESTING = "https://testing-convoai-global.la3.agoralab.co/"

    @JvmStatic
    val termsOfServicesUrl: String
        get() {
            return "https://www.agora.io/en/terms-of-service/"
        }

    @JvmStatic
    val privacyPolicyUrl: String
        get() {
            return "https://www.agora.io/en/privacy-policy/"
        }

    @JvmStatic
    val ssoProfileUrl : String
        get() {
            return "https://sso.agora.io/profile"
        }

    @JvmStatic
    val convoAiReportBaseUrl: String
        get() {
            return when {
                toolBoxUrl.contains("test") -> CONVOAI_REPORT_TESTING
                toolBoxUrl.contains("staging") -> CONVOAI_REPORT_STAGING
                toolBoxUrl.contains("dev") -> CONVOAI_REPORT_DEV
                else -> CONVOAI_REPORT_PROD
            }
        }

    @JvmStatic
    fun getConvoAiReportUrl(agentId: String): String {
        return "${convoAiReportBaseUrl.trimEnd('/')}/reports/$agentId"
    }

    @JvmStatic
    var appVersionName: String = ""
        private set

    @JvmStatic
    var appVersionCode: Int = 0
        private set

    @JvmStatic
    var envName: String = ""
        private set

    @JvmStatic
    var toolBoxUrl: String = ""
        private set

    fun toolboxRequestUrl(path: String): String = ToolboxUrl.join(toolBoxUrl, path)

    @JvmStatic
    val serviceVersion = "v5"

    @JvmStatic
    var rtcAppId: String = ""
        private set

    @JvmStatic
    var rtcAppCert: String = ""
        private set

    @JvmStatic
    var labTestingVid: String = ""
        private set

    private val buildEnvConfig: EnvConfig = EnvConfig()

    val isBuildEnv: Boolean get() = buildEnvConfig.toolboxServerHost == toolBoxUrl

    fun initBuildConfig(
        toolboxHost: String,
        rtcAppId: String,
        rtcAppCert: String,
        appVersionName: String,
        appVersionCode: Int
    ) {
        this.appVersionName = appVersionName
        this.appVersionCode = appVersionCode
        buildEnvConfig.apply {
            this.toolboxServerHost = toolboxHost
            this.rtcAppId = rtcAppId
            this.rtcAppCertificate = rtcAppCert
        }
        reset()
    }

    fun detectEnvName(config: List<EnvConfig>) {
        if (buildEnvConfig.envName.isEmpty()) {
            config.find {
                it.toolboxServerHost == buildEnvConfig.toolboxServerHost && it.rtcAppId == buildEnvConfig.rtcAppId
            }?.envName?.also {
                buildEnvConfig.envName = it
                val isSameEnv = buildEnvConfig.toolboxServerHost == toolBoxUrl &&
                        buildEnvConfig.rtcAppId == rtcAppId
                if (isSameEnv){
                    envName = it
                }
            }
        }
    }

    fun updateDebugConfig(debugConfig: EnvConfig) {
        this.envName = debugConfig.envName
        this.toolBoxUrl = debugConfig.toolboxServerHost
        this.rtcAppId = debugConfig.rtcAppId
        this.rtcAppCert = debugConfig.rtcAppCertificate
        ApiManager.setBaseURL(toolBoxUrl)
    }

    fun updateLabTestingConfig(appId: String, vid: String) {
        this.rtcAppId = appId
        this.labTestingVid = vid
    }

    fun reset() {
        envName = buildEnvConfig.envName
        toolBoxUrl = buildEnvConfig.toolboxServerHost
        rtcAppId = buildEnvConfig.rtcAppId
        rtcAppCert = buildEnvConfig.rtcAppCertificate
        ApiManager.setBaseURL(toolBoxUrl)
    }
}