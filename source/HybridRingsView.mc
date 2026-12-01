// creator: dawid halamoda
import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class HybridRingsView extends WatchUi.WatchFace {

    private const COLOR_HAND   = 0xFFFFFF;
    private const COLOR_DATE   = 0xBBBBBB;
    private const COLOR_HEART  = 0xFF1F5A;
    private const COLOR_STEPS  = 0x2F8FFF;
    private const COLOR_AOD    = 0x666666;

    private var _days as Array<String> = [] as Array<String>;

    private var _baseX as Number = 195;
    private var _baseY as Number = 195;
    private var _cx as Number = 195;
    private var _cy as Number = 195;
    private var _r as Number = 195;
    private var _lowPower as Boolean = false;

    private var _colorDay as Number = 0xFF8C1A;
    private var _colorSec as Number = 0x1E90FF;
    private var _showSeconds as Boolean = true;
    private var _showDigital as Boolean = true;

    private var _fontStyle as Number = -1;
    private var _fNum as Graphics.FontType = Graphics.FONT_SMALL;
    private var _fTime as Graphics.FontType = Graphics.FONT_NUMBER_MILD;
    private var _fSmall as Graphics.FontType = Graphics.FONT_TINY;

    private var _heartPts as Array<[Float, Float]>? = null;

    function initialize() {
        WatchFace.initialize();
        var ids = [Rez.Strings.Day1, Rez.Strings.Day2, Rez.Strings.Day3, Rez.Strings.Day4,
                   Rez.Strings.Day5, Rez.Strings.Day6, Rez.Strings.Day7];
        _days = new Array<String>[ids.size()];
        for (var i = 0; i < ids.size(); i++) {
            _days[i] = WatchUi.loadResource(ids[i]) as String;
        }
        readSettings();
    }

    private function readSettings() as Void {
        _colorDay = Cfg.color("DayColor", 0);
        _colorSec = Cfg.color("SecColor", 1);
        _showSeconds = Cfg.getBool("ShowSeconds", true);
        _showDigital = Cfg.getBool("ShowDigital", true);

        var style = Cfg.getNum("FontStyle", 2, Cfg.FONT_COUNT);
        if (style == _fontStyle) {
            return;
        }
        _fontStyle = style;
        if (style == 0) {
            _fNum = Graphics.FONT_SMALL;
            _fTime = Graphics.FONT_NUMBER_MILD;
            _fSmall = Graphics.FONT_TINY;
            return;
        }
        var sets = [
            [Rez.Fonts.SportNum,   Rez.Fonts.SportTime,   Rez.Fonts.SportSmall],
            [Rez.Fonts.NarrowNum,  Rez.Fonts.NarrowTime,  Rez.Fonts.NarrowSmall],
            [Rez.Fonts.ElegantNum, Rez.Fonts.ElegantTime, Rez.Fonts.ElegantSmall]
        ];
        var s = sets[style - 1];
        _fNum = WatchUi.loadResource(s[0]) as Graphics.FontType;
        _fTime = WatchUi.loadResource(s[1]) as Graphics.FontType;
        _fSmall = WatchUi.loadResource(s[2]) as Graphics.FontType;
    }

    function onLayout(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        _baseX = w / 2;
        _baseY = h / 2;
        _cx = _baseX;
        _cy = _baseY;
        _r = (w < h ? w : h) / 2;
    }

    function onEnterSleep() as Void {
        _lowPower = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _lowPower = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        readSettings();
        var clock = System.getClockTime();

        if (_lowPower) {
            drawLowPower(dc, clock);
            return;
        }

        _cx = _baseX;
        _cy = _baseY;
        drawTicks(dc);
        drawNumbers(dc, COLOR_HAND);
        if (_showDigital) {
            drawDigitalTime(dc, clock);
        }
        drawDate(dc);
        drawStats(dc);
        drawHands(dc, clock, COLOR_HAND, true);
    }

    private function drawLowPower(dc as Dc, clock as System.ClockTime) as Void {
        var shift = (clock.min % 5) - 2;
        _cx = _baseX + shift;
        _cy = _baseY - shift;
        drawNumbers(dc, 0x555555);
        drawHands(dc, clock, COLOR_AOD, false);
    }

    private function sc(v as Numeric) as Number {
        return (v * _r / 195.0).toNumber();
    }

    private function drawTicks(dc as Dc) as Void {
        dc.setColor(COLOR_HAND, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(sc(4));
        var rOut = _r - sc(8);
        var rIn = _r - sc(22);
        for (var i = 0; i < 12; i++) {
            if (i % 3 == 0) {
                continue;
            }
            var a = i * Math.PI / 6.0;
            var s = Math.sin(a);
            var c = Math.cos(a);
            dc.drawLine(_cx + s * rIn, _cy - c * rIn, _cx + s * rOut, _cy - c * rOut);
        }
        dc.setPenWidth(1);
    }

    private function drawNumbers(dc as Dc, color as Number) as Void {
        var font = _fNum;
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var rr = _r - sc(30);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _cy - rr, font, "12", just);
        dc.drawText(_cx + rr, _cy, font, "3", just);
        dc.drawText(_cx, _cy + rr, font, "6", just);
        dc.drawText(_cx - rr, _cy, font, "9", just);
    }

    private function drawDigitalTime(dc as Dc, clock as System.ClockTime) as Void {
        var hour = clock.hour;
        if (!System.getDeviceSettings().is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        var text = hour.format("%02d") + ":" + clock.min.format("%02d");
        dc.setColor(COLOR_HAND, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _cy - sc(75), _fTime, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawDate(dc as Dc) as Void {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dow = info.day_of_week as Number;
        var month = info.month as Number;
        var dayText = _days[dow - 1] + " ";
        var dateText = info.day.format("%02d") + "." + month.format("%02d");

        var font = _fSmall;
        var just = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var w1 = dc.getTextWidthInPixels(dayText, font);
        var w2 = dc.getTextWidthInPixels(dateText, font);
        var x0 = _cx - (w1 + w2) / 2;
        var y = _cy + sc(58);
        dc.setColor(_colorDay, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x0, y, font, dayText, just);
        dc.setColor(COLOR_DATE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x0 + w1, y, font, dateText, just);
    }

    private function drawStats(dc as Dc) as Void {
        var y = _cy + sc(100);
        var font = _fSmall;
        var just = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

        var hr = getHeartRate();
        var hx = _cx - sc(78);
        drawHeart(dc, hx, y, sc(8));
        dc.setColor(COLOR_HAND, Graphics.COLOR_TRANSPARENT);
        dc.drawText(hx + sc(14), y, font, hr != null ? hr.toString() : "--", just);

        var steps = ActivityMonitor.getInfo().steps;
        var sx = _cx + sc(18);
        drawSteps(dc, sx, y);
        dc.setColor(COLOR_HAND, Graphics.COLOR_TRANSPARENT);
        dc.drawText(sx + sc(13), y, font, steps != null ? steps.toString() : "--", just);
    }

    private function getHeartRate() as Number? {
        var act = Activity.getActivityInfo();
        if (act != null && act.currentHeartRate != null) {
            return act.currentHeartRate;
        }
        if (ActivityMonitor has :getHeartRateHistory) {
            var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
            if (sample != null && sample.heartRate != null
                && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                return sample.heartRate;
            }
        }
        return null;
    }

    private function heartShape() as Array<[Float, Float]> {
        if (_heartPts == null) {
            var n = 40;
            var pts = new Array<[Float, Float]>[n];
            for (var i = 0; i < n; i++) {
                var t = 2.0 * Math.PI * i / n;
                var st = Math.sin(t);
                var hx = 16.0 * st * st * st;
                var hy = 13.0 * Math.cos(t) - 5.0 * Math.cos(2 * t) - 2.0 * Math.cos(3 * t) - Math.cos(4 * t);
                pts[i] = [hx.toFloat(), (-hy - 2.5).toFloat()];
            }
            _heartPts = pts;
        }
        return _heartPts as Array<[Float, Float]>;
    }

    private function drawHeart(dc as Dc, x as Number, y as Number, s as Number) as Void {
        dc.setColor(COLOR_HEART, Graphics.COLOR_TRANSPARENT);
        var k = (s + 1) / 16.0;
        var src = heartShape();
        var pts = new Array<[Float, Float]>[src.size()];
        for (var i = 0; i < src.size(); i++) {
            var p = src[i];
            pts[i] = [(x + p[0] * k).toFloat(), (y + p[1] * k).toFloat()];
        }
        dc.fillPolygon(pts);
    }

    private function drawSteps(dc as Dc, x as Number, y as Number) as Void {
        dc.setColor(COLOR_STEPS, Graphics.COLOR_TRANSPARENT);
        dc.fillEllipse(x - sc(4), y - sc(4), sc(3), sc(5));
        dc.fillEllipse(x + sc(4), y, sc(3), sc(5));
        dc.fillCircle(x - sc(4), y + sc(4), sc(2));
        dc.fillCircle(x + sc(4), y + sc(8), sc(2));
    }

    private function drawHands(dc as Dc, clock as System.ClockTime, color as Number, awake as Boolean) as Void {
        var hourA = ((clock.hour % 12) + clock.min / 60.0) * Math.PI / 6.0;
        var minA = (clock.min + (awake ? clock.sec / 60.0 : 0)) * Math.PI / 30.0;
        var back = awake ? sc(14) : 0;
        var hw = sc(5);

        drawHand(dc, hourA, back, sc(95), hw, color);
        drawHand(dc, minA, back, sc(150), hw, color);

        if (awake) {
            if (_showSeconds) {
                var secA = clock.sec * Math.PI / 30.0;
                var s = Math.sin(secA);
                var c = Math.cos(secA);
                dc.setColor(_colorSec, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(sc(2));
                dc.drawLine(_cx - s * sc(25), _cy + c * sc(25), _cx + s * sc(165), _cy - c * sc(165));
                dc.setPenWidth(1);
            }

            dc.setColor(COLOR_HAND, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_cx, _cy, sc(8));
            dc.setColor(_colorSec, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_cx, _cy, sc(4));
        }
    }

    private function drawHand(dc as Dc, angle as Float, back as Number, len as Number, hw as Number, color as Number) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        fillHand(dc, angle, back, len, hw + 2);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        fillHand(dc, angle, back, len, hw);
    }

    private function fillHand(dc as Dc, angle as Float, back as Number, len as Number, hw as Number) as Void {
        var s = Math.sin(angle);
        var c = Math.cos(angle);
        var tx = _cx + s * len;
        var ty = _cy - c * len;
        var bx = _cx - s * back;
        var by = _cy + c * back;
        dc.fillPolygon([
            [bx + c * hw, by + s * hw],
            [bx - c * hw, by - s * hw],
            [tx - c * hw, ty - s * hw],
            [tx + c * hw, ty + s * hw]
        ]);
        dc.fillCircle(tx, ty, hw);
        dc.fillCircle(bx, by, hw);
    }
}
