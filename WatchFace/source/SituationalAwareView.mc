
using Toybox.Activity;
using Toybox.ActivityMonitor;
using Toybox.SensorHistory;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;
using Toybox.Weather;
using Toybox.Math;

enum DisplayMode {
    MODE_CLOCK,
    MODE_TWILIGHT,
    MODE_SOLAR
}

class SituationalAwareView extends WatchUi.WatchFace {

    private var _displayMode = MODE_CLOCK;
    private var _showHealth = false;
    private var _altitudeGraph;
    private var _showWeather = false;
    private var _showSky = false;
    private var _width = 0;
    private var _height = 0;
    private var _ink = Graphics.COLOR_WHITE;
    private var _paper = Graphics.COLOR_BLACK;

    private var _solarService;
    private var _lunarService;
    private var _faceLocation;
    private var _panels = new DetailPanels();

    // ==========================================
    // Initialization
    // ==========================================

    function initialize() {
        WatchFace.initialize();
        _solarService = new SolarService();
        _lunarService = new LunarService();
        _faceLocation = new FaceLocation();
    }

    // ==========================================
    // Display mode management
    // ==========================================

    function cycleDisplayMode() {
        _displayMode = (_displayMode + 1) % 3;

        WatchUi.requestUpdate();
    }

    function handleDetailPress(x, y) {
        if (_showSky) {
            _showSky = false;
        } else if (_showWeather) {
            _showWeather = false;
        } else if (_altitudeGraph != null) {
            _altitudeGraph = null;
        } else if (!_showHealth && x >= _width / 5 && x <= _width * 4 / 5 &&
                   y >= _height * 77 / 100 && y <= _height * 93 / 100) {
            _showSky = true;
        } else if (!_showHealth && x >= _width / 10 && x <= _width * 9 / 10 &&
                   y > _height * 38 / 100 && y < _height * 60 / 100) {
            if (x > _width / 2) {
                _showWeather = true;
            } else {
                _altitudeGraph = new AltitudeGraph();
            }
        } else {
            return false;
        }
        WatchUi.requestUpdate();
        return true;
    }

    function isDateRegion(x, y) {
        return (
            x >= (_width * 20) / 100 &&
            x <= (_width * 80) / 100 &&
            y >= (_height * 4) / 100 &&
            y < (_height * 17) / 100
        );
    }

    function toggleHealthFace() {
        _showHealth = !_showHealth;
        WatchUi.requestUpdate();
    }

    function isTimeRegion(x, y) {
        return (
            x >= (_width * 15) / 100 &&
            x <= (_width * 85) / 100 &&
            y >= (_height * 17) / 100 &&
            y <= (_height * 38) / 100
        );
    }

    // ==========================================
    // Main display update
    // ==========================================

    function onUpdate(dc) {

        dc.setColor(_ink, _paper);

        _width = dc.getWidth();
        _panels.size(dc);
        _height = dc.getHeight();

        dc.clear();

        if (_showWeather) {
            _panels.drawWeatherFace(dc);
            return;
        }
        var now = Time.now();
        if (_showSky) {
            var fix = _faceLocation.resolve(Activity.getActivityInfo(), now);
            _panels.drawSkyDial(dc, now, fix, _faceLocation.prefix, null, _solarService, _lunarService);
            return;
        }
        if (_altitudeGraph != null) {
            _altitudeGraph.draw(dc, now, Activity.getActivityInfo(), _ink);
            return;
        }

        var clock = System.getClockTime();

        var date = Gregorian.info(
            now,
            Time.FORMAT_MEDIUM
        );

        var dateText =
            date.day.format("%02d") + " " +
            date.month + " " +
            date.year;

        var timeText =
            clock.hour.format("%02d") + ":" +
            clock.min.format("%02d");

        // Default values when data is unavailable

        var altitude = "--";
        var latitude = "NO LOCATION";
        var longitude = "GET GPS FIX";

        var sunrise = "--:--";
        var sunset = "--:--";

        var dawn = "--:--";
        var dusk = "--:--";

        var moonrise = "--:--";
        var moonset = "--:--";

        // Retrieve activity and location information

        var activity = Activity.getActivityInfo();

        if (activity != null && activity.altitude != null) {
            altitude = (activity.altitude * 3.28084).format("%.0f") + " ft";
        }

        if (!_showHealth || _displayMode != MODE_CLOCK) {
            var location = _faceLocation.resolve(activity, now);
            if (location != null) {
                var degrees = location.toDegrees() as Toybox.Lang.Array;
                var prefix = _faceLocation.prefix;
                var precision = prefix.equals("") ? "%.4f" : "%.2f";
                latitude = prefix + "LAT " + degrees[0].format(precision);
                longitude = prefix + "LON " + degrees[1].format(precision);

                // Sunrise and sunset

                sunrise = formatMoment(
                    Weather.getSunrise(location, now)
                );

                sunset = formatMoment(
                    Weather.getSunset(location, now)
                );

                // Civil dawn and dusk

                var civilTwilight =
                    _solarService.getCivilTwilight(
                        location,
                        now
                    );

                if (civilTwilight instanceof Toybox.Lang.Array) {

                    dawn = formatMoment(civilTwilight[0]);
                    dusk = formatMoment(civilTwilight[1]);
                }

                // Moonrise and moonset

                if (!_showHealth) {
                    var lunarEvents = _lunarService.getRiseSet(location, now);
                    if (lunarEvents instanceof Toybox.Lang.Array) {
                        moonrise = formatMoment(lunarEvents[0]);
                        moonset = formatMoment(lunarEvents[1]);
                        if (lunarEvents[1] != null &&
                            Gregorian.info(lunarEvents[1], Time.FORMAT_SHORT).day !=
                            Gregorian.info(now, Time.FORMAT_SHORT).day) {
                            moonset += "+1";
                        }
                    }
                }
            }
        }

        // ======================================
        // Render display
        // ======================================

        var w = _width;
        var h = _height;

        // Date

        drawCentered(
            dc,
            (h * 12) / 100,
            Graphics.FONT_XTINY,
            dateText
        );

        // Selectable time region

        drawTimeRegion(
            dc,
            timeText,
            dawn,
            dusk,
            sunrise,
            sunset
        );

        // First separator

        dc.drawLine(
            (w * 15) / 100,
            (h * 38) / 100,
            (w * 85) / 100,
            (h * 38) / 100
        );

        if (_showHealth) {
            _panels.drawHealthFace(dc, activity);
            return;
        }

        // Altitude and outdoor temperature
        var temperature = _panels.formatTemperature(Weather.getCurrentConditions());

        var left = w * 30 / 100;
        var right = w * 70 / 100;
        drawText(dc, left, h * 44 / 100, Graphics.FONT_XTINY, "ALTITUDE");
        drawText(dc, right, h * 44 / 100, Graphics.FONT_XTINY, "TEMP");
        drawText(dc, left, h * 53 / 100, Graphics.FONT_SMALL, altitude);
        drawText(dc, right, h * 53 / 100, Graphics.FONT_SMALL, temperature);

        // Second separator

        dc.drawLine(
            (w * 10) / 100,
            (h * 60) / 100,
            (w * 90) / 100,
            (h * 60) / 100
        );

        // Lunar information

        drawLunarRegion(
            dc,
            moonrise,
            moonset,
            _lunarService.getPhase(now)
        );

        // Latitude

        drawCentered(
            dc,
            (h * 81) / 100,
            Graphics.FONT_XTINY,
            latitude
        );

        // Longitude

        drawCentered(
            dc,
            (h * 88) / 100,
            Graphics.FONT_XTINY,
            longitude
        );
    }

    // ==========================================
    // Time formatting
    // ==========================================

    function formatMoment(moment) {

        if (moment == null) {
            return "--:--";
        }

        var info = Gregorian.info(
            moment,
            Time.FORMAT_SHORT
        );

        return
            info.hour.format("%02d") + ":" +
            info.min.format("%02d");
    }

    // ==========================================
    // Text rendering helpers
    // ==========================================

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

    // ==========================================
    // Selectable time display
    // ==========================================

    function drawTimeRegion(
        dc,
        timeText,
        dawn,
        dusk,
        sunrise,
        sunset
    ) {

        var h = dc.getHeight();

        switch (_displayMode) {

            case MODE_CLOCK:

                drawCentered(
                    dc,
                    (h * 27) / 100,
                    Graphics.FONT_NUMBER_MEDIUM,
                    timeText
                );

                break;

            case MODE_TWILIGHT:

                drawTimePair(
                    dc,
                    "DAWN",
                    dawn,
                    "DUSK",
                    dusk
                );

                break;

            case MODE_SOLAR:

                drawTimePair(
                    dc,
                    "RISE",
                    sunrise,
                    "SET",
                    sunset
                );

                break;
        }
    }

    // ==========================================
    // Paired time display
    // ==========================================

    function drawTimePair(
        dc,
        leftLabel,
        leftValue,
        rightLabel,
        rightValue
    ) {

        var w = dc.getWidth();
        var h = dc.getHeight();

        var left = (w * 30) / 100;
        var right = (w * 70) / 100;

        drawText(
            dc,
            left,
            (h * 21) / 100,
            Graphics.FONT_XTINY,
            leftLabel
        );

        drawText(
            dc,
            right,
            (h * 21) / 100,
            Graphics.FONT_XTINY,
            rightLabel
        );

        drawText(
            dc,
            left,
            (h * 30) / 100,
            Graphics.FONT_MEDIUM,
            leftValue
        );

        drawText(
            dc,
            right,
            (h * 30) / 100,
            Graphics.FONT_MEDIUM,
            rightValue
        );
    }

    // ==========================================
    // Lunar information display
    // ==========================================

    function drawLunarRegion(
        dc,
        moonrise,
        moonset,
        phase
    ) {

        var w = dc.getWidth();
        var h = dc.getHeight();

        var left = (w * 25) / 100;
        var right = (w * 75) / 100;

        // Moonrise label

        drawText(
            dc,
            left,
            (h * 65) / 100,
            Graphics.FONT_XTINY,
            "MOONRISE"
        );

        // Moonset label

        drawText(
            dc,
            right,
            (h * 65) / 100,
            Graphics.FONT_XTINY,
            "MOONSET"
        );

        // Moonrise time

        drawText(
            dc,
            left,
            (h * 73) / 100,
            Graphics.FONT_SMALL,
            moonrise
        );

        // Moonset time

        drawText(
            dc,
            right,
            (h * 73) / 100,
            Graphics.FONT_SMALL,
            moonset
        );

        // Moon phase graphic

        drawMoonPhase(
            dc,
            w / 2,
            (h * 69) / 100,
            (w * 6) / 100,
            phase
        );
    }

    // ==========================================
    // Dynamic lunar phase rendering
    // ==========================================

    function drawMoonPhase(
        dc,
        cx,
        cy,
        radius,
        phase
    ) {

        var angle = phase * 2.0 * Math.PI;
        var shadow = Math.cos(angle);
        var waxing = phase < 0.5;

        // Draw the dark lunar disk

        dc.setColor(
            _paper,
            Graphics.COLOR_TRANSPARENT
        );

        dc.fillCircle(cx, cy, radius);

        // Draw the illuminated portion

        dc.setColor(
            _ink,
            Graphics.COLOR_TRANSPARENT
        );

        for (var y = -radius; y <= radius; y++) {

            var halfWidth = Math.sqrt(
                radius * radius - y * y
            );

            var x1;
            var x2;

            if (waxing) {

                x1 = shadow * halfWidth;
                x2 = halfWidth;

            } else {

                x1 = -halfWidth;
                x2 = -shadow * halfWidth;
            }

            if (x2 - x1 >= 1.0) {

                dc.drawLine(
                    cx + x1.toNumber(),
                    cy + y,
                    cx + x2.toNumber(),
                    cy + y
                );
            }
        }

        // Keep the moon visible during a new moon

        dc.drawCircle(cx, cy, radius);
    }
}
