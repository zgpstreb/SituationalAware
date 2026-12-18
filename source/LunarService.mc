using Toybox.Math;
using Toybox.Time;
using Toybox.Time.Gregorian;

class LunarService {

    function initialize() {
    }

    function radians(degrees) {
        return degrees * Math.PI / 180.0;
    }

    function sinDeg(degrees) {
        return Math.sin(radians(degrees));
    }

    function cosDeg(degrees) {
        return Math.cos(radians(degrees));
    }

    function normalize(degrees) {
        return degrees -
            360.0 * Math.floor(degrees / 360.0);
    }

    // Days since J2000.0
    function getDays(moment) {
        return (moment.value() - 946728000)
            .toDouble() / 86400.0;
    }

    // Approximate ecliptic coordinates of the moon
    function getMoonPosition(moment) {

        var d = getDays(moment);

        var l = normalize(218.316 + 13.176396 * d);
        var m = normalize(134.963 + 13.064993 * d);
        var f = normalize(93.272 + 13.229350 * d);
        var elongation = normalize(
            297.850 + 12.190749 * d
        );

        var solarAnomaly = normalize(
            357.529 + 0.98560028 * d
        );

        var longitude = l
            + 6.289 * sinDeg(m)
            + 1.274 * sinDeg(2 * elongation - m)
            + 0.658 * sinDeg(2 * elongation)
            + 0.214 * sinDeg(2 * m)
            - 0.186 * sinDeg(solarAnomaly);

        var latitude =
              5.128 * sinDeg(f)
            + 0.280 * sinDeg(m + f)
            + 0.277 * sinDeg(m - f)
            + 0.173 * sinDeg(2 * elongation - f);

        return [normalize(longitude), latitude];
    }

    // Phase: 0.0 = new moon
    //        0.5 = full moon
    //        1.0 = next new moon
    function getPhase(moment) {

        var d = getDays(moment);

        var moon = getMoonPosition(moment);

        var g = normalize(
            357.529 + 0.98560028 * d
        );

        var sunLongitude = normalize(
            280.459 + 0.98564736 * d
            + 1.915 * sinDeg(g)
            + 0.020 * sinDeg(2 * g)
        );

        return normalize(
            moon[0] - sunLongitude
        ) / 360.0;
    }

    function getIllumination(phase) {

        return (
            1.0 - Math.cos(2.0 * Math.PI * phase)
        ) / 2.0;
    }

    // Approximate geocentric lunar altitude
    function getAltitude(moment, latitude, longitude) {
        return horizontalPosition(moment, latitude, longitude, false);
    }

    function getMoonDialPosition(location, moment) {
        var coords = location.toDegrees();
        return horizontalPosition(moment, coords[0], coords[1], true);
    }

    function horizontalPosition(moment, latitude, longitude, forDial) {
        var d = getDays(moment);
        var moon = getMoonPosition(moment);

        var lambda = radians(moon[0]);
        var beta = radians(moon[1]);
        var epsilon = radians(23.4393);

        var x = Math.cos(beta) * Math.cos(lambda);

        var y = Math.cos(beta) * Math.sin(lambda)
            * Math.cos(epsilon)
            - Math.sin(beta) * Math.sin(epsilon);

        var z = Math.cos(beta) * Math.sin(lambda)
            * Math.sin(epsilon)
            + Math.sin(beta) * Math.cos(epsilon);

        var ra = Math.atan2(y, x);
        var dec = Math.asin(z);

        var sidereal = normalize(
            280.46061837
            + 360.98564736629 * d
            + longitude
        );

        var hourAngle = radians(sidereal) - ra;
        var lat = radians(latitude);

        var meridian = Math.cos(dec) * Math.cos(hourAngle);
        var up = Math.sin(lat) * z + Math.cos(lat) * meridian;
        if (!forDial) {
            // Keep rise/set sampling geocentric and avoid computing bearings.
            return Math.asin(up) * 180.0 / Math.PI;
        }
        var east = -Math.cos(dec) * Math.sin(hourAngle);
        var north = Math.cos(lat) * z - Math.sin(lat) * meridian;
        var horizontal = Math.sqrt(east*east + north*north);
        // Shift the observer to Earth's surface using mean lunar distance.
        var elevation = Math.atan2(up - 6371.0 / 384400.0, horizontal) * 180.0 / Math.PI;
        return [horizontal < 0.001 ? null : Math.atan2(east, north), elevation];
    }

    // Keep today's rise and use tomorrow's set only if today's is missing.
    function getRiseSet(location, now) {

        var coordinates = location.toDegrees();

        var latitude = coordinates[0];
        
        var longitude = coordinates[1];

        var date = Gregorian.info(
            now, Time.FORMAT_SHORT
        );

        var elapsed =
              date.hour * 3600
            + date.min * 60
            + date.sec;

        var midnight = now.subtract(
            new Time.Duration(elapsed)
        );

        var moonrise = null;
        var moonset = null;

        var previous = getAltitude(
            midnight, latitude, longitude
        ) - 0.125;

        // Allow for a clock change, checking the local date at each crossing.
        var tomorrow = Gregorian.info(
            midnight.add(new Time.Duration(36 * 3600)), Time.FORMAT_SHORT
        );
        for (var seconds = 1800;
                 seconds <= 49 * 3600;
                 seconds += 1800) {

            if (moonset != null && (moonrise != null || seconds > 25 * 3600)) {
                break;
            }

            var moment = midnight.add(
                new Time.Duration(seconds)
            );

            var current = getAltitude(
                moment, latitude, longitude
            ) - 0.125;

            if ((previous < 0 && current >= 0) ||
                (previous >= 0 && current < 0)) {

                // Interpolate the horizon crossing
                var fraction =
                    -previous / (current - previous);

                var crossing =
                    seconds - 1800 + fraction * 1800;

                var eventTime = midnight.add(
                    new Time.Duration(
                        crossing.toNumber()
                    )
                );

                var day = Gregorian.info(eventTime, Time.FORMAT_SHORT).day;
                if (previous < 0 && day == date.day) {
                    moonrise = eventTime;
                } else if (previous >= 0 && moonset == null &&
                           (day == date.day || day == tomorrow.day)) {
                    moonset = eventTime;
                }
            }

            previous = current;
        }

        return [moonrise, moonset];
    }
}
