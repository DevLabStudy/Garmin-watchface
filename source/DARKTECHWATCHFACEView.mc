using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System as Sys;
using Toybox.Math;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.ActivityMonitor;
using Toybox.Activity;
using Toybox.Application;

class DarkTechWatchView extends Ui.WatchFace {

    var isAwake = true;
    var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
    var months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

    // palettes per theme: [battery, steps, heart rate]
    var darkPal = [
        [0x00FF00, 0x00E5FF, 0xFF0000],
        [0x00E5FF, 0x4FC3F7, 0x80D8FF],
        [0xFF6D00, 0xFFAB00, 0xFF1744],
        [0xFFC107, 0xFFD54F, 0xFF8F00],
        [0xFFFFFF, 0xFFFFFF, 0xFFFFFF]
    ];
    var lightPal = [
        [0x008A00, 0x007A99, 0xCC0000],
        [0x006C99, 0x0277BD, 0x01579B],
        [0xD84315, 0xE65100, 0xB71C1C],
        [0xB28704, 0x8D6E00, 0xE65100],
        [0x000000, 0x000000, 0x000000]
    ];

    // settings
    var cfgLeadingZero = false;
    var cfgShowProgress = true;
    var cfgTheme = 0;
    var cfgDate = 0;
    var cfgSubscreen = 0;
    var cfgBottomLeft = 1;
    var cfgBottomRight = 3;
    var cfgProgressSource = 0;
    var cfgLayout = 0;
    var cfgSlot = [0, 1, 3, 6];

    // colors
    var bg = Gfx.COLOR_BLACK;
    var fg = Gfx.COLOR_WHITE;
    var dim = Gfx.COLOR_LT_GRAY;
    var track = Gfx.COLOR_DK_GRAY;
    var cBatt = 0x00FF00;
    var cSteps = 0x00E5FF;
    var cHr = 0xFF0000;
    var cGold = 0xFFAA00;
    var cRed = 0xFF0000;

    // data refreshed on every update
    var battery = 0.0;
    var battColor = 0x00FF00;
    var stepsPct = 0.0;
    var stepsColor = 0x00E5FF;
    var stepsStr = "--";
    var calStr = "--";
    var distStr = "--";
    var altitudeStr = "-- m";
    var hrStr = "--";
    var notificationsStr = "0";
    var dateStr = "";
    var timeString = "";
    var clockTime = null;
    var connected = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc) {
    }

    function onEnterSleep() {
        isAwake = false;
    }

    function onExitSleep() {
        isAwake = true;
        Ui.requestUpdate();
    }

    // ---------- settings ----------
    function getSetting(key, def) {
        var v = null;
        try {
            v = Application.Properties.getValue(key);
        } catch (e) {
            v = null;
        }
        if (v == null) {
            return def;
        }
        return v;
    }

    function loadSettings() {
        cfgLeadingZero = getSetting("useLeadingZero", false);
        cfgDate = getSetting("dateFormat", 0);
        cfgShowProgress = getSetting("showProgressBar", true);
        if (Edition.isPremium()) {
            cfgTheme = getSetting("themeStyle", 0);
            cfgSubscreen = getSetting("subscreenField", 0);
            cfgBottomLeft = getSetting("bottomLeftField", 0);
            cfgBottomRight = getSetting("bottomRightField", 1);
            cfgProgressSource = getSetting("progressBarSource", 0);
            cfgLayout = getSetting("layoutStyle", 0);
        } else {
            cfgTheme = 0;
            cfgSubscreen = 0;
            cfgBottomLeft = 1;
            cfgBottomRight = 3;
            cfgProgressSource = 0;
            cfgLayout = 0;
        }
        if (cfgDate < 0 || cfgDate > 1) {
            cfgDate = 0;
        }
        if (cfgTheme < 0 || cfgTheme > 1) {
            cfgTheme = 0;
        }
        if (cfgSubscreen < 0 || cfgSubscreen > 3) {
            cfgSubscreen = 0;
        }
        if (cfgBottomLeft < 0 || cfgBottomLeft > 5) {
            cfgBottomLeft = 0;
        }
        if (cfgBottomRight < 0 || cfgBottomRight > 5) {
            cfgBottomRight = 1;
        }
        if (cfgProgressSource < 0 || cfgProgressSource > 1) {
            cfgProgressSource = 0;
        }
        if (cfgLayout < 0 || cfgLayout > 1) {
            cfgLayout = 0;
        }
        cfgSlot = [0, cfgBottomLeft, cfgBottomRight, 6];

        var light = Edition.isPremium() && cfgTheme == 1;
        var pal = light ? lightPal[0] : darkPal[0];
        bg = light ? Gfx.COLOR_WHITE : Gfx.COLOR_BLACK;
        fg = light ? Gfx.COLOR_BLACK : Gfx.COLOR_WHITE;
        dim = light ? Gfx.COLOR_DK_GRAY : Gfx.COLOR_LT_GRAY;
        track = light ? Gfx.COLOR_LT_GRAY : Gfx.COLOR_DK_GRAY;
        cBatt = pal[0];
        cSteps = pal[1];
        cHr = pal[2];
        cGold = light ? 0xB36B00 : 0xFFAA00;
        cRed = light ? 0xCC0000 : 0xFF0000;
    }

    // ---------- helpers ----------
    function clampRatio(value) {
        if (value < 0.0) {
            return 0.0;
        }
        if (value > 1.0) {
            return 1.0;
        }
        return value;
    }

    function drawProgress(dc, cx, cy, r, pct, color, pen) {
        pct = clampRatio(pct);
        var sweep = (pct * 360).toNumber();
        if (sweep < 1) {
            return;
        }
        dc.setPenWidth(pen);
        dc.setColor(color, Gfx.COLOR_TRANSPARENT);
        if (sweep >= 360) {
            dc.drawCircle(cx, cy, r);
            return;
        }
        var endDeg = 90 - sweep;
        while (endDeg < 0) {
            endDeg += 360;
        }
        dc.drawArc(cx, cy, r, Gfx.ARC_CLOCKWISE, 90, endDeg);
    }

    function pickTimeFont(dc, maxWidth) {
        var fonts = [Gfx.FONT_NUMBER_HOT, Gfx.FONT_NUMBER_MEDIUM, Gfx.FONT_NUMBER_MILD];
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(timeString, fonts[i]) <= maxWidth) {
                return fonts[i];
            }
        }
        return Gfx.FONT_NUMBER_MILD;
    }

    function fitText(dc, text, font, maxWidth) {
        if (maxWidth <= 0) {
            return "";
        }
        if (dc.getTextWidthInPixels(text, font) <= maxWidth) {
            return text;
        }

        var suffix = "...";
        if (dc.getTextWidthInPixels(suffix, font) > maxWidth) {
            suffix = "";
        }
        var end = text.length();
        while (end > 0) {
            end--;
            var candidate = text.substring(0, end) + suffix;
            if (dc.getTextWidthInPixels(candidate, font) <= maxWidth) {
                return candidate;
            }
        }
        return suffix;
    }

    function slotText(id) {
        if (id == 0) {
            return stepsStr + " st";
        }
        if (id == 1) {
            return hrStr + " bpm";
        }
        if (id == 2) {
            return battery.toNumber().toString() + "%";
        }
        if (id == 3) {
            return calStr + " kcal";
        }
        if (id == 4) {
            return distStr;
        }
        if (id == 5) {
            return altitudeStr;
        }
        return "";
    }

    function slotColor(id) {
        if (id == 0) {
            return stepsColor;
        }
        if (id == 1) {
            return cHr;
        }
        if (id == 2) {
            return battColor;
        }
        if (id == 3) {
            return cGold;
        }
        if (id == 4 || id == 5) {
            return dim;
        }
        return fg;
    }

    function progressValue() {
        var value = (Edition.isPremium() && cfgProgressSource == 1) ? battery / 100.0 : stepsPct;
        return clampRatio(value);
    }

    function progressColor() {
        return (Edition.isPremium() && cfgProgressSource == 1) ? battColor : stepsColor;
    }

    function subscreenText() {
        if (cfgSubscreen == 1) {
            return hrStr + " bpm";
        }
        if (cfgSubscreen == 2) {
            return notificationsStr;
        }
        if (cfgSubscreen == 3) {
            return "";
        }
        return battery.toNumber().toString() + "%";
    }

    function monoSlotLabel(id) {
        if (id == 0) { return "STEPS"; }
        if (id == 1) { return "HR / BPM"; }
        if (id == 2) { return "BATTERY"; }
        if (id == 3) { return "CAL / KCAL"; }
        if (id == 4) { return "DISTANCE"; }
        if (id == 5) { return "ALTITUDE"; }
        return "";
    }

    function monoSlotValue(id) {
        if (id == 0) { return stepsStr; }
        if (id == 1) { return hrStr; }
        if (id == 2) { return battery.toNumber().toString() + "%"; }
        if (id == 3) { return calStr; }
        if (id == 4) { return distStr; }
        if (id == 5) { return altitudeStr; }
        return "";
    }

    function drawMonoSlot(dc, id, x, labelY, valueY, maxWidth) {
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, labelY, Gfx.FONT_XTINY,
                    fitText(dc, monoSlotLabel(id), Gfx.FONT_XTINY, maxWidth),
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        dc.drawText(x, valueY, Gfx.FONT_TINY,
                    fitText(dc, monoSlotValue(id), Gfx.FONT_TINY, maxWidth),
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
    }

    function pickMonoTimeFont(dc, maxWidth, maxHeight) {
        var fonts = [Gfx.FONT_NUMBER_THAI_HOT, Gfx.FONT_NUMBER_HOT,
                     Gfx.FONT_NUMBER_MEDIUM, Gfx.FONT_NUMBER_MILD];
        var best = Gfx.FONT_NUMBER_MILD;
        var bestHeight = 0;
        for (var i = 0; i < fonts.size(); i++) {
            var height = dc.getFontHeight(fonts[i]);
            if (height <= maxHeight && height > bestHeight &&
                dc.getTextWidthInPixels(timeString, fonts[i]) <= maxWidth) {
                best = fonts[i];
                bestHeight = height;
            }
        }
        return best;
    }

    function drawSlot(dc, id, x, y, font, just, useColor, maxWidth) {
        if (id == 6) {
            return;
        }
        var text = fitText(dc, slotText(id), font, maxWidth);
        dc.setColor(useColor ? slotColor(id) : fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, just | Gfx.TEXT_JUSTIFY_VCENTER);
    }

    function drawBluetooth(dc, x, y, mono) {
        if (connected) {
            dc.setColor(mono ? fg : Gfx.COLOR_BLUE, Gfx.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, mono ? 2 : 4);
        } else if (!mono) {
            dc.setPenWidth(1);
            dc.setColor(track, Gfx.COLOR_TRANSPARENT);
            dc.drawCircle(x, y, 4);
        }
    }

    // ---------- data ----------
    function collectData(ds) {
        clockTime = Sys.getClockTime();

        // battery
        var stats = Sys.getSystemStats();
        battery = stats.battery;
        if (battery < 0) {
            battery = 0;
        } else if (battery > 100) {
            battery = 100;
        }
        battColor = cBatt;
        if (Edition.isPremium()) {
            if (battery < 20) {
                battColor = cRed;
            } else if (battery < 50 && cfgTheme == 0) {
                battColor = 0xFFD600;
            }
        }

        // activity
        var am = ActivityMonitor.getInfo();
        var steps = am.steps;
        var goal = am.stepGoal;
        stepsPct = 0.0;
        if (steps != null && goal != null && goal > 0) {
            stepsPct = clampRatio(steps.toFloat() / goal);
        }
        stepsColor = cSteps;
        if (Edition.isPremium() && stepsPct >= 1.0) {
            stepsColor = cGold;
        }
        stepsStr = (steps != null) ? steps.toString() : "--";
        calStr = (am.calories != null) ? am.calories.toString() : "--";

        var dist = am.distance;
        if (dist != null) {
            if (ds.distanceUnits == Sys.UNIT_STATUTE) {
                distStr = (dist / 160934.0).format("%.1f") + " mi";
            } else {
                distStr = (dist / 100000.0).format("%.1f") + " km";
            }
        } else {
            distStr = "-- km";
        }

        // heart rate
        var ai = Activity.getActivityInfo();
        var hr = (ai != null) ? ai.currentHeartRate : null;
        hrStr = (hr != null) ? hr.toString() : "--";
        altitudeStr = "-- m";
        if (ai != null && ai has :altitude && ai.altitude != null) {
            if (ds.distanceUnits == Sys.UNIT_STATUTE) {
                altitudeStr = (ai.altitude * 3.28084).format("%.0f") + " ft";
            } else {
                altitudeStr = ai.altitude.format("%.0f") + " m";
            }
        }

        notificationsStr = "0";
        if (ds has :notificationCount && ds.notificationCount != null) {
            notificationsStr = ds.notificationCount.toString();
        }

        // date
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var wd = days[info.day_of_week - 1];
        var dd = info.day.format("%02d");
        if (cfgDate == 1) {
            dateStr = wd + " " + dd;
        } else {
            dateStr = dd + " " + months[info.month - 1];
        }

        // time
        var hour = clockTime.hour;
        if (!ds.is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var hourText;
        if (cfgLeadingZero) {
            hourText = hour.format("%02d");
        } else {
            hourText = hour.format("%d");
        }
        timeString = hourText + ":" + clockTime.min.format("%02d");
        connected = ds.phoneConnected;
    }

    // ---------- main ----------
    function onUpdate(dc) {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        loadSettings();
        dc.setColor(fg, bg);
        dc.clear();

        var ds = Sys.getDeviceSettings();
        collectData(ds);
        var sub = null;
        if (Ui has :getSubscreen) {
            sub = Ui.getSubscreen();
        }
        if (sub != null || (ds.screenShape != Sys.SCREEN_SHAPE_ROUND && ds.screenShape != Sys.SCREEN_SHAPE_RECTANGLE)) {
            drawMono(dc, sub);
        } else if (ds.screenShape == Sys.SCREEN_SHAPE_ROUND) {
            drawRound(dc);
        } else {
            drawRect(dc);
        }
    }

    // ---------- round screens ----------
    function drawRound(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var u = h / 260.0;
        var r1 = (w < h ? cx : cy) - 5;
        var r2 = r1 - 11;
        var tickOuter = r2 - 8;
        var orbit = tickOuter - 14 * u;

        if (cfgShowProgress) {
            dc.setPenWidth(6);
            dc.setColor(track, Gfx.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, r1);
            drawProgress(dc, cx, cy, r1, progressValue(), progressColor(), 6);

        }

        if (Edition.isPremium() && cfgLayout == 0) {
            for (var i = 0; i < 12; i++) {
                var a = i * 30 * Math.PI / 180.0;
                var s = Math.sin(a);
                var c = Math.cos(a);
                var rIn = tickOuter - 6 * u;
                var pen = 2;
                var tickColor = dim;
                if (i % 3 == 0) {
                    rIn = tickOuter - 11 * u;
                    pen = 3;
                    tickColor = fg;
                }
                if (i == 0) {
                    tickColor = Gfx.COLOR_ORANGE;
                }
                dc.setPenWidth(pen);
                dc.setColor(tickColor, Gfx.COLOR_TRANSPARENT);
                dc.drawLine((cx + rIn * s).toNumber(), (cy - rIn * c).toNumber(),
                            (cx + tickOuter * s).toNumber(), (cy - tickOuter * c).toNumber());
            }

            if (isAwake) {
                var sa = clockTime.sec * 6 * Math.PI / 180.0;
                var dotR = (3 * u).toNumber();
                if (dotR < 3) {
                    dotR = 3;
                }
                dc.setColor(cRed, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle((cx + orbit * Math.sin(sa)).toNumber(), (cy - orbit * Math.cos(sa)).toNumber(), dotR);
            }
        }

        // time
        var timeFont = pickTimeFont(dc, w * 0.62);
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, cy, timeFont, timeString, Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // element directly under the clock (Slot 0)
        drawSlot(dc, cfgSlot[0], cx, cy + (38 * u).toNumber(), Gfx.FONT_XTINY,
                 Gfx.TEXT_JUSTIFY_CENTER, true, w * 0.72);

        // battery % and Bluetooth dot next to it
        var battText = battery.toNumber().toString() + "%";
        var battY = cy - (80 * u).toNumber();
        dc.setColor(battColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, battY, Gfx.FONT_XTINY, battText,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        drawBluetooth(dc, cx + dc.getTextWidthInPixels(battText, Gfx.FONT_XTINY) / 2 + 10, battY, false);

        // date
        dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (55 * u).toNumber(), Gfx.FONT_TINY,
                    fitText(dc, dateStr, Gfx.FONT_TINY, w * 0.78),
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // bottom left and right fields
        var bottomY = cy + (76 * u).toNumber();
        var fieldPad = (w * 0.14).toNumber();
        var fieldWidth = cx - fieldPad - 4;
        drawSlot(dc, cfgSlot[1], fieldPad, bottomY, Gfx.FONT_XTINY,
                 Gfx.TEXT_JUSTIFY_LEFT, true, fieldWidth);
        drawSlot(dc, cfgSlot[2], w - fieldPad, bottomY, Gfx.FONT_XTINY,
                 Gfx.TEXT_JUSTIFY_RIGHT, true, fieldWidth);
    }

    // ---------- rectangular color screens (Venu Sq) ----------
    function drawRect(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var pad = (w * 0.06).toNumber();
        var barW = w - 2 * pad;
        var barH = (h * 0.06).toNumber();
        if (barH < 6) {
            barH = 6;
        }
        var barY = (h * 0.63).toNumber();
        var topY = (h * 0.10).toNumber();
        var battText = battery.toNumber().toString() + "%";

        // date (left) and battery (right)
        var dateMaxWidth = w - 2 * pad - dc.getTextWidthInPixels(battText, Gfx.FONT_TINY) - 18;
        dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
        dc.drawText(pad, topY, Gfx.FONT_TINY, fitText(dc, dateStr, Gfx.FONT_TINY, dateMaxWidth),
                    Gfx.TEXT_JUSTIFY_LEFT | Gfx.TEXT_JUSTIFY_VCENTER);
        dc.setColor(battColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w - pad, topY, Gfx.FONT_TINY, battText,
                    Gfx.TEXT_JUSTIFY_RIGHT | Gfx.TEXT_JUSTIFY_VCENTER);
        drawBluetooth(dc, w - pad - dc.getTextWidthInPixels(battText, Gfx.FONT_TINY) - 10, topY, false);

        // time
        var timeFont = pickTimeFont(dc, w * 0.80);
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.38).toNumber(), timeFont, timeString,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // element directly under the clock (Slot 0)
        drawSlot(dc, cfgSlot[0], w / 2, (h * 0.54).toNumber(), Gfx.FONT_TINY,
                 Gfx.TEXT_JUSTIFY_CENTER, true, w * 0.82);

        if (cfgShowProgress) {
            var value = progressValue();
            dc.setPenWidth(1);
            dc.setColor(progressColor(), Gfx.COLOR_TRANSPARENT);
            if (cfgLayout == 0) {
                dc.drawRectangle(pad, barY, barW, barH);
            }
            var inset = (cfgLayout == 0) ? 2 : 0;
            var fill = ((barW - 2 * inset) * value).toNumber();
            if (fill > 0) {
                dc.fillRectangle(pad + inset, barY + inset, fill, barH - 2 * inset);
            }
        }

        // bottom fields
        var bottomY = (h * 0.88).toNumber();
        drawSlot(dc, cfgSlot[1], pad, bottomY, Gfx.FONT_XTINY,
                 Gfx.TEXT_JUSTIFY_LEFT, true, w / 2 - pad - 4);
        drawSlot(dc, cfgSlot[2], w - pad, bottomY, Gfx.FONT_XTINY,
                 Gfx.TEXT_JUSTIFY_RIGHT, true, w / 2 - pad - 4);
    }

    // ---------- monochrome screens with subscreen (Instinct) ----------
    function drawMono(dc, sub) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var pad = (w * 0.09).toNumber();

        var sx;
        var sy;
        var sw;
        var sh;
        if (sub != null) {
            sx = sub.x;
            sy = sub.y;
            sw = sub.width;
            sh = sub.height;
        } else {
            sx = (w * 0.60).toNumber();
            sy = 0;
            sw = w - sx;
            sh = (h * 0.40).toNumber();
        }
        var scx = sx + sw / 2;
        var scy = sy + sh / 2;
        var sr = ((sw < sh) ? sw : sh) / 2 - 3;

        if (cfgShowProgress) {
            dc.setPenWidth(1);
            dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
            dc.drawCircle(scx, scy, sr - 4);
            drawProgress(dc, scx, scy, sr - 4, progressValue(), fg, 4);
        }

        var subText = subscreenText();
        if (subText.length() > 0) {
            dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
            dc.drawText(scx, scy, Gfx.FONT_XTINY, fitText(dc, subText, Gfx.FONT_XTINY, sw - 8),
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        }
        drawBluetooth(dc, scx, scy + (sr * 0.55).toNumber(), true);

        // Date and header separator stay clear of the subscreen.
        var availW = sx - pad - 2;
        var dstr = dateStr;
        var dfont = Gfx.FONT_TINY;
        if (dc.getTextWidthInPixels(dstr, dfont) > availW) {
            dfont = Gfx.FONT_XTINY;
        }
        dstr = fitText(dc, dstr, dfont, availW);
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(pad, scy, dfont, dstr, Gfx.TEXT_JUSTIFY_LEFT | Gfx.TEXT_JUSTIFY_VCENTER);

        var tactical = cfgLayout == 0;
        var labelH = dc.getFontHeight(Gfx.FONT_XTINY);
        var valueH = dc.getFontHeight(Gfx.FONT_TINY);
        var bottomMargin = (h * 0.04).toNumber();
        var valueY = h - bottomMargin - valueH / 2;
        var labelY = valueY - valueH / 2 - labelH / 2;
        var separatorY = labelY - labelH / 2 - 3;
        var barH = 6;
        var barY = separatorY - barH - 3;
        var headerY = scy + dc.getFontHeight(dfont) / 2 + 3;
        var timeTop = sy + sh + 2;
        var timeBottom = cfgShowProgress ? barY - 2 : separatorY - 2;
        var timeFont = pickMonoTimeFont(dc, w - 2 * pad, timeBottom - timeTop);
        var timeY = (timeTop + timeBottom) / 2;

        if (tactical) {
            dc.setPenWidth(1);
            dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
            dc.drawLine(pad, headerY, sx - 3, headerY);
            dc.drawLine(pad, separatorY, w - pad, separatorY);
            dc.drawLine(w / 2, separatorY + 3, w / 2, h - bottomMargin);
        }

        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, timeY, timeFont, timeString, Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        if (cfgShowProgress) {
            var pct = progressValue();
            var barX = pad;
            var barW = w - 2 * pad;
            dc.setPenWidth(1);
            dc.drawRectangle(barX, barY, barW, barH);
            var fillW = ((barW - 2) * pct).toNumber();
            if (fillW > 0) {
                dc.fillRectangle(barX + 1, barY + 1, fillW, barH - 2);
            }
        }

        var monoLeft = Edition.isPremium() ? cfgSlot[1] : cfgSlot[0];
        var monoRight = Edition.isPremium() ? cfgSlot[2] : cfgSlot[1];
        var cellWidth = w / 2 - pad - 4;
        drawMonoSlot(dc, monoLeft, (pad + w / 2) / 2, labelY, valueY, cellWidth);
        drawMonoSlot(dc, monoRight, (w / 2 + w - pad) / 2, labelY, valueY, cellWidth);
    }
}