import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class DARKTECHWATCHFACEApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        LicenseService.initialize();
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new DarkTechWatchView() ];
    }

    // New app settings have been received so trigger a UI update
    function onSettingsChanged() as Void {
        LicenseService.onSettingsChanged();
        WatchUi.requestUpdate();
    }

}

function getApp() as DARKTECHWATCHFACEApp {
    return Application.getApp() as DARKTECHWATCHFACEApp;
}