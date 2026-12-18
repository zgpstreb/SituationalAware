using Toybox.Application;
using Toybox.Graphics;
using Toybox.WatchUi;

(:glance)
class ExplorerApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getGlanceView() {
        return [new ExplorerGlance()];
    }

    function getInitialView() {
        var view = new ExplorerView();
        return [view, new ExplorerInput(view)];
    }
}

(:glance)
class ExplorerGlance extends WatchUi.GlanceView {
    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var align = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var x = dc.getWidth()/2;
        var y = dc.getHeight()/2;
        var font = Graphics.FONT_XTINY;
        var line = dc.getFontHeight(font);
        var fits = line * 2 <= dc.getHeight();
        dc.drawText(x, fits ? y-line/2 : y, font, "Explorer", align);
        if (fits) {
            dc.setColor(0x55CCFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y+line/2, font, "Sun & Moon", align);
        }
    }
}

class ExplorerInput extends WatchUi.BehaviorDelegate {
    private var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() { return _view.move(1); }
    function onPreviousPage() { return _view.move(-1); }
    function onSelect() { return _view.selectPage(); }
    function onBack() { return _view.back(); }

    function onTap(event) {
        return _view.tap(event.getCoordinates()[1]);
    }
}
