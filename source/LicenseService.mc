using Toybox.Application;
using Toybox.Communications;
import Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

class LicenseResponseHandler {
    function onResponse(responseCode, data, context) as Void {
        LicenseService.onLicenseResponse(responseCode, data, context);
    }
}

module LicenseService {
    const SUPABASE_FUNCTION_URL = "https://YOUR_PROJECT_REF.supabase.co/functions/v1/verify-license";
    const SUPABASE_ANON_KEY = "REPLACE_WITH_SUPABASE_ANON_KEY";

    var _isPremium = false;
    var _lastLicenseKey = "";
    var _requestToken = 0;
    var _responseHandler = new LicenseResponseHandler();

    function isPremium() as Boolean {
        return _isPremium;
    }

    function initialize() as Void {
        var storedValue = Application.Storage.getValue("licenseIsPremium");
        _isPremium = storedValue == true;
        _lastLicenseKey = currentLicenseKey();
        _requestToken += 1;
        updatePremium(false);
        verifyLicense(_lastLicenseKey, _requestToken);
    }

    function onSettingsChanged() as Void {
        var licenseKey = currentLicenseKey();
        if (licenseKey == _lastLicenseKey) {
            return;
        }

        _lastLicenseKey = licenseKey;
        _requestToken += 1;
        updatePremium(false);
        verifyLicense(licenseKey, _requestToken);
    }

    function currentLicenseKey() as String {
        var value = Application.Properties.getValue("licenseKey");
        if (value == null) {
            return "";
        }
        return value as String;
    }

    function updatePremium(value as Boolean) as Void {
        var changed = _isPremium != value;
        _isPremium = value;
        Application.Storage.setValue("licenseIsPremium", value);
        Application.Properties.setValue("isPremium", value);
        if (changed) {
            WatchUi.requestUpdate();
        }
    }

    function verifyLicense(licenseKey as String, token as Number) as Void {
        if (licenseKey.length() == 0) {
            return;
        }
        if (!isConfigured()) {
            System.println("Supabase license verification is not configured.");
            return;
        }

        var headers = {
            "Content-Type" => Communications.REQUEST_CONTENT_TYPE_URL_ENCODED,
            "apikey" => SUPABASE_ANON_KEY,
            "Authorization" => "Bearer " + SUPABASE_ANON_KEY
        };
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => headers,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON,
            :context => token
        };
        var parameters = {"licenseKey" => licenseKey};
        Communications.makeWebRequest(
            SUPABASE_FUNCTION_URL,
            parameters,
            options,
            _responseHandler.method(:onResponse)
        );
    }

    function isConfigured() as Boolean {
        return SUPABASE_FUNCTION_URL != "https://YOUR_PROJECT_REF.supabase.co/functions/v1/verify-license"
            && SUPABASE_ANON_KEY != "REPLACE_WITH_SUPABASE_ANON_KEY";
    }

    function onLicenseResponse(responseCode, data, context) as Void {
        if (context != _requestToken) {
            return;
        }

        var isValid = false;
        if (responseCode == 200 && data instanceof Dictionary) {
            isValid = data["valid"] == true;
        } else {
            System.println("License verification failed with HTTP status " + responseCode.toString());
        }
        updatePremium(isValid);
    }
}
