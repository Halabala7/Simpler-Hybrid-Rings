// creator: dawid halamoda
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.SettingsTitle) as String});

        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.FontTitle) as String,
            Cfg.fontName(Cfg.getNum("FontStyle", 2, Cfg.FONT_COUNT)), :font, null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.DayColorTitle) as String,
            Cfg.colorName(Cfg.getNum("DayColor", 0, Cfg.COLORS.size())), :dayColor, null));
        addItem(new WatchUi.MenuItem(WatchUi.loadResource(Rez.Strings.SecColorTitle) as String,
            Cfg.colorName(Cfg.getNum("SecColor", 1, Cfg.COLORS.size())), :secColor, null));
        addItem(new WatchUi.ToggleMenuItem(WatchUi.loadResource(Rez.Strings.ShowSecondsTitle) as String,
            null, :showSeconds, Cfg.getBool("ShowSeconds", true), null));
        addItem(new WatchUi.ToggleMenuItem(WatchUi.loadResource(Rez.Strings.ShowDigitalTitle) as String,
            null, :showDigital, Cfg.getBool("ShowDigital", true), null));
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();

        if (id == :font) {
            var v = (Cfg.getNum("FontStyle", 2, Cfg.FONT_COUNT) + 1) % Cfg.FONT_COUNT;
            Cfg.setValue("FontStyle", v);
            item.setSubLabel(Cfg.fontName(v));
        } else if (id == :dayColor) {
            var v = (Cfg.getNum("DayColor", 0, Cfg.COLORS.size()) + 1) % Cfg.COLORS.size();
            Cfg.setValue("DayColor", v);
            item.setSubLabel(Cfg.colorName(v));
        } else if (id == :secColor) {
            var v = (Cfg.getNum("SecColor", 1, Cfg.COLORS.size()) + 1) % Cfg.COLORS.size();
            Cfg.setValue("SecColor", v);
            item.setSubLabel(Cfg.colorName(v));
        } else if (item instanceof WatchUi.ToggleMenuItem) {
            var key = (id == :showSeconds) ? "ShowSeconds" : "ShowDigital";
            Cfg.setValue(key, item.isEnabled());
        }
        WatchUi.requestUpdate();
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
