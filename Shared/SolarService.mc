using Toybox.Math;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Weather;

class SolarService {

    function initialize() {
    }

    // NOAA fractional-year approximation. UTC and east-positive longitude
    // keep the hour angle independent of the watch's time zone.
    function getSunPosition(location, now) {
        var d = Gregorian.utcInfo(now, Time.FORMAT_SHORT);
        var minutes = d.hour * 60 + d.min;
        var day = getDayOfYear(d.year, d.month, d.day);
        var yearDays = getDayOfYear(d.year, 12, 31);
        var g = 2.0 * Math.PI * (day - 1.5 + minutes / 1440.0) / yearDays;
        var c = Math.cos(g);
        var s = Math.sin(g);
        var c2 = Math.cos(2 * g);
        var s2 = Math.sin(2 * g);
        var correction = 229.18 * (0.000075 + 0.001868*c - 0.032077*s
            - 0.014615*c2 - 0.040849*s2);
        var dec = 0.006918 - 0.399912*c + 0.070257*s - 0.006758*c2
            + 0.000907*s2 - 0.002697*Math.cos(3*g) + 0.00148*Math.sin(3*g);
        var coords = location.toDegrees();
        var lat = toRadians(coords[0]);
        var ha = toRadians((minutes + correction) / 4.0 + coords[1] - 180);
        var east = -Math.cos(dec) * Math.sin(ha);
        var meridian = Math.cos(dec) * Math.cos(ha);
        var north = Math.cos(lat)*Math.sin(dec) - Math.sin(lat)*meridian;
        var up = Math.sin(lat)*Math.sin(dec) + Math.cos(lat)*meridian;
        var horizontal = Math.sqrt(east*east + north*north);
        var elevation = Math.atan2(up, horizontal) * 180 / Math.PI;
        // Bearing is indeterminate near the zenith or nadir.
        return [horizontal < 0.001 ? null : Math.atan2(east, north), elevation];
    }

    function getCivilTwilight(location, now) {

        var sunrise = Weather.getSunrise(location, now);
        var sunset = Weather.getSunset(location, now);

        if (sunrise == null || sunset == null) {
            return [null, null];
        }

        var degrees = location.toDegrees();
        var latitude = toRadians(degrees[0]);

        var date = Gregorian.info(now, Time.FORMAT_SHORT);

        var dayOfYear = getDayOfYear(
            date.year,
            date.month,
            date.day
        );

        // Approximate solar declination
        var declination = toRadians(23.44) *
            Math.sin(
                toRadians(
                    360.0 * (dayOfYear - 81) / 365.0
                )
            );

        var sunriseAngle = getHourAngle(
            latitude,
            declination,
            -0.833
        );

        var twilightAngle = getHourAngle(
            latitude,
            declination,
            -6.0
        );

        if (sunriseAngle == null ||
            twilightAngle == null) {

            return [null, null];
        }

        // Convert angular difference to seconds
        var seconds = (
            (twilightAngle - sunriseAngle) *
            180.0 / Math.PI * 240.0
        ).toNumber();

        var duration = new Time.Duration(seconds);

        var dawn = sunrise.subtract(duration);
        var dusk = sunset.add(duration);

        return [dawn, dusk];
    }

    function getHourAngle(latitude, declination, elevation) {

        var value = (
            Math.sin(toRadians(elevation)) -
            Math.sin(latitude) * Math.sin(declination)
        ) / (
            Math.cos(latitude) * Math.cos(declination)
        );

        if (value < -1.0 || value > 1.0) {
            return null;
        }

        return Math.acos(value);
    }

    function toRadians(degrees) {

        return degrees * Math.PI / 180.0;
    }

    function getDayOfYear(year, month, day) {

        var days = [
            31, 28, 31, 30, 31, 30,
            31, 31, 30, 31, 30, 31
        ];

        if ((year % 4 == 0 && year % 100 != 0) ||
             year % 400 == 0) {

            days[1] = 29;
        }

        var total = day;

        for (var i = 0; i < month - 1; i++) {
            total += days[i];
        }

        return total;
    }
}
