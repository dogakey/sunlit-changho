# 볕 든 창호 (Sunlit Changho)

가민 Connect IQ 시계판입니다. 한낮 볕이 든 한지 창호에 창살과 바깥 대나무 그림자가 비칩니다.
조리개를 활짝 연 사진처럼 배경은 흐리고, 바늘·족자·낙관·눈금만 선명합니다.

![한국어 10:09, 영어 10:09, 잠든 화면 22:40](docs/screens.png)

- **족자** — 요일과 날짜.
- **붉은 낙관** — 지금 있는 곳의 해를 기준으로 한 때: 해 뜬 뒤 30분까지 새벽녘, 11시까지 아침,
  한낮, 해 지기 90분 전부터 해 진 뒤 30분까지 해거름, 22시까지 저녁, 그 뒤 한밤.
- **바늘은 족자와 낙관 밑으로 지나갑니다.** 바늘과 족자에는 흐린 그림자가 집니다.
- **12개 언어** — 요일과 낙관이 시계 언어(한국어, 영어, 일본어, 중국어 간체·번체, 스페인어, 프랑스어,
  독일어, 이탈리아어, 포르투갈어, 러시아어, 베트남어)를 따르고, 시계판 설정에서 고를 수도 있습니다.
- **잠든 화면** — 검은 바탕에 눈금, 족자, 낙관, 바늘 윤곽만 흐린 색으로(켜진 화소 약 3%). 시침은 구리색에
  끝점, 분침은 상아색이라 족자 밑을 지나도 구분됩니다. 1분마다 1화소씩 움직입니다.

해 뜸·해 짐은 시계의 마지막 위치로 계산하고(없으면 서울), 계산은 모두 시계에서 합니다.

대응 기종: 454×454 원형 AMOLED — Approach S70/S72, D2 Mach 2 (Pro), Descent Mk3 51mm, epix Pro 51mm,
fenix 8/8 Pro/9/9 Pro, Forerunner 570/965/970, MARQ (Gen 3), Venu 3/4.

English: [README.md](README.md)

## 만드는 방법

- `tools/bake_changho_sunlit.py`가 배경 전체(볕 든 한지, 흐린 창살·대나무 그림자, 어두운 가장자리, 눈금)를
  `resources/drawables/bg_changho.png` 한 장으로 굽습니다. 시계에서는 흐림 처리를 하지 않습니다.
- 켜진 화면 그리는 순서: 배경 → 바늘 그림자 → 바늘 → 족자·낙관 그림자 → 족자 → 낙관.
- 요일·숫자·낙관 글자(`resources/fonts/hanji_*`)와 다른 언어 그림(`resources/drawables/lang/`)은
  [changho-cheonmun](https://github.com/dogakey/changho-cheonmun)과 같고, 만드는 도구도 그 저장소에 있습니다.

## 빌드

```bash
python3 tools/bake_changho_sunlit.py      # 선택, 배경은 저장소에 들어 있음
monkeyc -d approachs7047mm -f monkey.jungle -y <개발자 키> -o build/sunlit_changho.prg -w
```

## 사용권

GPL-2.0 이상. [NOTICE](NOTICE), [LICENSE](LICENSE) 참고.
