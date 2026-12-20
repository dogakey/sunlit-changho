import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class SunlitChanghoView extends WatchUi.WatchFace {

    private var mIsAwake as Boolean = true;
    private var mBgBitmap as BitmapResource? = null;
    private var mFontWd as FontResource? = null;
    private var mFontDig as FontResource? = null;
    private var mFontSeal as FontResource? = null;

    // Label language (0 = Korean, drawn with the bundled fonts; others use baked bitmaps)
    private var mLang as Number = 0;
    private var mLangWdBmp as BitmapResource? = null;
    private var mLoadedLangWd as Number = -1;
    private var mSealBmp as BitmapResource? = null;
    private var mLoadedSeal as Number = -1;

    // Sunrise/sunset cache per local day (Seoul defaults 07:28, 17:15)
    private var mSunCacheKey as Number = -1;
    private var mSunriseMin as Number = 448;
    private var mSunsetMin as Number = 1035;

    private var mStepStart as Number = -1;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
    }

    function onShow() as Void {
        mIsAwake = true;
        updateLang();
        loadResources();
    }

    function onHide() as Void {
        mBgBitmap = null;
        mFontWd = null;
        mFontDig = null;
        mFontSeal = null;
        mLangWdBmp = null;
        mLoadedLangWd = -1;
        mSealBmp = null;
        mLoadedSeal = -1;
    }

    function onEnterSleep() as Void {
        mIsAwake = false;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        mIsAwake = true;
        WatchUi.requestUpdate();
    }

    function onSettingsChanged() as Void {
        updateLang();
        WatchUi.requestUpdate();
    }

    private function loadResources() as Void {
        if (mBgBitmap == null) {
            mBgBitmap = WatchUi.loadResource(Rez.Drawables.BgChangho) as BitmapResource;
        }
        if (mFontWd == null) {
            mFontWd = WatchUi.loadResource(Rez.Fonts.FontHanjiWd) as FontResource;
            mFontDig = WatchUi.loadResource(Rez.Fonts.FontHanjiDig) as FontResource;
            mFontSeal = WatchUi.loadResource(Rez.Fonts.FontHanjiSeal) as FontResource;
        }
    }

    // Setting (0 = auto, 1..12 = language number + 1) wins; auto follows the watch language,
    // and languages without labels fall back to English.
    private function resolveLang() as Number {
        if (TestHook.FORCE_LANG >= 0 && TestHook.FORCE_LANG < LangRes.COUNT) {
            return TestHook.FORCE_LANG;
        }
        try {
            var p = Properties.getValue("LabelLang");
            var v = 0;
            if (p instanceof Number) {
                v = p as Number;
            } else if (p instanceof String) {
                var n = (p as String).toNumber();
                if (n != null) {
                    v = n;
                }
            }
            if (v >= 1 && v <= LangRes.COUNT) {
                return v - 1;
            }
        } catch (ex) {
        }
        var ds = System.getDeviceSettings();
        if (!(ds has :systemLanguage)) {
            return 1;
        }
        switch (ds.systemLanguage) {
            case System.LANGUAGE_KOR: return 0;
            case System.LANGUAGE_ENG: return 1;
            case System.LANGUAGE_JPN: return 2;
            case System.LANGUAGE_CHS: return 3;
            case System.LANGUAGE_CHT: return 4;
            case System.LANGUAGE_SPA: return 5;
            case System.LANGUAGE_FRE: return 6;
            case System.LANGUAGE_DEU: return 7;
            case System.LANGUAGE_ITA: return 8;
            case System.LANGUAGE_POR: return 9;
            case System.LANGUAGE_RUS: return 10;
            case System.LANGUAGE_VIE: return 11;
            default: return 1;
        }
    }

    private function updateLang() as Void {
        var lang = resolveLang();
        if (lang != mLang) {
            mLang = lang;
            mLangWdBmp = null;
            mLoadedLangWd = -1;
            mSealBmp = null;
            mLoadedSeal = -1;
        }
    }

    private function ensureLangWd(wdIdx as Number) as Void {
        if (mLang == 0) {
            mLangWdBmp = null;
            mLoadedLangWd = -1;
            return;
        }
        var key = (mLang * 10) + wdIdx;
        if (mLoadedLangWd == key && mLangWdBmp != null) {
            return;
        }
        mLangWdBmp = null;
        mLangWdBmp = WatchUi.loadResource(LangRes.hanjiWd(mLang, wdIdx)) as BitmapResource;
        mLoadedLangWd = key;
    }

    private function ensureSeal(wordIdx as Number) as Void {
        if (mLang == 0) {
            mSealBmp = null;
            mLoadedSeal = -1;
            return;
        }
        var key = (mLang * 10) + wordIdx;
        if (mLoadedSeal == key && mSealBmp != null) {
            return;
        }
        mSealBmp = null;
        mSealBmp = WatchUi.loadResource(LangRes.seal(mLang, wordIdx)) as BitmapResource;
        mLoadedSeal = key;
    }

    private function nowMoment() as Time.Moment {
        if (TestHook.FORCE_EPOCH == 0) {
            return Time.now();
        }
        var e = TestHook.FORCE_EPOCH;
        if (TestHook.FORCE_STEP > 0) {
            var t = System.getTimer();
            if (mStepStart < 0) {
                mStepStart = t;
            }
            e += ((t - mStepStart) / 1000) * TestHook.FORCE_STEP;
        }
        return new Time.Moment(e);
    }

    private function localInfoAt(m as Time.Moment) as Gregorian.Info {
        if (TestHook.FORCE_EPOCH == 0) {
            return Gregorian.info(m, Time.FORMAT_SHORT);
        }
        return Gregorian.utcInfo(m.add(new Time.Duration(TestHook.FORCE_TZ_SEC)), Time.FORMAT_SHORT);
    }

    private function updateSunTimesIfNeeded(now as Time.Moment, info as Gregorian.Info) as Void {
        var key = (info.year * 10000) + (info.month * 100) + info.day;
        if (key == mSunCacheKey) {
            return;
        }
        var pair = AstroCalc.getSunriseSunsetMinutes(now, info);
        mSunriseMin = pair[0];
        mSunsetMin = pair[1];
        mSunCacheKey = key;
    }

    function onUpdate(dc as Dc) as Void {
        loadResources();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var now = nowMoment();
        var info = localInfoAt(now);
        updateSunTimesIfNeeded(now, info);

        var wdIdx = (info.day_of_week - 1) % 7;
        if (wdIdx < 0) {
            wdIdx += 7;
        }
        var nowMin = info.hour * 60 + info.min;
        ensureLangWd(wdIdx);
        ensureSeal(ChanghoRenderer.timeWordIndex(nowMin, mSunriseMin, mSunsetMin));

        var awake = mIsAwake && !TestHook.FORCE_SLEEP;
        if (awake && mBgBitmap != null) {
            dc.drawBitmap(0, 0, mBgBitmap);
        }
        if (mFontWd != null && mFontDig != null && mFontSeal != null) {
            ChanghoRenderer.draw(
                dc, info, mSunriseMin, mSunsetMin, awake, now.value() / 60,
                mFontWd, mFontDig, mFontSeal, mLangWdBmp, mSealBmp
            );
        }
    }
}
