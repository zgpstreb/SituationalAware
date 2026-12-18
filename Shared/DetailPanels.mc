
using Toybox.ActivityMonitor;
using Toybox.SensorHistory;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Weather;
using Toybox.Math;

class DetailPanels {
    private var _width;
    private var _height;
    private var _ink = Graphics.COLOR_WHITE;
    private var _paper = Graphics.COLOR_BLACK;
    private var _skyMinute;
    private var _skyLocation;
    private var _sun;
    private var _moon;

    function size(dc) {
        _width = dc.getWidth();
        _height = dc.getHeight();
    }

    function drawSkyDial(dc, now, location, source, heading, solar, lunar) {
        var rotation = heading == null ? 0.0 : heading;
        var x = _width / 2;
        var y = _height / 2;
        var r = _width * 32 / 100;
        var font = Graphics.FONT_XTINY;
        var labels = ["N", "E", "S", "W"];
        for (var k = 0; k < 4; k++) {
            var az = k * Math.PI / 2 - rotation;
            drawText(dc, x + _width*0.4*Math.sin(az), y - _height*0.4*Math.cos(az), font, labels[k]);
        }
        dc.drawCircle(x, y, r);
        for (var i = 0; i < 24; i++) {
            var a = i * Math.PI / 12 - rotation;
            var inner = r - (i % 6 == 0 ? r / 8 : r / 20);
            dc.drawLine(x + r*Math.sin(a), y - r*Math.cos(a),
                        x + inner*Math.sin(a), y - inner*Math.cos(a));
        }
        if (location == null) {
            drawCentered(dc, y, font, "NO LOCATION");
            return;
        }
        // Compass frames change faster than the astronomical positions.
        var minute = now.value() / 60;
        if (_skyMinute != minute || _skyLocation != location) {
            _sun = solar.getSunPosition(location, now);
            _moon = lunar.getMoonDialPosition(location, now);
            _skyMinute = minute;
            _skyLocation = location;
        }
        var sun = _sun;
        var moon = _moon;
        // Separate the markers radially when they share a bearing.
        var moonRadius = r;
        if (sun[0] != null && moon[0] != null && Math.cos(sun[0] - moon[0]) > 0.97) {
            moonRadius = r * 4 / 5;
        }
        var step = _height * 9 / 100;
        drawBody(dc, "SUN", sun, r, Graphics.COLOR_YELLOW, y - 2*step, rotation);
        drawBody(dc, "MOON", moon, moonRadius, _ink, y + step, rotation);
        if (heading != null) {
            drawCentered(dc, y, font, source + bearingText(heading));
            return;
        }
        drawCentered(dc, y, font, source == "" ? "N FIXED" : source + "LOC");
    }

    function drawBody(dc, label, position, r, color, row, rotation) {
        var x = _width / 2;
        var y = _height / 2;
        var angle = position[0];
        var elevation = position[1];
        var bearing = "--";
        if (angle != null) {
            bearing = bearingText(angle);
            angle -= rotation;
            var sx = x + r*Math.sin(angle);
            var sy = y - r*Math.cos(angle);
            dc.setColor(_paper, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(sx, sy, r / 12 + 2);
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            if (elevation >= 0) {
                dc.fillCircle(sx, sy, r / 12);
            } else {
                dc.drawCircle(sx, sy, r / 12);
            }
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, row, Graphics.FONT_XTINY, label + " " + bearing,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        drawCentered(dc, row + _height * 9 / 100, Graphics.FONT_XTINY,
            "ELEV " + elevation.format("%.1f") + "°");
    }

    function bearingText(angle) {
        var degrees = Math.round(angle * 180 / Math.PI + 360).toNumber() % 360;
        var points = ["N","NE","E","SE","S","SW","W","NW"];
        return degrees.format("%03d") + "° " + points[(degrees + 22) / 45 % 8];
    }

    function formatTemperature(conditions) {
        if (conditions == null || conditions.temperature == null) {
            return "--";
        }
        var degrees = conditions.temperature.toFloat();
        if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
            return (degrees * 1.8 + 32).format("%.0f") + "°F";
        }
        return degrees.format("%.0f") + "°C";
    }

    function drawWeatherFace(dc) {
        var conditions = Weather.getCurrentConditions();
        var speed = "--";
        var direction = "--";
        var humidity = "--";
        var pressure = "--";
        if (conditions != null) {
            if (conditions.windSpeed != null) {
                var mph = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
                speed = (conditions.windSpeed * (mph ? 2.23694 : 3.6)).format("%.1f")
                    + (mph ? " mph" : " km/h");
            }
            if (conditions.windBearing != null) {
                var points = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
                direction = points[((conditions.windBearing + 22.5) / 45).toNumber() % 8];
            }
            if (conditions.relativeHumidity != null) {
                humidity = conditions.relativeHumidity.toString() + "%";
            }
            if (conditions.pressure != null) {
                pressure = (conditions.pressure / 100.0).format("%.1f") + " hPa";
            }
        }
        drawWeatherRow(dc, 11, "TEMP", formatTemperature(conditions));
        drawWeatherRow(dc, 33, "WIND", speed + "  " + direction);
        drawWeatherRow(dc, 55, "HUMIDITY", humidity);
        drawWeatherRow(dc, 77, "PRESSURE", pressure);
    }

    function drawWeatherRow(dc, y, label, value) {
        drawCentered(dc, _height * y / 100, Graphics.FONT_XTINY, label);
        drawCentered(dc, _height * (y + 10) / 100, Graphics.FONT_SMALL, value);
    }

    function drawHealthFace(dc, activity) {
        var steps = ActivityMonitor.getInfo().steps;
        var bpm = activity != null ? activity.currentHeartRate : null;
        if (bpm == null || bpm <= 0) {
            var heart = SensorHistory.getHeartRateHistory({ :period => 1 }).next();
            bpm = heart != null ? heart.data : null;
        }

        var sample = SensorHistory.getBodyBatteryHistory({ :period => 1 }).next();
        var battery = sample != null ? sample.data : null;

        drawMetric(dc, 48, "STEPS", steps, 0x55CCFF);
        drawMetric(dc, 63, "HEART RATE", bpm != null && bpm > 0 ? bpm : null, 0xFF6666);
        drawMetric(dc, 78, "BODY BATTERY", battery, 0x55DD99);
    }

    function drawMetric(dc, percent, label, value, color) {
        var y = (_height * percent) / 100;
        var left = (_width * 17) / 100;
        var right = _width - left;
        var text = value == null ? "--" : value.toNumber().toString();
        dc.setColor(_ink, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y, Graphics.FONT_XTINY, label,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(right, y, Graphics.FONT_MEDIUM, text,
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawCentered(dc, y, font, value) {

        drawText(
            dc,
            dc.getWidth() / 2,
            y,
            font,
            value
        );
    }

    function drawText(dc, x, y, font, value) {

        dc.setColor(
            _ink,
            Graphics.COLOR_TRANSPARENT
        );

        dc.drawText(
            x,
            y,
            font,
            value,
            Graphics.TEXT_JUSTIFY_CENTER |
            Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

}
