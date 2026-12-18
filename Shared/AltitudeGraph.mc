using Toybox.Graphics;
using Toybox.Math;
using Toybox.SensorHistory;
using Toybox.Time;

class AltitudeGraph {
    const WINDOW = 3 * 60 * 60;
    const INTERVAL = 120;
    const ACCENT = 0x55CCFF;
    private var _ink = Graphics.COLOR_WHITE;
    private var _minute;
    private var _points as Toybox.Lang.Array<Toybox.Lang.Number or Null> or Null;
    private var _low;
    private var _high;

    // Keep the newest reading in each two-minute interval, newest first.
    function refresh(now) {
        var minute = now.value() / 60;
        if (minute == _minute) { return; }
        _minute = minute;
        _points = new [WINDOW / INTERVAL + 1] as Toybox.Lang.Array<Toybox.Lang.Number or Null>;
        _low = null;
        _high = null;
        var history = SensorHistory.getElevationHistory({
            :period => new Time.Duration(WINDOW),
            :order => SensorHistory.ORDER_NEWEST_FIRST
        });
        for (var s = history.next(); s != null; s = history.next()) {
            var age = now.value() - s.when.value();
            if (age > WINDOW) { break; }
            if (age < 0 || s.data == null) { continue; }
            var index = age / INTERVAL;
            if (_points[index] != null) { continue; }
            var ft = Math.round(s.data * 3.28084).toNumber();
            _points[index] = ft;
            if (_low == null || ft < _low) { _low = ft; }
            if (_high == null || ft > _high) { _high = ft; }
        }
    }

    function label(dc, x, y, font, text) {
        dc.setColor(_ink, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function draw(dc, now, activity, ink) {
        _ink = ink;
        refresh(now);
        var w = dc.getWidth();
        var h = dc.getHeight();
        var small = Graphics.FONT_XTINY;
        var altitude = "--";
        if (activity != null && activity.altitude != null) {
            altitude = (activity.altitude * 3.28084).format("%.0f") + " ft";
        } else if (_points[0] != null) {
            altitude = _points[0].toString() + " ft";
        }
        label(dc, w/2, h*13/100, small, "ALTITUDE");
        label(dc, w/2, h*23/100, Graphics.FONT_MEDIUM, altitude);
        if (_low == null) {
            label(dc, w/2, h/2, small, "No altitude history");
            label(dc, w/2, h*72/100, small, "Hold to return");
            return;
        }

        var left = w*18/100;
        var width = w - 2*left;
        var top = h*39/100;
        var bottom = h*67/100;
        label(dc, w/2, h*33/100, small, "HIGH " + _high + " ft");
        label(dc, w/2, h*84/100, small, "LOW " + _low + " ft");
        for (var i = 0; i <= 3; i++) {
            var x = left + width*i/3;
            dc.setColor(ink == Graphics.COLOR_WHITE ? 0x555555 : 0x777777, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x, top, x, bottom);
            label(dc, x, h*73/100, small, i == 3 ? "Now" : "-" + (3-i) + "h");
        }

        dc.setColor(ink == Graphics.COLOR_WHITE ? ACCENT : ink, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        var previous = -1;
        var px = 0;
        var py = 0;
        for (var j = 0; j < _points.size(); j++) {
            var value = _points[j];
            if (value == null) { continue; }
            var xx = left + width - width*j/(_points.size()-1);
            var yy = (_high == _low) ? (top + bottom)/2 :
                bottom - (value-_low)*(bottom-top)/(_high-_low);
            // Do not connect readings across long gaps in sensor history.
            if (previous >= 0 && (j-previous)*INTERVAL <= 600) {
                dc.drawLine(px, py, xx, yy);
            }
            dc.fillCircle(xx, yy, previous < 0 ? 4 : 1);
            previous = j;
            px = xx;
            py = yy;
        }
        dc.setPenWidth(1);
    }
}
