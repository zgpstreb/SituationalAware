using Toybox.Math;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Weather;

class SolarService {

    function initialize() {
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