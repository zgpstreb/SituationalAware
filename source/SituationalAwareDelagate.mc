using Toybox.WatchUi;

class SituationalAwareDelegate
    extends WatchUi.WatchFaceDelegate {

    private var _view;

    function initialize(view) {

        WatchFaceDelegate.initialize();

        _view = view;
    }

    function onPress(clickEvent) {

        var coordinates = clickEvent.getCoordinates();

        if (_view.isTimeRegion(
                coordinates[0],
                coordinates[1])) {

            _view.cycleDisplayMode();

            return true;
        }

        return false;
    }
}