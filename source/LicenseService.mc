using Toybox.Application;
using Toybox.Background;
using Toybox.Communications;
import Toybox.Lang;
using Toybox.System;
using Toybox.Time;
using Toybox.WatchUi;

(:background)
class LicenseBackgroundDelegate extends System.ServiceDelegate {
    const SUPABASE_FUNCTION_URL = "https://dtelfgihrzbenxhtnrso.supabase.co/functions/v1/verify-license";
    const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImR0ZWxmZ2locnpiZW54aHRucnNvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTExMTM2MzMsImV4cCI6MjEwNjY4OTYzM30.fHAU_Q9iNdpk-trzMSbGwoWEz6sUC0iOOoofiKNSyaY";

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var licenseKey = Application.Properties.getValue("licenseKey");
        if (!(licenseKey instanceof String) || licenseKey.length() == 0) {
            Background.exit(null);
            return;
        }

        var headers = {
            "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON,
            "apikey" => SUPABASE_ANON_KEY,
            "Authorization" => "Bearer " + SUPABASE_ANON_KEY
        };
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => headers,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON,
            :context => licenseKey
        };
        Communications.makeWebRequest(
            SUPABASE_FUNCTION_URL,
            {"licenseKey" => licenseKey},
            options,
            method(:onResponse)
        );
    }

    function onResponse(responseCode as Number, data as Dictionary or String or Null, licenseKey as Object) as Void {
        var valid = false;
        if (responseCode != 200) {
            System.println("License verification failed with HTTP status " + responseCode.toString());
        } else if (data instanceof Dictionary) {
            var flag = data["valid"];
            if (flag instanceof Boolean) {
                valid = flag;
            } else {
                System.println("License verification returned an invalid response");
            }
        } else {
            System.println("License verification returned an invalid response");
        }
        Background.exit({"licenseKey" => licenseKey, "valid" => valid});
    }
}

module LicenseService {
    var _isPremium = false;
    var _lastLicenseKey = "";

    function isPremium() as Boolean {
        return _isPremium;
    }

    function initialize() as Void {
        var storedValue = Application.Storage.getValue("licenseIsPremium");
        _lastLicenseKey = currentLicenseKey();
        var verifiedKey = Application.Storage.getValue("verifiedLicenseKey");
        updatePremium(storedValue == true && _lastLicenseKey.length() > 0 && verifiedKey == _lastLicenseKey);
        scheduleVerification();
    }

    function onSettingsChanged() as Void {
        var licenseKey = currentLicenseKey();
        if (licenseKey == _lastLicenseKey) {
            return;
        }

        _lastLicenseKey = licenseKey;
        updatePremium(false);
        scheduleVerification();
    }

    function currentLicenseKey() as String {
        var value = Application.Properties.getValue("licenseKey") as Object?;
        if (!(value instanceof String)) {
            return "";
        }
        return value;
    }

    function updatePremium(value as Boolean) as Void {
        var changed = _isPremium != value;
        _isPremium = value;
        Application.Storage.setValue("licenseIsPremium", value);
        Application.Storage.setValue("verifiedLicenseKey", value ? currentLicenseKey() : "");
        Application.Properties.setValue("isPremium", value);
        if (changed) {
            WatchUi.requestUpdate();
        }
    }

    function scheduleVerification() as Void {
        if (_lastLicenseKey.length() == 0) {
            Background.deleteTemporalEvent();
            return;
        }

        var lastEvent = Background.getLastTemporalEventTime();
        var nextEvent = lastEvent == null ? Time.now() : lastEvent.add(new Time.Duration(5 * 60));
        Background.registerForTemporalEvent(nextEvent);
    }

    function onBackgroundData(data) as Void {
        if (!(data instanceof Dictionary) || data["licenseKey"] != currentLicenseKey()) {
            return;
        }

        var valid = data["valid"] == true;
        System.println(valid ? "License verified: Pro" : "License verification: Free");
        updatePremium(valid);
    }
}
