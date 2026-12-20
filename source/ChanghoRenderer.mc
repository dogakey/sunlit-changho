import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Sunlit Changho face. Draw order keeps the scroll and the seal above the hands:
// background (caller) -> hand shadows -> hands -> scroll/seal shadows -> scroll -> seal.
module ChanghoRenderer {

    const C = 227.0f;
    const COLOR_ORANGE = 0xF0501E;
    const COLOR_SEAL = 0xCE3A1E;
    const COLOR_INK = 0x1F2328;
    const COLOR_HAND_L = 0x2A2420;
    const COLOR_HAND_R = 0x161210;
    const COLOR_HAND_EDGE = 0xFFF8E8;
    const COLOR_RIDGE = 0x786858;
    const COLOR_SECOND = 0xC8341C;
    const COLOR_SEAL_TEXT = 0xFBF3EA;
    const COLOR_SILK = 0xCBC2AF;
    const COLOR_PAPER = 0xF6F1E4;
    const COLOR_PAPER_LINE = 0x8F7D5E;

    // Sleep screen colours: dim, outlines only
    const COLOR_DIM = 0x8E8472;
    // hour copper, minute ivory: different hue and brightness so the pieces left outside the scroll
    // and the seal still tell which hand they belong to
    const COLOR_DIM_HOUR = 0xA8682E;
    const COLOR_DIM_MIN = 0xCFC6AE;
    const COLOR_DIM_TICK = 0x6E665A;
    const COLOR_DIM_SEAL = 0x7A2E18;

    // Scroll (same geometry as the earlier hanji face, scale 1.3): centre x, top/bottom of the silk
    const SCROLL_CX = 305;
    const SCROLL_TOP = 145;
    const SCROLL_BOT = 285;
    const SCROLL_W = 47;

    // Seal centre
    const SEAL_NX = 160;
    const SEAL_NY = 277;

    const WD_CHARS = [ "일", "월", "화", "수", "목", "금", "토" ];

    // Leaf-shaped hands, right half (x >= 0), y down; tip at y = -length.
    // hour: length 150, width 11, tail 18; minute: length 198, width 8, tail 22
    const HOUR_HALF = [
        [ 0.0f, 18.0f ], [ 3.52f, 12.0f ], [ 5.5f, -48.0f ], [ 3.3f, -117.0f ], [ 0.0f, -150.0f ]
    ];
    const MIN_HALF = [
        [ 0.0f, 22.0f ], [ 2.56f, 16.0f ], [ 4.0f, -63.36f ], [ 2.4f, -154.44f ], [ 0.0f, -198.0f ]
    ];

    // Time-word order: dawn, morning, midday, dusk, evening, night (same order as the seal bitmaps)
    function timeWordIndex(nowMin as Number, srMin as Number, ssMin as Number) as Number {
        if (nowMin < srMin + 30) {
            return 0;
        }
        if (nowMin < 660) {
            return 1;
        }
        if (nowMin < ssMin - 90) {
            return 2;
        }
        if (nowMin < ssMin + 30) {
            return 3;
        }
        if (nowMin < 1320) {
            return 4;
        }
        return 5;
    }

    function timeWordChars(idx as Number) as Array<String> {
        switch (idx) {
            case 0: return [ "새", "벽", "녘" ];
            case 1: return [ "아", "침" ];
            case 2: return [ "한", "낮" ];
            case 3: return [ "해", "거", "름" ];
            case 4: return [ "저", "녁" ];
            default: return [ "한", "밤" ];
        }
    }

    function fullPoly(halfPts as Array<Array<Float>>, angleDeg as Float, cx as Float, cy as Float) as Array<Array<Number>> {
        var l = DrawUtil.rotatePoints(halfPts, cx, cy, angleDeg, true);
        var r = DrawUtil.rotatePoints(halfPts, cx, cy, angleDeg, false);
        var n = halfPts.size();
        var full = new Array<Array<Number>>[n * 2];
        for (var i = 0; i < n; i++) {
            full[i] = l[i];
            full[n + i] = r[n - 1 - i];
        }
        return full;
    }

    function canBlend(dc as Dc) as Boolean {
        return (Graphics has :createColor) && (dc has :setFill);
    }

    // Translucent fill; skipped on devices without alpha blending
    function shade(dc as Dc, alpha as Number) as Boolean {
        if (!canBlend(dc)) {
            return false;
        }
        dc.setFill(Graphics.createColor(alpha, 40, 26, 14));
        return true;
    }

    function shadowPoly(dc as Dc, halfPts as Array<Array<Float>>, angleDeg as Float) as Void {
        if (shade(dc, 46)) {
            dc.fillPolygon(fullPoly(halfPts, angleDeg, C + 5.0f, C + 7.0f) as Array<[Numeric, Numeric]>);
        }
        if (shade(dc, 46)) {
            dc.fillPolygon(fullPoly(halfPts, angleDeg, C + 3.0f, C + 4.0f) as Array<[Numeric, Numeric]>);
        }
    }

    function shadowRect(dc as Dc, x as Number, y as Number, w as Number, h as Number) as Void {
        if (shade(dc, 40)) {
            dc.fillRoundedRectangle(x + 5, y + 8, w, h, 4);
        }
        if (shade(dc, 46)) {
            dc.fillRoundedRectangle(x + 3, y + 5, w, h, 4);
        }
    }

    function drawHand(dc as Dc, halfPts as Array<Array<Float>>, angleDeg as Float, tail as Float, len as Float) as Void {
        DrawUtil.drawTwoToneSymPoly(dc, halfPts, C, C, angleDeg, COLOR_HAND_L, COLOR_HAND_R, COLOR_HAND_EDGE, 2);
        var p0 = DrawUtil.rotatePoint(0.0f, tail - 4.0f, C, C, angleDeg);
        var p1 = DrawUtil.rotatePoint(0.0f, -len + 6.0f, C, C, angleDeg);
        dc.setColor(COLOR_RIDGE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(p0[0], p0[1], p1[0], p1[1]);
    }

    // Seal box [x, y, w, h] for the current word or bitmap
    function sealBox(wordIdx as Number, sealBmp as BitmapResource?) as Array<Number> {
        if (sealBmp != null) {
            var bw = sealBmp.getWidth();
            var bh = sealBmp.getHeight();
            return [ SEAL_NX - (bw / 2), SEAL_NY - (bh / 2), bw, bh ];
        }
        var n = timeWordChars(wordIdx).size();
        var sh = Math.round((15.0f + 30.0f * n + 3.75f * (n - 1)).toDouble()).toNumber();
        return [ SEAL_NX - 22, SEAL_NY - (sh / 2), 45, sh ];
    }

    function drawScroll(dc as Dc, ox as Number, oy as Number, awake as Boolean) as Void {
        var x = SCROLL_CX - (SCROLL_W / 2) + ox;
        var top = SCROLL_TOP + oy;
        var bot = SCROLL_BOT + oy;
        if (awake) {
            dc.setColor(COLOR_SILK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x, top, SCROLL_W, bot - top);
            dc.setColor(COLOR_PAPER, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + 6, top + 8, SCROLL_W - 12, bot - top - 16);
            dc.setColor(COLOR_PAPER_LINE, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawRectangle(x + 6, top + 8, SCROLL_W - 12, bot - top - 16);
            dc.drawLine(SCROLL_CX + ox - 9, top + 49, SCROLL_CX + ox + 9, top + 49);
            dc.setColor(COLOR_INK, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x - 1, top - 5, SCROLL_W + 2, 7, 2);
            dc.fillRoundedRectangle(x - 5, bot, SCROLL_W + 10, 8, 4);
            dc.fillRoundedRectangle(x - 10, bot - 1, 7, 9, 2);
            dc.fillRoundedRectangle(x + SCROLL_W + 4, bot - 1, 7, 9, 2);
        } else {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - 5, top - 5, SCROLL_W + 10, bot - top + 13);
            dc.setColor(COLOR_DIM_TICK, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawRectangle(x, top, SCROLL_W, bot - top);
            dc.fillRectangle(x - 1, top - 4, SCROLL_W + 2, 2);
            dc.fillRectangle(x - 5, bot + 2, SCROLL_W + 10, 2);
        }
    }

    function drawSealKor(dc as Dc, box as Array<Number>, word as Array<String>, fontSeal as FontResource, awake as Boolean,
                         ox as Number, oy as Number) as Void {
        var rx = box[0] + ox;
        var ry = box[1] + oy;
        var sw = box[2];
        var sh = box[3];
        if (awake) {
            dc.setColor(COLOR_SEAL, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(rx, ry, sw, sh, 4);
            dc.setColor(COLOR_SEAL_TEXT, Graphics.COLOR_TRANSPARENT);
        } else {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(rx, ry, sw, sh, 4);
            dc.setColor(COLOR_DIM_SEAL, Graphics.COLOR_TRANSPARENT);
        }
        dc.setPenWidth(1);
        dc.drawRoundedRectangle(rx + 4, ry + 4, sw - 8, sh - 8, 2);
        if (!awake) {
            dc.setColor(COLOR_DIM, Graphics.COLOR_TRANSPARENT);
        }
        var n = word.size();
        for (var j = 0; j < n; j++) {
            var cy = Math.round((ry + 7.5f + j * 33.75f).toDouble()).toNumber();
            dc.drawText(SEAL_NX + ox, cy, fontSeal, word[j], Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function draw(
        dc as Dc,
        info as Gregorian.Info,
        srMin as Number,
        ssMin as Number,
        awake as Boolean,
        minuteStamp as Number,
        fontWd as FontResource,
        fontDig as FontResource,
        fontSeal as FontResource,
        wdBmp as BitmapResource?,
        sealBmp as BitmapResource?
    ) as Void {
        var h = info.hour;
        var m = info.min;
        var s = info.sec;
        var ha = ((h % 12) * 30.0f) + (m * 0.5f);
        var ma = (m * 6.0f) + (s * 0.1f);
        var sa = s * 6.0f;
        var wordIdx = timeWordIndex(h * 60 + m, srMin, ssMin);
        var box = sealBox(wordIdx, sealBmp);

        // Sleep screen moves one pixel each minute so no pixel stays lit in one place
        var ox = 0;
        var oy = 0;
        if (!awake) {
            var shift = minuteStamp % 4;
            ox = (shift == 1) ? 1 : ((shift == 3) ? -1 : 0);
            oy = (shift == 0) ? 1 : ((shift == 2) ? -1 : 0);
            dc.setColor(COLOR_DIM_TICK, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            for (var i = 0; i < 12; i++) {
                var a = Math.toRadians(i * 30.0d);
                var sn = Math.sin(a);
                var cs = Math.cos(a);
                dc.drawLine(C + ox + 206.0d * sn, C + oy - 206.0d * cs, C + ox + 220.0d * sn, C + oy - 220.0d * cs);
            }
        }

        // Hands
        var cx = C + ox;
        var cy = C + oy;
        if (awake) {
            shadowPoly(dc, HOUR_HALF, ha);
            shadowPoly(dc, MIN_HALF, ma);
            drawHand(dc, HOUR_HALF, ha, 18.0f, 150.0f);
            drawHand(dc, MIN_HALF, ma, 22.0f, 198.0f);
            var sn = Math.sin(Math.toRadians(sa.toDouble()));
            var cs = Math.cos(Math.toRadians(sa.toDouble()));
            dc.setColor(COLOR_SECOND, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            dc.drawLine(C - 30.0d * sn, C + 30.0d * cs, C + 196.0d * sn, C - 196.0d * cs);
            dc.fillCircle(227, 227, 6);
            dc.setColor(COLOR_HAND_EDGE, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawCircle(227, 227, 6);
        } else {
            // Filled hands: a 1px outline is too faint once the watch dims the always-on screen
            dc.setColor(COLOR_DIM_HOUR, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(fullPoly(HOUR_HALF, ha, cx, cy) as Array<[Numeric, Numeric]>);
            dc.setColor(COLOR_DIM_MIN, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(fullPoly(MIN_HALF, ma, cx, cy) as Array<[Numeric, Numeric]>);
            dc.setColor(COLOR_DIM_HOUR, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(227 + ox, 227 + oy, 4);
            // hour tip dot marks the hour hand even when only its end shows past the scroll or seal
            var tip = DrawUtil.rotatePoint(0.0f, -150.0f, cx, cy, ha);
            dc.fillCircle(tip[0], tip[1], 3);
        }

        // Scroll and seal shadows fall over the hands
        if (awake) {
            shadowRect(dc, SCROLL_CX - (SCROLL_W / 2) - 5, SCROLL_TOP - 5, SCROLL_W + 10, SCROLL_BOT - SCROLL_TOP + 13);
            shadowRect(dc, box[0], box[1], box[2], box[3]);
        }

        // Scroll with weekday and day of month (ink, vertical)
        drawScroll(dc, ox, oy, awake);
        var d0 = (info.day / 10).toString();
        var d1 = (info.day % 10).toString();
        var wdIdx = (info.day_of_week - 1) % 7;
        if (wdIdx < 0) {
            wdIdx += 7;
        }
        dc.setColor(awake ? COLOR_INK : COLOR_DIM, Graphics.COLOR_TRANSPARENT);
        if (wdBmp != null) {
            if (awake) {
                dc.drawBitmap(SCROLL_CX - (wdBmp.getWidth() / 2), SCROLL_TOP + 28 - (wdBmp.getHeight() / 2), wdBmp);
            }
        } else {
            dc.drawText(SCROLL_CX + ox, SCROLL_TOP + 14 + oy, fontWd, WD_CHARS[wdIdx], Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.drawText(SCROLL_CX + ox, SCROLL_TOP + 57 + oy, fontDig, d0, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(SCROLL_CX + ox, SCROLL_TOP + 93 + oy, fontDig, d1, Graphics.TEXT_JUSTIFY_CENTER);

        // Seal with the time-of-day word
        if (sealBmp != null) {
            if (awake) {
                dc.drawBitmap(box[0], box[1], sealBmp);
            } else {
                dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(box[0] + ox, box[1] + oy, box[2], box[3], 4);
                dc.setColor(COLOR_DIM_SEAL, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(1);
                dc.drawRoundedRectangle(box[0] + ox, box[1] + oy, box[2], box[3], 4);
            }
        } else {
            drawSealKor(dc, box, timeWordChars(wordIdx), fontSeal, awake, ox, oy);
        }
    }
}
