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

    // Dark Tech palette
    var bg = Gfx.COLOR_BLACK;
    var fg = Gfx.COLOR_WHITE;
    var dim = 0x8A94A6;
    var track = 0x262B33;
    var accent = 0x00D4FF;
    var cRed = 0xFF3B30;

    // data refreshed on every update
    var battery = 0.0;
    var battColor = 0x00D4FF;
    var stepsPct = 0.0;
    var stepsStr = "--";
    var calStr = "--";
    var distStr = "--";
    var altitudeStr = "--";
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
        bg = light ? Gfx.COLOR_WHITE : Gfx.COLOR_BLACK;
        fg = light ? Gfx.COLOR_BLACK : Gfx.COLOR_WHITE;
        dim = light ? 0x5A6577 : 0x8A94A6;
        track = light ? 0xD0D7DE : 0x262B33;
        accent = light ? 0x0077AA : 0x00D4FF;
        cRed = light ? 0xCC0000 : 0xFF3B30;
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

    function drawArcSegment(dc, cx, cy, r, startDeg, spanDeg, pct, color) {
        pct = clampRatio(pct);
        var clockwise = spanDeg < 0;
        var absSpan = clockwise ? -spanDeg : spanDeg;
        var sweep = (pct * absSpan).toNumber();
        if (sweep < 1) {
            return;
        }
        if (sweep > absSpan) {
            sweep = absSpan;
        }
        var endDeg = clockwise ? (startDeg - sweep) : (startDeg + sweep);
        while (endDeg < 0) {
            endDeg += 360;
        }
        while (endDeg >= 360) {
            endDeg -= 360;
        }
        dc.setColor(color, Gfx.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy, r, clockwise ? Gfx.ARC_CLOCKWISE : Gfx.ARC_COUNTER_CLOCKWISE, startDeg, endDeg);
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

    function slotLabel(id) {
        if (id == 0) {
            return "STEPS";
        }
        if (id == 1) {
            return "HR";
        }
        if (id == 2) {
            return "BATT";
        }
        if (id == 3) {
            return "KCAL";
        }
        if (id == 4) {
            return "DIST";
        }
        if (id == 5) {
            return "ALT";
        }
        return "";
    }

    function slotValue(id) {
        if (id == 0) {
            return stepsStr;
        }
        if (id == 1) {
            return hrStr;
        }
        if (id == 2) {
            return battery.toNumber().toString() + "%";
        }
        if (id == 3) {
            return calStr;
        }
        if (id == 4) {
            return distStr;
        }
        if (id == 5) {
            return altitudeStr;
        }
        return "";
    }

    function slotValueColor(id) {
        var val = slotValue(id);
        if (val.equals("--")) {
            return dim;
        }
        if (id == 0) {
            return accent;
        }
        if (id == 2) {
            return battColor;
        }
        return fg;
    }

    function drawMetricColumn(dc, id, x, labelY, valueY, maxWidth) {
        if (id == 6) {
            return;
        }
        var lbl = fitText(dc, slotLabel(id), Gfx.FONT_XTINY, maxWidth);
        dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, labelY, Gfx.FONT_XTINY, lbl,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        var rawVal = slotValue(id);
        var valFont = (dc.getTextWidthInPixels(rawVal, Gfx.FONT_TINY) <= maxWidth)
                      ? Gfx.FONT_TINY : Gfx.FONT_XTINY;
        var val = fitText(dc, rawVal, valFont, maxWidth);
        dc.setColor(slotValueColor(id), Gfx.COLOR_TRANSPARENT);
        dc.drawText(x, valueY, valFont, val,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
    }

    function drawMetricInline(dc, id, cx, y, maxWidth) {
        if (id == 6) {
            return;
        }
        var lbl = slotLabel(id);
        var val = fitText(dc, slotValue(id), Gfx.FONT_XTINY, maxWidth);
        var gap = 6;
        var lw = dc.getTextWidthInPixels(lbl, Gfx.FONT_XTINY);
        var vw = dc.getTextWidthInPixels(val, Gfx.FONT_XTINY);
        if (lw + gap + vw <= maxWidth) {
            var startX = cx - (lw + gap + vw) / 2;
            dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
            dc.drawText(startX, y, Gfx.FONT_XTINY, lbl,
                        Gfx.TEXT_JUSTIFY_LEFT | Gfx.TEXT_JUSTIFY_VCENTER);
            dc.setColor(slotValueColor(id), Gfx.COLOR_TRANSPARENT);
            dc.drawText(startX + lw + gap, y, Gfx.FONT_XTINY, val,
                        Gfx.TEXT_JUSTIFY_LEFT | Gfx.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.setColor(slotValueColor(id), Gfx.COLOR_TRANSPARENT);
            dc.drawText(cx, y, Gfx.FONT_XTINY, val,
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        }
    }

    function progressValue() {
        var value = (Edition.isPremium() && cfgProgressSource == 1) ? battery / 100.0 : stepsPct;
        return clampRatio(value);
    }

    function subscreenText() {
        if (cfgSubscreen == 1) {
            return hrStr.equals("--") ? "--" : (hrStr + " bpm");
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
        if (id == 1) { return "HR"; }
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

    function drawBluetooth(dc, x, y, mono) {
        if (connected) {
            dc.setColor(mono ? fg : accent, Gfx.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, mono ? 2 : 3);
        } else if (!mono) {
            dc.setPenWidth(1);
            dc.setColor(track, Gfx.COLOR_TRANSPARENT);
            dc.drawCircle(x, y, 3);
        }
    }

    // ---------- data ----------
    function collectData(ds) {
        clockTime = Sys.getClockTime();

        // battery: red ONLY below 20%, otherwise accent cyan
        var stats = Sys.getSystemStats();
        battery = stats.battery;
        if (battery < 0) {
            battery = 0;
        } else if (battery > 100) {
            battery = 100;
        }
        battColor = (battery < 20) ? cRed : accent;

        // activity
        var am = ActivityMonitor.getInfo();
        var steps = am.steps;
        var goal = am.stepGoal;
        stepsPct = 0.0;
        if (steps != null && goal != null && goal > 0) {
            stepsPct = clampRatio(steps.toFloat() / goal);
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
            distStr = "--";
        }

        // heart rate
        var ai = Activity.getActivityInfo();
        var hr = (ai != null) ? ai.currentHeartRate : null;
        hrStr = (hr != null) ? hr.toString() : "--";
        altitudeStr = "--";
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
        var rArc = (w < h ? cx : cy) - (6 * u).toNumber();
        var arcPen = (4 * u).toNumber();
        if (arcPen < 3) {
            arcPen = 3;
        }

        // Perimeter progress arcs: top = battery, bottom = steps
        if (cfgShowProgress) {
            dc.setPenWidth(arcPen);
            drawArcSegment(dc, cx, cy, rArc, 135, -90, 1.0, track);
            drawArcSegment(dc, cx, cy, rArc, 135, -90, battery / 100.0, battColor);

            drawArcSegment(dc, cx, cy, rArc, 225, 90, 1.0, track);
            drawArcSegment(dc, cx, cy, rArc, 225, 90, stepsPct, accent);
        }

        // Subtle side index marks at 9 and 3 o'clock for structural balance
        var tickOut = rArc;
        var tickIn = rArc - (6 * u).toNumber();
        dc.setPenWidth(2);
        dc.setColor(track, Gfx.COLOR_TRANSPARENT);
        dc.drawLine(cx - tickOut, cy, cx - tickIn, cy);
        dc.drawLine(cx + tickIn, cy, cx + tickOut, cy);

        if (Edition.isPremium() && cfgLayout == 0) {
            var tickOuter = rArc - (7 * u).toNumber();
            var orbit = tickOuter - (10 * u).toNumber();
            for (var i = 0; i < 12; i++) {
                var a = i * 30 * Math.PI / 180.0;
                var s = Math.sin(a);
                var c = Math.cos(a);
                var rIn = tickOuter - ((i % 3 == 0) ? 7 : 4) * u;
                dc.setPenWidth((i % 3 == 0) ? 2 : 1);
                dc.setColor((i == 0) ? accent : ((i % 3 == 0) ? dim : track), Gfx.COLOR_TRANSPARENT);
                dc.drawLine((cx + rIn * s).toNumber(), (cy - rIn * c).toNumber(),
                            (cx + tickOuter * s).toNumber(), (cy - tickOuter * c).toNumber());
            }

            if (isAwake) {
                var sa = clockTime.sec * 6 * Math.PI / 180.0;
                var dotR = (3 * u).toNumber();
                if (dotR < 2) {
                    dotR = 2;
                }
                dc.setColor(accent, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle((cx + orbit * Math.sin(sa)).toNumber(), (cy - orbit * Math.cos(sa)).toNumber(), dotR);
            }
        }

        // Battery % + Bluetooth dot (top, cleanly below top battery arc)
        var battText = battery.toNumber().toString() + "%";
        var battY = cy - (94 * u).toNumber();
        dc.setColor(battColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, battY, Gfx.FONT_XTINY, battText,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        drawBluetooth(dc, cx + dc.getTextWidthInPixels(battText, Gfx.FONT_XTINY) / 2 + 9, battY, false);

        // Date (cool slate gray)
        dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - (70 * u).toNumber(), Gfx.FONT_TINY,
                    fitText(dc, dateStr, Gfx.FONT_TINY, (w * 0.68).toNumber()),
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // Time (slightly above center to give wide chord room for lower metrics)
        var timeY = cy - (18 * u).toNumber();
        var timeFont = pickTimeFont(dc, (w * 0.68).toNumber());
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(cx, timeY, timeFont, timeString,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // Thin structural dividers separating time from bottom metrics
        var divY = cy + (20 * u).toNumber();
        var divHalf = (78 * u).toNumber();
        dc.setPenWidth(1);
        dc.setColor(track, Gfx.COLOR_TRANSPARENT);
        dc.drawLine(cx - divHalf, divY, cx + divHalf, divY);
        dc.drawLine(cx, divY + (6 * u).toNumber(), cx, cy + (64 * u).toNumber());

        // Bottom-left and bottom-right metrics (inset well inside the circular safe zone)
        var colOffset = (42 * u).toNumber();
        var colMaxW = (72 * u).toNumber();
        var labelY = cy + (34 * u).toNumber();
        var valueY = cy + (54 * u).toNumber();
        drawMetricColumn(dc, cfgSlot[1], cx - colOffset, labelY, valueY, colMaxW);
        drawMetricColumn(dc, cfgSlot[2], cx + colOffset, labelY, valueY, colMaxW);

        // Bottom-center steps readout above the bottom steps arc
        drawMetricInline(dc, cfgSlot[0], cx, cy + (84 * u).toNumber(), (w * 0.56).toNumber());
    }

    // ---------- rectangular color screens (Venu Sq) ----------
    function drawRect(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var pad = (w * 0.07).toNumber();
        var barW = w - 2 * pad;
        var barH = (h * 0.02).toNumber();
        if (barH < 3) {
            barH = 3;
        }
        var topY = (h * 0.10).toNumber();
        var battText = battery.toNumber().toString() + "%";

        // Top row: date (left) and battery + BT dot (right)
        var battW = dc.getTextWidthInPixels(battText, Gfx.FONT_TINY);
        var dateMaxW = w - 2 * pad - battW - 20;
        dc.setColor(dim, Gfx.COLOR_TRANSPARENT);
        dc.drawText(pad, topY, Gfx.FONT_TINY, fitText(dc, dateStr, Gfx.FONT_TINY, dateMaxW),
                    Gfx.TEXT_JUSTIFY_LEFT | Gfx.TEXT_JUSTIFY_VCENTER);
        dc.setColor(battColor, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w - pad, topY, Gfx.FONT_TINY, battText,
                    Gfx.TEXT_JUSTIFY_RIGHT | Gfx.TEXT_JUSTIFY_VCENTER);
        drawBluetooth(dc, w - pad - battW - 10, topY, false);

        // Top thin battery progress bar
        if (cfgShowProgress) {
            var topBarY = (h * 0.18).toNumber();
            dc.setColor(track, Gfx.COLOR_TRANSPARENT);
            dc.fillRectangle(pad, topBarY, barW, barH);
            var battFill = (barW * clampRatio(battery / 100.0)).toNumber();
            if (battFill > 0) {
                dc.setColor(battColor, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(pad, topBarY, battFill, barH);
            }
        }

        // Main time
        var timeFont = pickTimeFont(dc, (w * 0.82).toNumber());
        dc.setColor(fg, Gfx.COLOR_TRANSPARENT);
        dc.drawText(w / 2, (h * 0.37).toNumber(), timeFont, timeString,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // Thin structural dividers
        var divY = (h * 0.54).toNumber();
        dc.setPenWidth(1);
        dc.setColor(track, Gfx.COLOR_TRANSPARENT);
        dc.drawLine(pad, divY, w - pad, divY);
        dc.drawLine(w / 2, divY + 5, w / 2, (h * 0.76).toNumber());

        // Two-column metrics (left = Slot 1, right = Slot 2)
        var colMaxW = w / 2 - pad - 8;
        var labelY = (h * 0.61).toNumber();
        var valueY = (h * 0.71).toNumber();
        drawMetricColumn(dc, cfgSlot[1], (pad + w / 2) / 2, labelY, valueY, colMaxW);
        drawMetricColumn(dc, cfgSlot[2], (w / 2 + w - pad) / 2, labelY, valueY, colMaxW);

        // Bottom steps readout + thin steps progress bar
        drawMetricInline(dc, cfgSlot[0], w / 2, (h * 0.83).toNumber(), barW);
        if (cfgShowProgress) {
            var botBarY = (h * 0.91).toNumber();
            dc.setColor(track, Gfx.COLOR_TRANSPARENT);
            dc.fillRectangle(pad, botBarY, barW, barH);
            var stepsFill = (barW * stepsPct).toNumber();
            if (stepsFill > 0) {
                dc.setColor(accent, Gfx.COLOR_TRANSPARENT);
                dc.fillRectangle(pad, botBarY, stepsFill, barH);
            }
        }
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