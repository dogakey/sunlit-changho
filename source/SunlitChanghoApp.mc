import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class SunlitChanghoApp extends Application.AppBase {

    private var mView as SunlitChanghoView? = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new SunlitChanghoView();
        mView = view;
        return [ view ];
    }

    // Label language changed in Garmin Connect: apply on the next frame
    function onSettingsChanged() as Void {
        if (mView != null) {
            mView.onSettingsChanged();
        }
    }
}

function getApp() as SunlitChanghoApp {
    return Application.getApp() as SunlitChanghoApp;
}
