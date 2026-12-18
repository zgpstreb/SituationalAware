using Toybox.Activity;
using Toybox.Graphics;
using Toybox.Position;
using Toybox.Sensor;
using Toybox.Time;
using Toybox.Timer;
using Toybox.WatchUi;

enum ExplorerPage { SKY, COMPASS, ELEVATION, WEATHER, HEALTH, LOCATION }

class ExplorerView extends WatchUi.View {
    private var _titles = ["Sun & Moon", "Compass", "Altitude", "Weather", "Health", "GPS location"];
    private var _page = SKY;
    private var _detail = false;
    private var _height = 0;
    private var _panels = new DetailPanels();
    private var _location = new FaceLocation();
    private var _solar = new SolarService();
    private var _lunar = new LunarService();
    private var _graph = new AltitudeGraph();
    private var _timer = new Timer.Timer();
    private var _deadline = null;
    private var _status = "";
    private var _fix;
    private var _source;
    private var _minute;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        _minute = null;
        schedule();
    }

    function onHide() {
        _timer.stop();
        stopGps("");
    }

    function schedule() {
        _timer.stop();
        if (_detail) {
            var interval = (_page == SKY || _page == COMPASS) ? 500 : 1000;
            _timer.start(method(:tick), interval, true);
        }
        WatchUi.requestUpdate();
    }

    function tick() {
        if (_deadline != null && Time.now().value() >= _deadline) {
            stopGps("Timed out");
        }
        WatchUi.requestUpdate();
    }

    function move(delta) {
        stopGps("");
        var count = _titles.size();
        _page = (_page + count + delta) % count;
        schedule();
        return true;
    }

    function back() {
        if (!_detail) { return false; }
        stopGps("");
        _detail = false;
        schedule();
        return true;
    }

    function tap(y) {
        if (!_detail) {
            if (y < _height * 40 / 100) { return move(-1); }
            if (y > _height * 60 / 100) { return move(1); }
        } else if (_page != LOCATION || y < _height * 65 / 100) {
            return back();
        }
        return selectPage();
    }

    function selectPage() {
        if (!_detail) {
            _detail = true;
            _minute = null;
            schedule();
        } else if (_page == LOCATION) {
            if (_deadline != null) {
                stopGps("Cancelled");
            } else {
                _deadline = Time.now().value() + 60;
                _status = "Searching";
                try {
                    Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:receiveFix));
                } catch (e) {
                    _deadline = null;
                    _status = "GPS unavailable";
                }
            }
            WatchUi.requestUpdate();
        } else {
            return back();
        }
        return true;
    }

    function stopGps(message) {
        if (_deadline != null) {
            _deadline = null;
            Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
        }
        _status = message;
    }

    function receiveFix(info as Position.Info) as Void {
        if (_deadline == null || info.accuracy < Position.QUALITY_USABLE ||
            !_location.valid(info.position)) { return; }
        var now = Time.now().value();
        _fix = info.position;
        _source = "LAST ";
        _minute = now / 60;
        stopGps(_location.saveFix(_fix, now) ? "Fix saved" : "Fix in memory");
        WatchUi.requestUpdate();
    }

    function label(dc, percent, font, value, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/2, _height*percent/100, font, value,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onUpdate(dc) {
        _height = dc.getHeight();
        _panels.size(dc);
        var white = Graphics.COLOR_WHITE;
        var accent = 0x55CCFF;
        var small = Graphics.FONT_XTINY;
        dc.setColor(white, Graphics.COLOR_BLACK);
        dc.clear();
        if (!_detail) {
            var n = _titles.size();
            label(dc, 15, small, "EXPLORER", accent);
            label(dc, 31, small, _titles[(_page+n-1)%n], Graphics.COLOR_LT_GRAY);
            label(dc, 50, Graphics.FONT_MEDIUM, _titles[_page], white);
            label(dc, 69, small, _titles[(_page+1)%n], Graphics.COLOR_LT_GRAY);
            label(dc, 85, small, (_page+1).toString() + " / " + n.toString(), accent);
            return;
        }
        var now = Time.now();
        if ((_page == LOCATION || _page == SKY) && _minute != now.value()/60) {
            _fix = _location.resolve(Activity.getActivityInfo(), now);
            _source = _location.prefix;
            _minute = now.value()/60;
        }
        switch (_page) {
            case SKY:
                _panels.drawSkyDial(dc, now, _fix, _source, Sensor.getInfo().heading, _solar, _lunar);
                break;
            case COMPASS:
                var heading = Sensor.getInfo().heading;
                label(dc, 27, small, "TRUE HEADING", accent);
                label(dc, 50, Graphics.FONT_MEDIUM,
                    heading == null ? "--" : _panels.bearingText(heading), white);
                label(dc, 73, small, heading == null ? "No heading" : "True north", white);
                break;
            case ELEVATION:
                _graph.draw(dc, now, Activity.getActivityInfo(), white);
                break;
            case WEATHER:
                _panels.drawWeatherFace(dc);
                break;
            case HEALTH:
                label(dc, 23, Graphics.FONT_SMALL, "HEALTH", accent);
                _panels.drawHealthFace(dc, Activity.getActivityInfo());
                break;
            case LOCATION:
                label(dc, 16, small, "LOCATION", accent);
                if (_fix != null) {
                    var coords = _fix.toDegrees();
                    label(dc, 33, small, _source + "LAT " + coords[0].format("%.4f"), white);
                    label(dc, 46, small, _source + "LON " + coords[1].format("%.4f"), white);
                } else {
                    label(dc, 40, small, "No location", white);
                }
                label(dc, 60, small, _status, white);
                label(dc, 76, small, _deadline == null ? "START GPS" : "CANCEL GPS", accent);
                break;
        }
    }
}
