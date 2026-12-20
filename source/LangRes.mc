// app/source/LangRes.mc에서 창호에 쓰는 함수(hanjiWd·seal)만 옮긴 것.
import Toybox.Lang;
import Toybox.WatchUi;

module LangRes {

    // 언어 번호: 0=한국어(기존 글꼴), 1=eng 2=jpn 3=chs 4=cht 5=spa 6=fre 7=deu 8=ita 9=por 10=rus 11=vie
    const COUNT = 12;

    function hanjiWd(lang as Number, i as Number) as ResourceId {
        switch (lang) {
            case 1: return [ Rez.Drawables.L01HW0, Rez.Drawables.L01HW1, Rez.Drawables.L01HW2, Rez.Drawables.L01HW3, Rez.Drawables.L01HW4, Rez.Drawables.L01HW5, Rez.Drawables.L01HW6 ][i];
            case 2: return [ Rez.Drawables.L02HW0, Rez.Drawables.L02HW1, Rez.Drawables.L02HW2, Rez.Drawables.L02HW3, Rez.Drawables.L02HW4, Rez.Drawables.L02HW5, Rez.Drawables.L02HW6 ][i];
            case 3: return [ Rez.Drawables.L03HW0, Rez.Drawables.L03HW1, Rez.Drawables.L03HW2, Rez.Drawables.L03HW3, Rez.Drawables.L03HW4, Rez.Drawables.L03HW5, Rez.Drawables.L03HW6 ][i];
            case 4: return [ Rez.Drawables.L04HW0, Rez.Drawables.L04HW1, Rez.Drawables.L04HW2, Rez.Drawables.L04HW3, Rez.Drawables.L04HW4, Rez.Drawables.L04HW5, Rez.Drawables.L04HW6 ][i];
            case 5: return [ Rez.Drawables.L05HW0, Rez.Drawables.L05HW1, Rez.Drawables.L05HW2, Rez.Drawables.L05HW3, Rez.Drawables.L05HW4, Rez.Drawables.L05HW5, Rez.Drawables.L05HW6 ][i];
            case 6: return [ Rez.Drawables.L06HW0, Rez.Drawables.L06HW1, Rez.Drawables.L06HW2, Rez.Drawables.L06HW3, Rez.Drawables.L06HW4, Rez.Drawables.L06HW5, Rez.Drawables.L06HW6 ][i];
            case 7: return [ Rez.Drawables.L07HW0, Rez.Drawables.L07HW1, Rez.Drawables.L07HW2, Rez.Drawables.L07HW3, Rez.Drawables.L07HW4, Rez.Drawables.L07HW5, Rez.Drawables.L07HW6 ][i];
            case 8: return [ Rez.Drawables.L08HW0, Rez.Drawables.L08HW1, Rez.Drawables.L08HW2, Rez.Drawables.L08HW3, Rez.Drawables.L08HW4, Rez.Drawables.L08HW5, Rez.Drawables.L08HW6 ][i];
            case 9: return [ Rez.Drawables.L09HW0, Rez.Drawables.L09HW1, Rez.Drawables.L09HW2, Rez.Drawables.L09HW3, Rez.Drawables.L09HW4, Rez.Drawables.L09HW5, Rez.Drawables.L09HW6 ][i];
            case 10: return [ Rez.Drawables.L10HW0, Rez.Drawables.L10HW1, Rez.Drawables.L10HW2, Rez.Drawables.L10HW3, Rez.Drawables.L10HW4, Rez.Drawables.L10HW5, Rez.Drawables.L10HW6 ][i];
            default: return [ Rez.Drawables.L11HW0, Rez.Drawables.L11HW1, Rez.Drawables.L11HW2, Rez.Drawables.L11HW3, Rez.Drawables.L11HW4, Rez.Drawables.L11HW5, Rez.Drawables.L11HW6 ][i];
        }
    }

    function seal(lang as Number, i as Number) as ResourceId {
        switch (lang) {
            case 1: return [ Rez.Drawables.L01SL0, Rez.Drawables.L01SL1, Rez.Drawables.L01SL2, Rez.Drawables.L01SL3, Rez.Drawables.L01SL4, Rez.Drawables.L01SL5 ][i];
            case 2: return [ Rez.Drawables.L02SL0, Rez.Drawables.L02SL1, Rez.Drawables.L02SL2, Rez.Drawables.L02SL3, Rez.Drawables.L02SL4, Rez.Drawables.L02SL5 ][i];
            case 3: return [ Rez.Drawables.L03SL0, Rez.Drawables.L03SL1, Rez.Drawables.L03SL2, Rez.Drawables.L03SL3, Rez.Drawables.L03SL4, Rez.Drawables.L03SL5 ][i];
            case 4: return [ Rez.Drawables.L04SL0, Rez.Drawables.L04SL1, Rez.Drawables.L04SL2, Rez.Drawables.L04SL3, Rez.Drawables.L04SL4, Rez.Drawables.L04SL5 ][i];
            case 5: return [ Rez.Drawables.L05SL0, Rez.Drawables.L05SL1, Rez.Drawables.L05SL2, Rez.Drawables.L05SL3, Rez.Drawables.L05SL4, Rez.Drawables.L05SL5 ][i];
            case 6: return [ Rez.Drawables.L06SL0, Rez.Drawables.L06SL1, Rez.Drawables.L06SL2, Rez.Drawables.L06SL3, Rez.Drawables.L06SL4, Rez.Drawables.L06SL5 ][i];
            case 7: return [ Rez.Drawables.L07SL0, Rez.Drawables.L07SL1, Rez.Drawables.L07SL2, Rez.Drawables.L07SL3, Rez.Drawables.L07SL4, Rez.Drawables.L07SL5 ][i];
            case 8: return [ Rez.Drawables.L08SL0, Rez.Drawables.L08SL1, Rez.Drawables.L08SL2, Rez.Drawables.L08SL3, Rez.Drawables.L08SL4, Rez.Drawables.L08SL5 ][i];
            case 9: return [ Rez.Drawables.L09SL0, Rez.Drawables.L09SL1, Rez.Drawables.L09SL2, Rez.Drawables.L09SL3, Rez.Drawables.L09SL4, Rez.Drawables.L09SL5 ][i];
            case 10: return [ Rez.Drawables.L10SL0, Rez.Drawables.L10SL1, Rez.Drawables.L10SL2, Rez.Drawables.L10SL3, Rez.Drawables.L10SL4, Rez.Drawables.L10SL5 ][i];
            default: return [ Rez.Drawables.L11SL0, Rez.Drawables.L11SL1, Rez.Drawables.L11SL2, Rez.Drawables.L11SL3, Rez.Drawables.L11SL4, Rez.Drawables.L11SL5 ][i];
        }
    }
}
