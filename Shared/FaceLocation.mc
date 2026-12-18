using Toybox.Application.Storage;
using Toybox.Lang;
using Toybox.Position;
using Toybox.Weather;

// Read existing fixes only. A watch face cannot start a GPS session.
class FaceLocation {
    const CACHE_KEY = "lastWatchFix";
    const DAY = 86400;
    private var _saved as Lang.Array or Null;
    var prefix = "";

    function initialize() {
        _saved = Storage.getValue(CACHE_KEY) as Lang.Array or Null;
    }

    function valid(location as Position.Location or Null) {
        if (location == null) { return false; }
        var d = location.toDegrees();
        return d[0] >= -90 && d[0] <= 90 && d[1] >= -180 && d[1] <= 180;
    }

    function remember(location as Position.Location, seconds) {
        var d = location.toDegrees();
        // Limit flash writes when the face redraws or GPS readings drift.
        if (_saved == null || seconds < _saved[2] || seconds - _saved[2] >= 3600 ||
                (seconds - _saved[2] >= 60 &&
                 (d[0] != _saved[0] || d[1] != _saved[1]))) {
            saveFix(location, seconds);
        }
    }

    function saveFix(location as Position.Location, seconds) {
        var d = location.toDegrees();
        _saved = [d[0], d[1], seconds];
        try {
            Storage.setValue(CACHE_KEY, _saved);
            return true;
        } catch (e) {
            // The in-memory fix remains usable if storage is full.
            return false;
        }
    }

    function resolve(activity, now) as Position.Location or Null {
        prefix = "";
        var seconds = now.value();
        var fix = activity != null ? activity.currentLocation : null;
        if (valid(fix)) {
            if (activity.currentLocationAccuracy == Position.QUALITY_LAST_KNOWN) {
                prefix = "LAST ";
            }
            remember(fix, seconds);
            return fix;
        }
        try {
            var info = Position.getInfo();
            if (info.accuracy >= Position.QUALITY_POOR && valid(info.position)) {
                remember(info.position, seconds);
                return info.position;
            } else if (info.accuracy == Position.QUALITY_LAST_KNOWN && valid(info.position)) {
                prefix = "LAST ";
                return info.position;
            }
        } catch (e) {
            // Some firmware restricts passive position access on watch faces.
        }
        return fallback(seconds);
    }

    function fallback(seconds) as Position.Location or Null {
        if (_saved != null) {
            var age = seconds - _saved[2];
            if (age >= 0 && age < DAY) {
                prefix = "LAST ";
                return new Position.Location({
                    :latitude => _saved[0], :longitude => _saved[1], :format => :degrees
                });
            }
            _saved = null;
            Storage.deleteValue(CACHE_KEY);
        }

        // Observation coordinates belong to the weather station, never cache as GPS.
        return fromWeather(Weather.getCurrentConditions(), seconds);
    }

    function fromWeather(weather, seconds) as Position.Location or Null {
        if (weather != null && weather.observationTime != null &&
                valid(weather.observationLocationPosition)) {
            var elapsed = seconds - weather.observationTime.value();
            if (elapsed >= 0 && elapsed < 6 * 3600) {
                prefix = "WX ";
                return weather.observationLocationPosition;
            }
        }
        return null;
    }
}
