import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

(:background)
class DARKTECHWATCHFACEApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        LicenseService.initialize();
        return [ new DarkTechWatchView() ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        LicenseService.onSettingsChanged();
        WatchUi.requestUpdate();
    }

    function onBackgroundData(data as Application.PersistableType) as Void {
        LicenseService.onBackgroundData(data);
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new LicenseBackgroundDelegate()];
    }

}

function getApp() as DARKTECHWATCHFACEApp {
    return Application.getApp() as DARKTECHWATCHFACEApp;
}