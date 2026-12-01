// creator: dawid halamoda
import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

module Cfg {

    const FONT_COUNT = 4;

    const COLORS = [0xFF8C1A, 0x1E90FF, 0xFF3B30, 0x34C759, 0xFFD60A, 0xFFFFFF];

    function fontName(i as Number) as String {
        var ids = [Rez.Strings.Font0, Rez.Strings.Font1, Rez.Strings.Font2, Rez.Strings.Font3];
        return WatchUi.loadResource(ids[i]) as String;
    }

    function colorName(i as Number) as String {
        var ids = [Rez.Strings.Color0, Rez.Strings.Color1, Rez.Strings.Color2,
                   Rez.Strings.Color3, Rez.Strings.Color4, Rez.Strings.Color5];
        return WatchUi.loadResource(ids[i]) as String;
    }

    function getNum(key as String, def as Number, count as Number) as Number {
        var v = Application.Properties.getValue(key);
        if (v instanceof Number && v >= 0 && v < count) {
            return v;
        }
        return def;
    }

    function getBool(key as String, def as Boolean) as Boolean {
        var v = Application.Properties.getValue(key);
        return (v instanceof Boolean) ? v : def;
    }

    function setValue(key as String, value as Number or Boolean) as Void {
        Application.Properties.setValue(key, value);
    }

    function color(key as String, def as Number) as Number {
        return COLORS[getNum(key, def, COLORS.size())] as Number;
    }
}
